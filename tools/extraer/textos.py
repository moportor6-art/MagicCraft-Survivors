import UnityPy, sys, os, collections
d=sys.argv[1]; out=sys.argv[2]
env=UnityPy.load(os.path.join(d,"resources.assets"))
cnt=collections.Counter()
for obj in env.objects:
    cnt[obj.type.name]+=1
    if obj.type.name=="TextAsset":
        data=obj.read()
        name=data.m_Name
        txt=data.m_Script
        b = txt.encode("utf-8","surrogateescape") if isinstance(txt,str) else bytes(txt)
        open(os.path.join(out,name+".txt"),"wb").write(b)
print(cnt.most_common(40))
