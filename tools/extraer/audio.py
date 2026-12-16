"""Exporta AudioClip por nombre (regex) a .ogg. Uso: python3 -I audio.py <Magicraft_Data> <salida> <regex>"""
import UnityPy, os, sys, re, subprocess
d, out, pat = sys.argv[1], sys.argv[2], re.compile(sys.argv[3])
os.makedirs(out, exist_ok=True); n=0
for f in sorted(os.listdir(d)):
    if not f.endswith(".assets"): continue
    env=UnityPy.load(os.path.join(d,f))
    for o in env.objects:
        if o.type.name!="AudioClip": continue
        nm=o.peek_name()
        if not pat.search(nm): continue
        dst=os.path.join(out,nm+".ogg")
        if os.path.exists(dst): continue
        for k,data in o.read().samples.items():
            tmp=os.path.join(out,"_tmp.wav"); open(tmp,"wb").write(data)
            q="3" if nm.startswith(("BGM","Amb")) else "4"
            subprocess.run(["ffmpeg","-v","error","-y","-i",tmp,"-c:a","libvorbis","-q:a",q,dst]); os.remove(tmp); n+=1; break
print("audios",n)
