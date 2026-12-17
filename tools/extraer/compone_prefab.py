#!/usr/bin/env python3
# 2.1.19 · Uso: python3 -I compone_prefab.py <Magicraft_Data> <salida> <id1,id2,...>
"""Compone el aspecto de un prefab de unidad del original (todos sus SpriteRenderer activos, en su pose por defecto)."""
import UnityPy, os, sys, math, json
from PIL import Image
d, out = sys.argv[1], sys.argv[2]; ids = sys.argv[3].split(',')
g=UnityPy.load(os.path.join(d,"globalgamemanagers"))
for o in g.objects:
    if o.type.name=="ResourceManager": cont=o.read().m_Container
gf=list(g.files.values())[0]; ext=[e.path for e in gf.externals]
cache={}
def obj(fid,pid):
    nombre=os.path.basename(ext[fid-1]) if fid>0 else "globalgamemanagers"
    if nombre not in cache: cache[nombre]=UnityPy.load(os.path.join(d,nombre))
    for f in cache[nombre].files.values():
        if hasattr(f,"objects") and pid in f.objects: return f.objects[pid]
def comps(go):
    for c in go.m_Component:
        co=c.component if hasattr(c,'component') else c
        try: yield co.deref() if hasattr(co,'deref') else co
        except Exception: pass
info={}
for ruta,pp in cont:
    uid=ruta.split('/')[-1]
    if not ruta.startswith('prefabs/units/') or uid not in ids or uid in info: continue
    oo=obj(pp.m_FileID,pp.m_PathID)
    if oo is None or oo.type.name!='GameObject': continue
    go=oo.read()
    capas=[]
    def visitar(go, M, activo, raiz=False):
        # M: (a,b,c,d,tx,ty) afín 2D (la raíz del prefab se guarda desactivada: se ignora)
        act = activo and (raiz or bool(getattr(go,'m_IsActive',True)))
        tr=None; srs=[]
        for x in comps(go):
            tn=x.type.name
            if tn=='Transform': tr=x.read()
            elif tn=='SpriteRenderer': srs.append(x.read())
        if tr is None: return
        p=tr.m_LocalPosition; s=tr.m_LocalScale; q=tr.m_LocalRotation
        ang=math.atan2(2*(q.w*q.z+q.x*q.y), 1-2*(q.y*q.y+q.z*q.z))
        ca,sa=math.cos(ang),math.sin(ang)
        L=(ca*s.x, -sa*s.y, sa*s.x, ca*s.y, p.x, p.y)
        a,b,c,dd,tx,ty=M
        N=(a*L[0]+b*L[2], a*L[1]+b*L[3], c*L[0]+dd*L[2], c*L[1]+dd*L[3], a*L[4]+b*L[5]+tx, c*L[4]+dd*L[5]+ty)
        for sr in srs:
            if not act or not sr.m_Enabled:
                continue
            try: sp=sr.m_Sprite.read()
            except Exception as ex:
                print('  sprite err', ex); continue
            col=sr.m_Color
            capas.append({"orden": (sr.m_SortingOrder, len(capas)), "img": sp.image, "piv": (sp.m_Pivot.x, sp.m_Pivot.y), "ppu": sp.m_PixelsToUnits,
                          "M": N, "flip": (sr.m_FlipX, sr.m_FlipY), "color": (col.r,col.g,col.b,col.a), "nombre": sp.m_Name})
        for ch in tr.m_Children:
            try: cg=ch.read().m_GameObject.read()
            except Exception: continue
            visitar(cg, N, act)
    visitar(go,(1,0,0,1,0,0),True,True)
    capas=[c for c in capas if c['nombre'].lower() not in ('shadow','shadowcircle')]
    if not capas: print(uid,'sin capas'); continue
    ppu=max(c['ppu'] for c in capas)
    # caja que lo contiene todo (en unidades del mundo)
    piezas=[]; xs=[]; ys=[]
    for c in sorted(capas,key=lambda c:c['orden']):
        im=c['img'].convert('RGBA')
        if c['flip'][0]: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        if c['flip'][1]: im=im.transpose(Image.FLIP_TOP_BOTTOM)
        r,gg,bb,aa=c['color']
        if (r,gg,bb,aa)!=(1,1,1,1):
            px=im.split(); im=Image.merge('RGBA',[px[0].point(lambda v:int(v*r)),px[1].point(lambda v:int(v*gg)),px[2].point(lambda v:int(v*bb)),px[3].point(lambda v:int(v*aa))])
        a,b,cc,dd,tx,ty=c['M']
        sx=math.hypot(a,cc); sy=math.hypot(b,dd); rot=math.degrees(math.atan2(cc,a))
        if a*dd-b*cc<0: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        esc=ppu/c['ppu']
        w,h=im.size
        im2=im.resize((max(1,round(w*sx*esc)),max(1,round(h*sy*esc))),Image.LANCZOS)
        # pivote en px de la imagen escalada (origen abajo-izquierda en Unity)
        pvx=c['piv'][0]*im2.size[0]; pvy=(1-c['piv'][1])*im2.size[1]
        if abs(rot)>0.5:
            big=Image.new('RGBA',(im2.size[0]*3,im2.size[1]*3)); big.paste(im2,(im2.size[0],im2.size[1]))
            cx,cy=im2.size[0]+pvx, im2.size[1]+pvy
            im2=big.rotate(rot, resample=Image.BICUBIC, center=(cx,cy)); pvx,pvy=cx,cy
        X=tx*ppu-pvx; Y=-ty*ppu-pvy
        piezas.append((im2,X,Y)); xs+= [X, X+im2.size[0]]; ys+=[Y, Y+im2.size[1]]
    x0,y0=min(xs),min(ys); W=int(math.ceil(max(xs)-x0)); H=int(math.ceil(max(ys)-y0))
    lienzo=Image.new('RGBA',(W,H))
    for im2,X,Y in piezas: lienzo.alpha_composite(im2,(int(round(X-x0)),int(round(Y-y0))))
    bb=lienzo.getbbox(); lienzo=lienzo.crop(bb)
    os.makedirs(out,exist_ok=True); lienzo.save(os.path.join(out,uid+'.png'))
    info[uid]={"capas":[c['nombre'] for c in sorted(capas,key=lambda c:c['orden'])],"tam":lienzo.size}
    print(uid, info[uid])
json.dump(info,open(os.path.join(out,'_info.json'),'w'),ensure_ascii=False)
