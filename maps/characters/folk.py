# Человечки: большая голова, свои лица. Y вверх, лицо в -Z.
from geo import *
WH=(252,248,240);INK=(34,28,40);CH=(255,140,128)
class Man(Body):
    def eye(s,*a,**k): # глаза под своим именем: у эха они светятся
        n,s.name=s.name,'Eye_Neon';Body.eye(s,*a,**k);s.name=n
    def head(s,y,r,skin,w=1,h=.95,ears=True):
        s.name='Head';s.hy,s.hr,s.sk,s.hw,s.hh=y,r,skin,w,h;s.egg([2*r*w,2*r*h,1.86*r],[0,y,0],skin)
        if ears:
            for t in(-1,1):s.egg([.3*r,.5*r,.34*r],[t*r*w*.98,y-.08*r,.05],skin)
    def fz(s,x,dy,out=0): # точка на лице
        k=max(0,1-(x/(s.hr*s.hw))**2-(dy/(s.hr*s.hh))**2);return [x,s.hy+dy,-.93*s.hr*math.sqrt(k)-out]
    def eyes(s,r,gap,iris,dy=.08,look=(0,0),lid=0,tilt=0,shut=(),brow=None,bt=0,bh=.0,bw=.16):
        for t in(-1,1):
            x=t*gap
            if t in shut:
                p=s.fz(x,dy,.03);s.smile([x,p[1]+r*.4,p[2]],r*1.7,-r*.6,.085,n=4,cz=.06)
            else:
                p=s.fz(x,dy,-r*.3);s.eye(p,r,iris,(look[0]-t*.12,look[1]),tuple(v*.9 for v in s.sk) if lid else None,lid,t*tilt)
            if brow:s.egg([r*1.9,bw,.2],s.fz(x,dy+r*1.5+bh,.04),brow,(0,0,t*bt))
    def cheeks(s,x,dy,d=.36,c=CH):
        for t in(-1,1):p=s.fz(t*x,dy,-.02);s.egg([d,d*.62,.12],p,c,(0,-t*28,0))
    def nose(s,w,h,dy=-.12,c=None):s.egg([w,h,w*1.05],s.fz(0,dy,.06),c or tuple(min(255,v*1.0+8) for v in s.sk))
    def grin(s,w,h,dy,teeth=True):
        p=s.fz(0,dy,-.02);s.egg([w,h,.24],p,(120,34,44));s.egg([w*.6,h*.42,.2],[0,p[1]-h*.24,p[2]-.06],(238,110,116))
        if teeth:s.box([w*.62,h*.24,.12],[0,p[1]+h*.24,p[2]-.09],WH)
    def mouth(s,w,h,dy,c=(110,44,44)):s.smile(s.fz(0,dy,.03),w,h,.08,c,n=5,cz=w*.12)
    def shoes(s,x,c,sole,l=1.15,w=.66,z=-.18,h=.42):
        for t in(-1,1):s.egg([w,h*1.7,l],[t*x,h*.75,z],c,(0,-t*8,0));s.box([w*.86,.14,l*.86],[t*x,.08,z],sole,(0,-t*8,0))
    def curls(s,pts,d,c):
        for i,p in enumerate(pts):s.ball(d*(1+.14*(i%3-1)),p,s.shade(c,i%3))
