# Рост персонажей в студах такой же, как был в уровне.
import importlib
SETS={'aul':('a_',{'leila':6,'timur':6.4,'amina':6,'murad':6.8,'zara':4.8,'ruslan':6.7,'rashid':6,'madina':6.6}),
'attic':('t_',{'zayac':6,'lira':6,'kit':5,'tim':6.5,'utka':4,'knop':5.5,'kubik':6,'uh':6}),
'kitchen':('k_',{'baty':5.8,'klesh':6.9,'lumen':3.4,'manta':6.1,'okto':4.4,'naut':3.2,'aqua':5.0,'mayak':4.4}),
'mine':('m_',{'ametist':7.1,'izumrud':5.9,'rubin':4.8,'pirit':3.96,'opal':2.85,'sapfir':6.25,'yantar':4.45,'malahit':5.2}),
'village':('v_',{'post':6,'egg':6.3,'bread':6,'honey':6.2,'tools':6.4,'jam':5.2,'courier':5.6,'milk':6,'rooster':5.4})}
def ends(r): # половина высоты детали с учётом поворота
    s,m=r[2],r[3];k=[abs(m[6+i])*s[i]/2 for i in range(3)]
    return sum(k) if r[1] in('Block','Wedge') else sum(v*v for v in k)**.5
def build(ids=None,group='village',h=True):
    out={};pre,IDS=SETS[group]
    for i in ids or IDS:
        try:R=importlib.import_module(pre+i).make().rows
        except ModuleNotFoundError as e:
            if e.name!=pre+i:raise
            continue
        lo=min(r[3][1]-ends(r) for r in R);hi=max(r[3][1]+ends(r) for r in R);k=IDS[i]/(hi-lo) if h else 1
        for r in R:
            r[2]=[v*k for v in r[2]];r[3]=[r[3][0]*k,(r[3][1]-lo)*k,r[3][2]*k]+r[3][3:]
        out[i]=R
    return out
