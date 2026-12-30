import json,sys,glob,os
P={'Size','InitialSize','Position','WorldPivot','C0','C1','CFrame','Color','Scale','Offset'}
out=["do local function N(c,n,p) local o=R.inst(c) o.Name=n o.Parent=p return o end local RS=R.service('ReplicatedStorage').Shared"]
def val(k,v):
    if isinstance(v,dict): v=list(v.values())[0]
    if k in('CFrame','WorldPivot','C0','C1','PivotOffset') and isinstance(v,list): return 'R.CFrame.new(%s)'%','.join(map(str,v)) if not isinstance(v[0],list) else None
    if k=='Color' and isinstance(v,list): return 'R.Color3.new(%s)'%','.join(map(str,v))
    if isinstance(v,list) and len(v)==3 and k in P: return 'R.Vector3.new(%s)'%','.join(map(str,v))
    if isinstance(v,bool): return str(v).lower()
    if isinstance(v,(int,float)): return str(v)
    return None
out.append("local function node(d,name,p) end")
def walk(d,name,parent):
    c=d.get('className') or d.get('ClassName')
    out.append(f"do local o=N('{c}',{json.dumps(name,ensure_ascii=False)},{parent})")
    for k,v in (d.get('properties') or d.get('Properties') or {}).items():
        x=val(k,v)
        if x: out.append(f"o.__p['{k}']={x}")
        elif k in('Shape','Material'): 
            pass
    for ch in d.get('children') or d.get('Children') or []: walk(ch,ch.get('name') or ch.get('Name'),'o')
    out.append("end")
for f in glob.glob(sys.argv[1]+'/src/shared/*.model.json'): walk(json.load(open(f)),os.path.basename(f)[:-11],'RS')
out.append("RS=RS.Characters")
for f in glob.glob(sys.argv[1]+'/src/shared/Characters/*.model.json'): walk(json.load(open(f)),os.path.basename(f)[:-11],'RS')
out.append("end"); print("\n".join(out))
