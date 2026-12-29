# Роботы с экраном вместо лица и игрушки: общие детали.
from folk import *
SC=(24,28,46);GL=(255,232,160)
class Bot(Man):
    def screen(s,c,w,h,rim,eyes='happy',mouth='smile',col=GL,d=.5): # экран: рамка, стекло, глаза
        x,y,z=c;s.egg([w*1.14,h*1.16,d],[x,y,z+.1],rim);s.egg([w,h,d],[x,y,z],SC);f=z-d*.42;e=w*.21;r=w*.085
        n,s.name=s.name,'Eye_Neon'
        for i,t in enumerate((-1,1)):
            k=eyes[i] if isinstance(eyes,(list,tuple)) else eyes;p=[x+t*e,y+h*.08,f]
            if k=='happy':s.arc(p,r*2.1,r*1.2,.09,col)
            elif k=='dot':s.egg([r*1.7,r*2.5,.12],p,col,mat='Neon')
            elif k=='big':s.egg([r*2.5,r*3.2,.12],p,col,mat='Neon');s.ball(r*.8,[p[0]-r*.3,p[1]+r*.6,p[2]-.07],SC)
            elif k=='flat':s.box([r*2.3,.1,.08],p,col,mat='Neon')
            elif k=='mad':s.egg([r*1.8,r*2.0,.12],p,col,mat='Neon');s.box([r*3,.1,.1],[p[0],p[1]+r*1.6,p[2]],col,(0,0,t*18),'Neon')
            s.egg([w*.13,h*.09,.08],[x+t*w*.33,y-h*.17,f+.05],(255,120,110))
        p=[x,y-h*.2,f]
        if mouth=='smile':s.arc([x,y-h*.24,f],w*.2,-w*.055,.08,col)
        elif mouth=='open':s.egg([w*.17,h*.17,.1],p,col,mat='Neon')
        elif mouth=='o':s.egg([w*.09,h*.13,.1],p,col,mat='Neon')
        elif mouth=='wave':s.limb2([[x-w*.12,y-h*.22,f],[x-w*.04,y-h*.18,f],[x+w*.04,y-h*.24,f],[x+w*.12,y-h*.2,f]],.08,col)
        s.name=n
    def limb2(s,q,d,c):
        for a,b in zip(q,q[1:]):s.rod(a,b,d,c,'Neon')
    def arc(s,p,w,h,d,c):s.limb2([[p[0]+w/2*t,p[1]+h*(1-t*t),p[2]] for t in(-1,-.35,.35,1)],d,c)
    def key(s,c,R,col,axis=(0,0,1)): # заводной ключ: ушки и стержень
        for t in(-1,1):s.ring(add(c,[0,t*R*.72,0]),R*.6,R*.32,axis,col,7)
    def arm(s,side,pts,d,c,hand,hd=None):
        s.name='Arm_L' if side<0 else 'Arm_R';s.limb(pts,d,c);u=norm(sub(pts[-1],pts[-2]));p=add(pts[-1],mul(u,.24));s.ball(hd or d*1.15 if not isinstance(d,list) else (hd or d[-1]*1.15),p,hand);return p
    def patch(s,c,w,h,col,ry=0,rz=0,rx=0,st=WH): # заплатка со стежками
        s.box([w,h,.1],c,col,(rx,ry,rz));A=rot(rx,ry,rz);q=lambda x,y:add(c,[A[0][k]*x+A[1][k]*y-A[2][k]*.05 for k in range(3)])
        for t in(-1,1):
            s.rod(q(t*w/2-.09,h*.18),q(t*w/2+.09,h*.18),.06,st);s.rod(q(-w*.18,t*h/2-.09),q(-w*.18,t*h/2+.09),.06,st)
