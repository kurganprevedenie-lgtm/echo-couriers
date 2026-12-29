import numpy as np, math, json
from pathlib import Path
P=Path(__file__).parent
ROOT=P.parent/'echo-couriers'
def col(h):return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
def mix(c,d,t):return tuple(a+(b-a)*t for a,b in zip(c,d))
def rot(rx=0,ry=0,rz=0):
 a,b,c=np.radians([rx,ry,rz]);X=np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]]);Y=np.array([[np.cos(b),0,np.sin(b)],[0,1,0],[-np.sin(b),0,np.cos(b)]]);Z=np.array([[np.cos(c),-np.sin(c),0],[np.sin(c),np.cos(c),0],[0,0,1]]);return X@Y@Z
def unit(v):return v/np.linalg.norm(v)
DARK=col('27252b');BLACK=col('15151c');LIGHT=col('fff0a7');METAL=col('bac0af');RUBBER=col('343137');CREAM=col('eee0bb');RED=col('da654d');WOOD=col('b37b45')
class Robot:
 def __init__(self,id):self.id=id;self.mesh=[];self.parts=[]
 def native(self,name,pos,size,R,color,mat='SmoothPlastic',cls='Part',shape=None):
  size=[float(x) for x in size]
  if min(size)<0.007:return
  props={'Anchored':True,'CanCollide':False,'CanTouch':False,'Size':size,'CFrame':[float(x) for x in pos]+[float(x) for x in R.reshape(-1)],'Color':list(color),'Material':mat}
  if shape:props['Shape']=shape
  self.parts.append({'name':name,'className':cls,'properties':props})
 def triangle(self,name,a,b,c,color,mat,th=.028):
  pts=[np.array(a),np.array(b),np.array(c)]
  # choose longest edge as b,c
  i,j=max([(0,1),(0,2),(1,2)],key=lambda q:np.linalg.norm(pts[q[0]]-pts[q[1]]))
  k=3-i-j;a,b,c=pts[k],pts[i],pts[j]
  ab,ac,bc=b-a,c-a,c-b
  n=np.cross(ac,ab)
  if np.linalg.norm(n)<1e-8:return
  right=unit(n);back=unit(bc);up=unit(np.cross(bc,right))
  h=abs(ab@up)
  for p,v,rr,bb in [(b,ab,right,back),(c,ac,-right,-back)]:
   sz=(th,h,abs(v@back))
   self.native(name,(a+p)/2,sz,np.column_stack((rr,up,bb)),color,mat,'WedgePart')
 def mesh_component(self,name,verts,faces,color,mat='SmoothPlastic'):
  self.mesh.append({'name':name,'v':np.array(verts).tolist(),'f':[list(f) for f in faces],'color':list(color),'material':mat})
 def box(self,name,pos,size,color,angles=(0,0,0),mat='SmoothPlastic'):
  R=rot(*angles);p=np.array(pos);w,h,d=np.array(size)/2
  v=[[-w,-h,-d],[w,-h,-d],[w,h,-d],[-w,h,-d],[-w,-h,d],[w,-h,d],[w,h,d],[-w,h,d]]
  vs=np.array(v)@R.T+p
  self.mesh_component(name,vs,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],color,mat)
  self.native(name,p,size,R,color,mat)
 def oct(self,name,pos,size,color,cut=.18,bevel=0,angles=(0,0,0),mat='SmoothPlastic'):
  w,h,d=size;R=rot(*angles);p=np.array(pos)
  def ring(w,h,z,c):
   x,y=w/2,h/2;c=min(c,x*.8,y*.8)
   return np.array([(x-c,y,z),(-x+c,y,z),(-x,y-c,z),(-x,-y+c,z),(-x+c,-y,z),(x-c,-y,z),(x,-y+c,z),(x,y-c,z)])
  def transform(v):return np.array(v)@R.T+p
  b=min(bevel,min(w,h,d)*.25)
  if b>0:
   rings=[ring(w-2*b,h-2*b,-d/2,max(cut-b*.35,.03)),ring(w,h,-d/2+b,cut),ring(w,h,d/2-b,cut),ring(w-2*b,h-2*b,d/2,max(cut-b*.35,.03))]
  else:rings=[ring(w,h,-d/2,cut),ring(w,h,d/2,cut)]
  vs=transform(np.concatenate(rings))
  f=[tuple(reversed(range(8))),tuple(range((len(rings)-1)*8,len(rings)*8))]
  for j in range(len(rings)-1):
   for k in range(8):f.append((j*8+k,j*8+(k+1)%8,(j+1)*8+(k+1)%8,(j+1)*8+k))
  self.mesh_component(name,vs,f,color,mat)
  # Render solid center using 3 rectangular strips plus four corner wedges.
  def nat_prism(z,dep,ww,hh,c):
   c=min(c,ww*.4,hh*.4)
   a=ww/2;bb=hh/2
   self.native(name,transform([0,0,z]),(ww-2*c,hh,dep),R,color,mat)
   for sign in [-1,1]:
    self.native(name,transform([sign*(a-c/2),0,z]),(c,hh-2*c,dep),R,color,mat)
    for sy in [-1,1]:
     v=transform([(sign*(a-c),sy*(bb-c),z),(sign*a,sy*(bb-c),z),(sign*(a-c),sy*bb,z)])
     self.triangle(name,*v,color,mat,dep)
  if max(w,h,d)<.67 or (min(w,h,d)<.16 and name not in ("FaceRim","Display","DisplayInner","Eye_Neon","CapBrim","Brim")):
   self.native(name,p,size,R,color,mat)
  elif b>0 and name=="Head":
   nat_prism(0,d-2*b,w,h,cut)
   nat_prism(-d/2+b/2,b,w-2*b,h-2*b,max(cut-b*.35,.03))
   nat_prism(d/2-b/2,b,w-2*b,h-2*b,max(cut-b*.35,.03))
   # Outer beveled faces — exact low-poly facets.
   for j in (0,len(rings)-2):
    for k in range(8):
     a,bb,c,e=(vs[j*8+k],vs[j*8+(k+1)%8],vs[(j+1)*8+(k+1)%8],vs[(j+1)*8+k])
     self.triangle(name,a,bb,c,color,mat);self.triangle(name,a,c,e,color,mat)
  elif b>0 and name in ("Body","Cap","ChefCrown","PeakCap","Bonnet","StrawCrown"):
   nat_prism(0,d-2*b,w,h,cut)
   nat_prism(-d/2+b/2,b,w-2*b,h-2*b,max(cut-b*.35,.03))
   nat_prism(d/2-b/2,b,w-2*b,h-2*b,max(cut-b*.35,.03))
  else:nat_prism(0,d,w,h,cut)
 def cyl(self,name,pos,radius,length,color,axis='y',segments=10,mat='SmoothPlastic'):
  R=rot(0,0,90) if axis=='y' else rot(0,90,0) if axis=='z' else np.eye(3)
  p=np.array(pos);v=[]
  for x in (-length/2,length/2):
   for i in range(segments):
    a=2*math.pi*i/segments;v.append((x,radius*math.cos(a),radius*math.sin(a)))
  vs=np.array(v)@R.T+p
  f=[tuple(reversed(range(segments))),tuple(range(segments,2*segments))]
  for i in range(segments):f.append((i,(i+1)%segments,(i+1)%segments+segments,i+segments))
  self.mesh_component(name,vs,f,color,mat)
  self.native(name,p,(length,radius*2,radius*2),R,color,mat,shape='Cylinder')
 def stroke(self,name,a,b,width,color,depth=.07,mat='SmoothPlastic'):
  a,b=np.array(a),np.array(b);v=b-a;mid=(a+b)/2;angle=math.degrees(math.atan2(v[1],v[0]))
  self.box(name,mid,(np.linalg.norm(v),width,depth),color,(0,0,angle),mat)
 def finish(self):
  return {'className':'Model','children':self.parts}
configs=[
('village_courier','Курьер','e5943e','6a8355','b6a77e','happy','courier',1.00,1.0),
('village_milk','Молочник Михалыч','6c9fab','8a8070','d6c4a2','relaxed','milk',1.12,.96),
('village_post','Почтальон Варя','2c7e89','17526a','dfcbb0','happy','post',.92,1.08),
('village_egg','Фермер Егор','bf753d','d4a559','b7a17f','happy','egg',1.05,1.0),
('village_bread','Пекарь Нина','d98b64','f2e6ce','e9cbb4','happy','bread',.92,.96),
('village_honey','Пчеловод Семён','e3ad3e','d4b985','c9ba94','relaxed','honey',1.06,1.04),
('village_tools','Механик Степаныч','526a92','4c4a54','c6b69d','determined','tools',1.14,.92),
('village_jam','Бабушка Зина','a95779','bd4a53','dcbfb2','happy','jam',1.04,.88),
('village_rooster','Курьер Петя','67934f','b0603e','c6b18b','surprise','rooster',.92,1.07),
]
def make_robot(spec):
 id,name,shirt0,hat0,shell0,expression,style,bw,tall=spec
 shirt,hat,shell=map(col,(shirt0,hat0,shell0));r=Robot(id)
 O=r.oct;B=r.box;Cy=r.cyl;S=r.stroke
 # Broad boots and segmented legs, slightly offset stance.
 bodyY=2.41*tall;headY=4.03*tall+.24
 for side in (-1,1):
  x=side*.54*bw;z=side*.08
  O('Boot',(x,.31,z-.23),(1.01*bw,.61,1.53),RUBBER,.18,.06,(0,side*6,0))
  O('BootCuff',(x,.80,z),(.87*bw,.53,.86),mix(shirt,DARK,.7),.12,0)
  O('Leg',(x,1.28*tall,z),(.81*bw,.85*tall,.72),mix(shirt,DARK,.52),.13,0)
  B('BootSole',(x,.10,z-.24),(1.04*bw,.17,1.54),DARK)
 O('Body',(0,bodyY,0),(2.08*bw,1.88*tall,1.48),shirt,.23,.13)
 O('LowerCoat',(0,1.79*tall,0),(2.14*bw,.68,1.50),mix(shirt,DARK,.18),.16,0)
 O('ChestPanel',(0,bodyY+.15,-.74),(1.54*bw,1.15,.18),mix(shirt,CREAM,.13),.10,0)
 B('Belt',(0,1.86*tall,-.81),(1.78*bw,.18,.12),DARK)
 O('Buckle',(0,1.86*tall,-.89),(.45,.27,.10),col('cfaa63'),.06,0)
 # Panel seams / coat buttons.
 for y in (bodyY-.15,bodyY+.21,bodyY+.58):
  B('Button',(.14,y,-.87),(.12,.12,.08),col('d8b166'))
 B('CoatSeam',(-.04,bodyY,-.86),(.08,.99,.06),mix(shirt,DARK,.35))
 Cy('Neck',(0,3.39*tall,0),.35,.39,DARK,'y')
 # Helmet: faceted three-dimensional shell, chrome rim, matte black expressive screen.
 O('Head',(0,headY,0),(2.71*bw,2.13,1.93),shell,.31,.18)
 O('FaceRim',(0,headY-.02,-.91),(2.45*bw,1.80,.26),mix(shell,CREAM,.38),.26,.05)
 O('Display',(0,headY-.025,-1.065),(2.21*bw,1.56,.14),BLACK,.24,0)
 O('DisplayInner',(0,headY-.02,-1.143),(2.07*bw,1.42,.028),col('202029'),.20,0)
 for side in (-1,1):
  x=side*1.37*bw
  Cy('EarHinge',(x,headY,0),.48,.31,mix(shell,DARK,.22),'x',8,'Metal')
  Cy('EarPlate',(x+side*.18,headY,0),.32,.10,hat,'x',8)
  B('EarBolt',(x+side*.25,headY,0),(.085,.21,.21),DARK)
  B('Cheek',(side*.73*bw,headY-.37,-1.17),(.27,.105,.042),RED)
 def stroke(x1,y1,x2,y2,width=.105,lit=LIGHT):
  S('Eye_Neon',(x1,headY+y1,-1.18),(x2,headY+y2,-1.18),width,lit,.055,'Neon')
 for side in (-1,1):
  x=side*.44*bw
  if expression=='happy':
   stroke(x-.19,.04,x,.20,.13);stroke(x,.20,x+.19,.04,.13)
  elif expression=='relaxed':
   stroke(x-.16,.09,x+.16,.09,.125);stroke(x-.17,.28,x+.17,.28,.11)
  elif expression=='determined':
   O('Eye_Neon',(x,headY+.11,-1.19),(.24,.30,.05),LIGHT,.05,0,mat='Neon')
   stroke(x-.20,.39,x+.20,.28 if side<0 else .50,.10)
  else:
   O('Eye_Neon',(x,headY+.14,-1.19),(.25,.38,.06),LIGHT,.07,0,mat='Neon')
 if expression=='surprise':
  O('Eye_Neon',(0,headY-.31,-1.18),(.18,.19,.04),LIGHT,.04,0,mat='Neon')
 elif expression=='determined': stroke(-.16,-.28,.16,-.28,.095)
 else:
  stroke(-.22,-.22,-.11,-.34,.095);stroke(-.11,-.34,.11,-.34,.095);stroke(.11,-.34,.22,-.22,.095)
 # Original expressive helmets and rural accessories.
 top=headY+1.04
 if style in ('egg','honey'):
  Cy('StrawBrim',(0,top-.05,0),1.73*bw,.16,hat,'y',12)
  O('StrawCrown',(0,top+.28,0),(2.31*bw,.68,1.98),hat,.30,.08)
  Cy('HatBand',(0,top+.13,0),1.13*bw,.14,mix(hat,DARK,.39),'y',12)
  if style=='honey':
   for side in (-1,1):
    B('VeilFrame',(side*1.05*bw,headY-.01,-1.20),(.08,1.43,.09),mix(hat,DARK,.40))
 elif style=='bread':
  O('ChefBand',(0,top-.06,0),(2.38*bw,.42,1.99),CREAM,.27,.06)
  O('ChefCrown',(0,top+.44,0),(2.72*bw,.91,2.25),hat,.38,.14)
  for side in (-1,1):B('ChefFold',(side*.52,top+.53,-1.06),(.12,.56,.09),mix(CREAM,DARK,.12))
 elif style=='jam':
  O('Bonnet',(0,headY+.87,.19),(2.75*bw,.81,2.06),hat,.32,.14)
  for side in (-1,1):
   O('ScarfSides',(side*1.26*bw,headY-.25,.04),(.40,1.46,1.39),hat,.14,0,(0,0,side*-8))
   O('ScarfTie',(side*.28,headY-1.1,-.70),(.40,.68,.22),hat,.09,0,(0,0,side*26))
 elif style=='post':
  O('PeakCap',(0,top+.13,0),(2.76*bw,.58,2.15),hat,.32,.12)
  O('Brim',(0,top-.21,-1.0),(2.01*bw,.13,.99),mix(hat,DARK,.29),.22,0)
  B('HatBadge',(0,top+.13,-1.07),(.34,.3,.09),col('e7b75f'))
 else:
  O('Cap',(0,top+.07,.08),(2.80*bw,.72,2.17),hat,.34,.13)
  O('CapBrim',(0,top-.26,-1.01),(2.12*bw,.15,1.02),mix(hat,DARK,.14),.25,0)
  B('HatPatch',(0,top+.08,-1.02),(.47,.24,.10),mix(hat,CREAM,.50))
  if style=='tools':
   for side in (-1,1):
    O('GoggleFrame',(side*.45,top+.18,-1.15),(.68,.46,.18),DARK,.12,0)
    O('GoggleGlass',(side*.45,top+.18,-1.26),(.48,.31,.08),col('8cbec2'),.08,0,mat='Glass')
 # Arm pose: upper arm and forearm with visible hinge and chunky gloves.
 def limb(side,hand):
  shoulder=np.array([side*1.15*bw,bodyY+.47,0])
  elbow=np.array([side*1.49*bw,bodyY-.18,-.13 if side<0 else -.33])
  hand=np.array(hand)
  def bone(name,a,b,width,color):
   vec=b-a;center=(a+b)/2
   # Euler align local Y to vector; construct equivalent rotation basis directly for flat arm by Z and X.
   rz=-math.degrees(math.atan2(vec[0],vec[1]));rx=math.degrees(math.atan2(vec[2],math.hypot(vec[0],vec[1])))
   O(name,center,(width,np.linalg.norm(vec)+.17,width*.86),color,.11,0,(rx,0,rz))
  Cy('ShoulderJoint',shoulder,.28,.23,DARK,'x',8)
  bone('Arm_L' if side<0 else 'Arm_R',shoulder,elbow,.58,shirt)
  O('ElbowJoint',elbow,(.49,.49,.48),mix(shirt,DARK,.5),.11,0)
  bone('Sleeve',elbow,hand,.46,mix(shirt,CREAM,.06))
  O('Glove',hand,(.58,.51,.52),CREAM,.12,.04)
 # Vary poses with props, hand positions fit actual silhouette.
 carry=style in ('courier','egg','bread','jam','rooster')
 if carry:
  limb(-1,(-.98,bodyY-.12,-1.04));limb(1,(.98,bodyY-.12,-1.04))
 elif style=='post':
  limb(-1,(-1.54,bodyY+.53,-1.10));limb(1,(1.56,bodyY-.72,-.26))
 elif style=='milk':
  limb(-1,(-1.62,bodyY-.55,-.15));limb(1,(1.25,bodyY-.2,-1.03))
 elif style=='tools':
  limb(-1,(-1.48,bodyY+.32,-.77));limb(1,(1.62,bodyY-.66,-.12))
 else:
  limb(-1,(-1.1,bodyY-.15,-1.01));limb(1,(1.16,bodyY-.12,-1.03))
 def apron(tint):
  O('Apron',(0,bodyY-.2,-.94),(1.46*bw,1.30,.18),tint,.14,0)
  B('ApronPocket',(.28,bodyY-.38,-1.05),(.55,.40,.13),mix(tint,DARK,.15))
  for side in (-1,1):B('ApronStrap',(side*.45,bodyY+.58,-.84),(.18,.48,.10),tint)
 def backpack(tint):
  O('Pack',(0,bodyY,.91),(1.68*bw,1.56,1.12),tint,.20,.09)
  O('PackFlap',(0,bodyY+.65,1.12),(1.8*bw,.38,.83),mix(tint,DARK,.16),.15,0)
  for s in (-1,1):
   B('Strap',(s*.62*bw,bodyY,-.86),(.18,1.22,.12),DARK)
   B('Clip',(s*.60*bw,bodyY+.1,1.5),(.25,.22,.09),CREAM)
 def crate(x=0,z=-1.38,tint=WOOD):
  O('Crate',(x,bodyY-.3,z),(2.08,1.05,1.01),tint,.09,0)
  for i in range(3):B('CrateSlat',(x,bodyY-.63+i*.28,z-.54),(2.11,.12,.12),mix(tint,DARK,.24))
  for s in (-1,1):B('CrateCorner',(x+s*.89,bodyY-.3,z-.57),(.15,1.06,.12),mix(tint,CREAM,.25))
 def scarf(tint):
  O('Scarf',(0,headY-1.07,-.33),(1.62,.34,1.05),tint,.19,.05)
  O('ScarfTail',(.47,headY-1.47,-.55),(.44,.73,.17),tint,.10,0,(0,0,25))
 if style=='courier':
  backpack(col('b37c3f'));scarf(col('ba533d'))
  O('Parcel',(0,bodyY-.2,-1.31),(1.38,1.10,1.04),col('c69c63'),.05,0)
  B('ParcelTape',(0,bodyY-.2,-1.845),(.16,1.11,.045),CREAM)
  B('ParcelLabel',(-.33,bodyY+.02,-1.859),(.36,.28,.05),col('f5e8ce'))
 elif style=='milk':
  apron(col('d6decc'))
  Cy('MilkCan',(-1.69,bodyY-1.14,-.25),.56,1.64,METAL,'y',10,'Metal')
  Cy('MilkLid',(-1.69,bodyY-.27,-.25),.63,.16,col('d1d7d0'),'y',10,'Metal')
  B('MilkHandle',(-1.69,bodyY-.09,-.25),(.75,.12,.22),DARK,'', 'Metal') if False else None
  B('MilkHandle',(-1.69,bodyY-.09,-.25),(.75,.12,.22),DARK,mat='Metal')
 elif style=='post':
  backpack(col('876744'))
  O('Satchel',(1.37,bodyY-.73,-.44),(1.16,1.22,.72),col('ac7a47'),.18,.06)
  O('Envelope',(-1.56,bodyY+.63,-1.22),(1.16,.82,.16),CREAM,.05,0,(-6,0,14))
  B('Seal',(-1.56,bodyY+.62,-1.32),(.19,.18,.045),RED)
 elif style=='egg':
  apron(col('67854d'));crate()
  for i in (-1,0,1):
   O('Egg',(i*.55,bodyY+.38,-1.40),(.47,.64,.46),CREAM,.13,.07)
 elif style=='bread':
  scarf(col('c55542'));apron(CREAM);crate(tint=col('b38450'))
  for i in (-1,0,1):
   O('Bread',(i*.55,bodyY+.41,-1.4),(.47,.46,.76),col('d69040'),.12,.08,(0,i*10,0))
   for k in (-1,0,1):B('BreadCut',(i*.55,bodyY+.61,-1.4+k*.17),(.32,.045,.065),CREAM)
 elif style=='honey':
  O('HoneyVest',(0,bodyY,-.84),(1.61,1.05,.15),col('e2c768'),.16,0)
  Cy('HoneyJar',(0,bodyY-.18,-1.45),.67,1.23,col('d99e31'),'y',10)
  Cy('HoneyLid',(0,bodyY+.48,-1.45),.71,.16,DARK,'y',10)
  B('JarLabel',(0,bodyY-.18,-2.12),(.73,.44,.08),CREAM)
 elif style=='tools':
  B('ChestPocket',(-.49,bodyY+.22,-.91),(.55,.38,.08),mix(shirt,DARK,.18))
  O('ToolCase',(1.68,bodyY-1.00,-.24),(1.06,.92,.64),col('b85a38'),.11,.04)
  B('ToolCaseHandle',(1.68,bodyY-.44,-.24),(.65,.12,.19),DARK)
  B('Wrench',(-1.47,bodyY+.67,-.89),(.17,.83,.12),METAL,(0,0,-24),'Metal')
  O('WrenchHead',(-1.32,bodyY+1.08,-.89),(.44,.37,.14),METAL,.12,0,(0,0,-24),'Metal')
 elif style=='jam':
  apron(col('eac3ba'));crate(tint=col('9d6b46'))
  for i,c in zip((-1,0,1),(col('b5525b'),col('734c8b'),col('d08c36'))):
   Cy('JamJar',(i*.55,bodyY+.41,-1.40),.24,.70,c,'y',8)
   Cy('JarCap',(i*.55,bodyY+.79,-1.40),.28,.10,CREAM,'y',8)
 elif style=='rooster':
  backpack(col('a58b50'));crate()
  O('Rooster',(0,bodyY+.42,-1.45),(.88,.70,.91),col('b86a37'),.21,.10)
  O('RoosterHead',(.1,bodyY+1.01,-1.69),(.60,.57,.57),col('e3ac5f'),.17,.07)
  O('Comb',(.1,bodyY+1.37,-1.69),(.14,.35,.40),RED,.06,0)
  O('Beak',(.1,bodyY+.98,-2.04),(.29,.19,.32),col('e5b34c'),.04,0)
  O('Tail',(-.14,bodyY+.82,-.97),(.52,.84,.30),col('537c61'),.14,.03,(15,0,15))
 return r
models=P/'models';models.mkdir(exist_ok=True)
geometry={}
for spec in configs:
 r=make_robot(spec)
 path=models/(r.id+'.model.json');path.write_text(json.dumps(r.finish(),ensure_ascii=False,separators=(',',':')))
 geometry[r.id]={'label':spec[1],'meshes':r.mesh,'native_parts':len(r.parts)}
 print(r.id,len(r.parts),'parts',sum(len(x['f']) for x in r.mesh),'polygons')
(P/'robots-geometry.json').write_text(json.dumps(geometry,ensure_ascii=False,separators=(',',':')))
