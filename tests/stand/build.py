import sys,os,re
root,driver,out=sys.argv[1:4]
o=[open(os.path.join(os.path.dirname(__file__),'roblox.luau')).read()]
b=["local R=(function()\n"+o[0]+"\nend)()"]
G="game workspace RaycastParams Instance Vector3 Vector2 CFrame Color3 UDim2 UDim Enum Random NumberRange NumberSequence ColorSequence NumberSequenceKeypoint ColorSequenceKeypoint TweenInfo Font Region3 Content task os typeof tick time warn".split()
b.append("local SRC={}")
for d,_,fs in os.walk(os.path.join(root,'src')):
    for f in sorted(fs):
        if not f.endswith('.luau'): continue
        p=os.path.relpath(os.path.join(d,f),root)
        s=open(os.path.join(d,f)).read()
        s=re.sub(r'^--!.*$','',s,flags=re.M); s=re.sub(r'^export type','type',s,flags=re.M)
        if len(s)>400000 or f in os.environ.get('SKIP','').split(','): continue
        b.append(f"SRC['{p}']=function(script,require)\nlocal "+",".join(G)+"="+",".join("R."+g for g in G)+"\nreturn (function()\n"+s+"\nend)()\nend")
b.append("R.mount(SRC,function(path,f,m) return f(m,function(x) return R.require(x,path) end) end)")
b.append(open(driver).read())
open(out,'w').write("\n".join(b))
