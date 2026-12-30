# Маленький набор для сборки персонажей из деталей Roblox. Y вверх, лицо смотрит в -Z.
import math
def add(a,b):return [a[i]+b[i] for i in range(3)]
def sub(a,b):return [a[i]-b[i] for i in range(3)]
def mul(a,k):return [v*k for v in a]
def dot(a,b):return sum(a[i]*b[i] for i in range(3))
def cross(a,b):return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
def norm(a):
    l=math.sqrt(dot(a,a));return [v/l for v in a]
def dist(a,b):return math.sqrt(dot(sub(a,b),sub(a,b)))
def lerp(a,b,t):return [a[i]+(b[i]-a[i])*t for i in range(len(a))]
def rot(rx=0,ry=0,rz=0): # градусы: сначала z, потом x, потом y. Возвращает оси-столбцы
    x,y,z=[math.radians(v) for v in(rx,ry,rz)];cx,sx,cy,sy,cz,sz=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
    M=[[cy*cz+sy*sx*sz,-cy*sz+sy*sx*cz,sy*cx],[cx*sz,cx*cz,-sx],[-sy*cz+cy*sx*sz,sy*sz+cy*sx*cz,cy*cx]]
    return [[M[r][c] for r in range(3)] for c in range(3)]
def frame(axis,which): # оси, где which (0 = X, 1 = Y) смотрит вдоль axis
    a=norm(axis);h=[0,0,-1] if abs(a[2])<.9 else [0,1,0]
    s=norm(cross(a,h));t=cross(a,s) if which==0 else cross(s,a)
    return [a,s,t] if which==0 else [s,a,t]
TINT=[1,1.2,.84,1.1,.93,1.28,.78]
class Body:
    def __init__(self):self.rows=[];self.name='Body';self.k=0
    def put(self,shape,size,pos,axes,col,mat='SmoothPlastic'):
        cf=list(pos)+[axes[c][r] for r in range(3) for c in range(3)]
        self.rows.append([self.name,shape,[max(.05,abs(v)) for v in size],cf,[int(max(0,min(255,v))) for v in col],mat])
    def box(self,size,pos,col,r=(0,0,0),mat='SmoothPlastic'):self.put('Block',size,pos,rot(*r),col,mat)
    def egg(self,size,pos,col,r=(0,0,0),mat='SmoothPlastic'):self.put('Egg',size,pos,rot(*r),col,mat)
    def ball(self,d,pos,col,mat='SmoothPlastic'):self.put('Ball',[d]*3,pos,rot(),col,mat)
    def rod(self,a,b,d,col,mat='SmoothPlastic'):self.put('Cylinder',[dist(a,b),d,d],lerp(a,b,.5),frame(sub(b,a),0),col,mat)
    def disc(self,d,th,pos,axis,col,mat='SmoothPlastic'):self.put('Cylinder',[th,d,d],pos,frame(axis,0),col,mat)
    def limb(self,pts,ds,col,mat='SmoothPlastic'): # рука или нога с круглыми суставами
        if not isinstance(ds,list):ds=[ds]*(len(pts)-1)
        for i in range(len(pts)-1):
            self.rod(pts[i],pts[i+1],ds[i],col,mat);self.ball(ds[i]*1.02,pts[i+1],col,mat)
    def plank(self,a,b,w,th,col,mat='SmoothPlastic',which=None): # планка от a до b, широкой стороной вперёд
        ax=norm(sub(b,a));f=which or [0,0,-1];f=norm(sub(f,mul(ax,dot(f,ax))));s=cross(ax,f)
        self.put('Block',[w,dist(a,b),th],lerp(a,b,.5),[s,ax,cross(s,ax)],col,mat)
    def tri(self,a,b,c,col,inside,mat='SmoothPlastic',th=.07): # треугольник из двух клиньев, толщиной внутрь
        E=[(dist(b,c),a,b,c),(dist(c,a),b,c,a),(dist(a,b),c,a,b)];_,a,b,c=max(E,key=lambda e:e[0])
        n=norm(cross(sub(b,a),sub(c,a)))
        if dot(n,sub(a,inside))<0:n=mul(n,-1)
        o=mul(n,-th/2);a,b,c=add(a,o),add(b,o),add(c,o)
        ab,ac,bc=sub(b,a),sub(c,a),norm(sub(c,b));right=norm(cross(ac,ab));up=cross(bc,right)
        if dot(up,ab)>0:up=mul(up,-1);right=mul(right,-1)
        h=abs(dot(ab,up));l1,l2=abs(dot(ab,bc)),abs(dot(ac,bc))
        if l1>.02:self.put('Wedge',[th,h,l1],lerp(a,b,.5),[right,up,bc],col,mat)
        if l2>.02:self.put('Wedge',[th,h,l2],lerp(a,c,.5),[mul(right,-1),up,mul(bc,-1)],col,mat)
    def shade(self,col,i=None):
        self.k+=1;t=TINT[(self.k if i is None else i)%len(TINT)];return [min(255,v*t+(t-1)*30) for v in col]
    def gem(self,rings,n,col,at=(0,0,0),r=(0,0,0),phase=0,mat='SmoothPlastic'): # кольца снизу вверх: (y, rx, rz). rx=0 это остриё
        A=rot(*r);w=lambda p:add(at,[sum(A[c][k]*p[c] for c in range(3)) for k in range(3)])
        P=[[w([rx*math.cos(2*math.pi*(i+phase)/n),y,rz*math.sin(2*math.pi*(i+phase)/n)]) for i in range(n)] for y,rx,rz in rings]
        for j in range(len(rings)-1):
            mid=w([0,(rings[j][0]+rings[j+1][0])/2,0])
            for i in range(n):
                a,b,c,d=P[j][i],P[j][(i+1)%n],P[j+1][(i+1)%n],P[j+1][i];k=self.shade(col,i*2+j*3+(i//3))
                if rings[j][1]==0:self.tri(a,c,d,k,mid,mat)
                elif rings[j+1][1]==0:self.tri(a,b,c,k,mid,mat)
                elif abs(dist(a,b)-dist(d,c))<.01 and abs(dist(a,c)-dist(b,d))<.01:
                    nn=norm(cross(sub(b,a),sub(d,a)));nn=nn if dot(nn,sub(a,mid))>0 else mul(nn,-1);u=norm(sub(lerp(d,c,.5),lerp(a,b,.5)))
                    self.put('Block',[dist(a,b),dist(lerp(a,b,.5),lerp(d,c,.5)),.07],add(lerp(a,c,.5),mul(nn,-.035)),[cross(u,nn),u,nn],k,mat)
                elif abs(dist(a,d)-dist(b,c))<.01:self.trap(a,b,c,d,k,mid,mat)
                else:self.tri(a,b,c,k,mid,mat);self.tri(a,c,d,k,mid,mat)
    def trap(self,a,b,c,d,col,inside,mat='SmoothPlastic',th=.07): # равнобедренная трапеция: брусок и два клина
        if dist(d,c)>dist(a,b):a,b,c,d=d,c,b,a
        x=norm(sub(b,a));m0,m1=lerp(a,b,.5),lerp(d,c,.5);u=norm(sub(m1,m0));h=dist(m0,m1);n=cross(x,u)
        if dot(n,sub(m0,inside))<0:n=mul(n,-1)
        o=mul(n,-th/2);w,W=dist(d,c),dist(a,b);self.put('Block',[w,h,th],add(lerp(m0,m1,.5),o),[cross(u,n),u,n],col,mat)
        e=(W-w)/2
        if e>.02:
            for s in(-1,1):
                z=mul(x,-s);self.put('Wedge',[th,h,e],add(add(lerp(m0,m1,.5),o),mul(x,s*(w/2+e/2))),[cross(u,z),u,z],col,mat)
    def cone(self,a,b,ra,rb,n,col,mat='SmoothPlastic'): # гранёный рукав или штанина от a до b
        F=frame(sub(b,a),1);q=lambda c,r,i:add(c,add(mul(F[0],r*math.cos(2*math.pi*(i+.5)/n)),mul(F[2],r*math.sin(2*math.pi*(i+.5)/n))))
        for i in range(n):self.trap(q(a,ra,i),q(a,ra,i+1),q(b,rb,i+1),q(b,rb,i),self.shade(col,i),lerp(a,b,.5),mat)
    def chip(self,base,axis,l,w,col,tip=.4,mat='SmoothPlastic',d=None): # самый простой кристалл: брусок со скошенной вершиной, 3 детали
        F=frame(axis,1);d=d or w;self.put('Block',[w,l*(1-tip),d],add(base,mul(F[1],l*(1-tip)/2)),F,col,mat)
        for s in(-1,1):self.put('Wedge',[w,l*tip,d/2],add(add(base,mul(F[1],l*(1-tip/2))),mul(F[2],-s*d/4)),[mul(F[0],s),F[1],mul(F[2],s)],self.shade(col,1 if s>0 else 2),mat)
    def crystal(self,base,axis,l,w,col,tip=.35,mat='SmoothPlastic',cheap=False): # шестигранный кристалл с остриём
        F=frame(axis,1);a=F[1];top=add(base,mul(a,l*(1-tip)));apex=add(base,mul(a,l));m=add(base,mul(a,l*(1-tip)/2))
        if cheap: # четыре грани
            P=[add(top,add(mul(F[0],sx*w/2),mul(F[2],sz*w/2))) for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1))]
            self.put('Block',[w,l*(1-tip),w],m,F,col,mat)
        else:
            P=[add(top,add(mul(F[0],math.cos(math.pi*i/3)*w/2),mul(F[2],math.sin(math.pi*i/3)*w/2))) for i in range(6)]
            for i in range(3):
                t=math.pi*(i/3+1/6);u=add(mul(F[0],math.cos(t)),mul(F[2],math.sin(t)));self.put('Block',[w/2*1.0,l*(1-tip)-.02*i,w*.866],m,[cross(a,u),a,u],self.shade(col,i),mat)
        for i in range(len(P)):self.tri(P[i],P[(i+1)%len(P)],apex,self.shade(col,i+1),top,mat,.05)
    def chain(self,pts,ds,cols,mat='SmoothPlastic'):
        for i,p in enumerate(pts):self.ball(ds[i] if isinstance(ds,list) else ds,p,cols[i%len(cols)],mat)
    def ring(self,c,R,d,axis,col,n=14,arc=(0,360),mat='SmoothPlastic'):
        F=frame(axis,1);q=lambda t:add(c,add(mul(F[0],R*math.cos(math.radians(t))),mul(F[2],R*math.sin(math.radians(t)))))
        T=[arc[0]+(arc[1]-arc[0])*i/n for i in range(n+1)]
        for i in range(n):self.rod(q(T[i]),q(T[i+1]),d,col,mat)
    def eye(self,p,r,iris,look=(0,0),lid=None,drop=0,tilt=0,pupil=(.5,.5),white=(250,250,246)):
        x,y,z=p;self.egg([r*2,r*2.1,r*1.5],p,white);f=z-r*.75
        lx,ly=look[0]*r*.35,look[1]*r*.35
        self.egg([r*1.25,r*1.3,r*.4],[x+lx,y+ly,f+r*.12],iris);self.egg([r*1.5*pupil[0],r*1.5*pupil[1],r*.3],[x+lx,y+ly,f],(24,20,34))
        self.egg([r*.36,r*.36,r*.2],[x+lx-r*.22,y+ly+r*.28,f-r*.12],(255,255,255),mat='Neon')
        if lid:self.egg([r*2.16,r*2.1,r*1.7],[x,y+r*(1.25-drop),z+r*.02],lid,(0,0,tilt))
    def smile(self,c,w,h,d,col=(38,22,34),n=6,cz=0): # c: середина, h: насколько вверх уходят уголки
        q=lambda t:[c[0]+w/2*t,c[1]+h*t*t,c[2]+cz*t*t]
        for i in range(n):self.rod(q(-1+2*i/n),q(-1+2*(i+1)/n),d,col)
        for t in(-1,1):self.ball(d*1.2,q(t),col)
