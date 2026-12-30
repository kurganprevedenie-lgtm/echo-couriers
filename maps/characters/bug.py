# Жуки и букашки «Ночной кухни»: общие детали поверх человечков из folk.py.
from folk import *
class Bug(Man):
    def feelers(s,y,c,tip,sx=.4,h=1.1,out=.7,d=.1,z=-.2,ball=.26): # усики дугой
        for t in(-1,1):s.limb([[t*sx,y,z],[t*(sx+out*.35),y+h*.6,z-.1],[t*(sx+out),y+h,z-.35]],d,c);s.ball(ball,[t*(sx+out),y+h,z-.35],tip)
    def legs(s,x,y,c,foot,d=.34,l=.95): # короткие ножки в башмачках
        for t in(-1,1):s.limb([[t*x*.8,y,0],[t*x*1.15,y*.55,-.1],[t*x,.35,0]],[d,d*.9],c);s.egg([.62,.5,l],[t*x,.25,-.18],foot,(0,-t*10,0))
    def arm(s,side,pts,d,c,hand,hd=None):
        s.name='Arm_L' if side<0 else 'Arm_R';s.limb(pts,d,c);u=norm(sub(pts[-1],pts[-2]));p=add(pts[-1],mul(u,.2));s.ball(hd or (d[-1] if isinstance(d,list) else d)*1.3,p,hand);return p
    def midlegs(s,y,c,foot,x=.85,d=.22,z=-.1): # средняя пара лапок сложена на животе
        for t in(-1,1):s.limb([[t*x,y,z],[t*(x+.42),y-.3,z-.35],[t*x*.62,y-.42,z-.85]],[d,d*.9],c);s.ball(d*1.35,[t*x*.6,y-.42,z-.88],foot)
    def belly(s,y,rows,z,a,b): # полосатое брюшко: (dy, ширина)
        for i,(dy,w) in enumerate(rows):s.egg([w,.42,.5],[0,y+dy,z+.05*abs(i-len(rows)//2)],a if i%2 else b)
