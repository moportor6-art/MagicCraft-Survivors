// Pre-renderiza las piezas de reliquia del mago (skins "maozi/...", "jianjia/..." del Player.json de Magicraft)
// como capas sueltas (detrás y delante del cuerpo) para superponerlas al mago en el juego.
// Uso: node render_capas.mjs <carpeta spine> <reliquias_skin.json> <salida> <fps> <escala> <skin_base> <anim1> ...
import fs from "fs"; import path from "path";
import { createCanvas, loadImage } from "canvas";
import * as spine from "@esotericsoftware/spine-core";
const [dir, mapa, out, fpsS, scaleS, base, ...anims] = process.argv.slice(2);
const fps = +fpsS, scale = +scaleS, EXP = 0.4;
const atlas = new spine.TextureAtlas(fs.readFileSync(path.join(dir, "Player.atlas"), "utf8"));
for (const p of atlas.pages) { const img = await loadImage(path.join(dir, p.name)); p.setTexture({ getImage: () => img, setFilters(){}, setWraps(){}, dispose(){} }); }
const json = new spine.SkeletonJson(new spine.AtlasAttachmentLoader(atlas)); json.scale = scale;
const data = json.readSkeletonData(JSON.parse(fs.readFileSync(path.join(dir, "Player.json"), "utf8").replace(/^﻿/, "")));
const sk = new spine.Skeleton(data);
const state = new spine.AnimationState(new spine.AnimationStateData(data));
function drawTri(ctx, img, x0,y0,x1,y1,x2,y2, u0,v0,u1,v1,u2,v2) {
  ctx.save(); ctx.beginPath(); ctx.moveTo(x0,y0); ctx.lineTo(x1,y1); ctx.lineTo(x2,y2); ctx.closePath(); ctx.clip();
  const w=img.width,h=img.height; u0*=w;u1*=w;u2*=w;v0*=h;v1*=h;v2*=h;
  const det=(u1-u0)*(v2-v0)-(u2-u0)*(v1-v0); if (Math.abs(det)<1e-6) { ctx.restore(); return; }
  const a=((x1-x0)*(v2-v0)-(x2-x0)*(v1-v0))/det, b=((y1-y0)*(v2-v0)-(y2-y0)*(v1-v0))/det;
  const c=((x2-x0)*(u1-u0)-(x1-x0)*(u2-u0))/det, d=((y2-y0)*(u1-u0)-(y1-y0)*(u2-u0))/det;
  ctx.setTransform(a,b,c,d,x0-a*u0-c*v0,y0-b*u0-d*v0); ctx.drawImage(img,0,0); ctx.restore();
}
const QUAD=[0,1,2,2,3,0]; const verts=new Float32Array(4096*2);
function geo(slot){ const att=slot.getAttachment(); if(!att) return null;
  if (att instanceof spine.RegionAttachment){ att.computeWorldVertices(slot,verts,0,2); return {att,tris:QUAD,uvs:att.uvs,n:8}; }
  if (att instanceof spine.MeshAttachment){ const n=att.worldVerticesLength; att.computeWorldVertices(slot,0,n,verts,0,2); return {att,tris:att.triangles,uvs:att.uvs,n}; }
  return null; }
// capa: "atras" o "delante"; piezas = Set de attachments de la reliquia
function piezas_del_cuadro(piezas){
  const lista=[]; let cuerpo=-1;
  sk.drawOrder.forEach((s,i)=>{ if ((s.data.name==="Body_Q"||s.data.name==="Body_H") && s.getAttachment() && cuerpo<0) cuerpo=i; });
  sk.drawOrder.forEach((s,i)=>{ if (!s.bone.active) return; const a=s.getAttachment(); if (a && piezas.has(a)) lista.push({s, capa: (cuerpo>=0 && i<cuerpo)?"atras":"delante"}); });
  return lista;
}
function dibujar(ctx, ox, oy, lista, capa){
  for (const {s,capa:c} of lista){ if (c!==capa) continue; const g=geo(s); if(!g) continue;
    const img=g.att.region.texture.getImage(); const alpha=s.color.a*g.att.color.a; if (alpha<=0) continue;
    ctx.globalAlpha=alpha; ctx.globalCompositeOperation = s.data.blendMode===spine.BlendMode.Additive ? "lighter":"source-over";
    for (let i=0;i<g.tris.length;i+=3){ const a=g.tris[i]*2,b=g.tris[i+1]*2,c2=g.tris[i+2]*2;
      const cx=(verts[a]+verts[b]+verts[c2])/3, cy=(verts[a+1]+verts[b+1]+verts[c2+1])/3;
      const gg=(x,y)=>{const dx=x-cx,dy=y-cy,l=Math.hypot(dx,dy)||1;return [x+dx/l*EXP,y+dy/l*EXP]};
      const [x0,y0]=gg(ox+verts[a],oy-verts[a+1]),[x1,y1]=gg(ox+verts[b],oy-verts[b+1]),[x2,y2]=gg(ox+verts[c2],oy-verts[c2+1]);
      drawTri(ctx,img,x0,y0,x1,y1,x2,y2,g.uvs[a],g.uvs[a+1],g.uvs[b],g.uvs[b+1],g.uvs[c2],g.uvs[c2+1]); } }
  ctx.globalAlpha=1; ctx.globalCompositeOperation="source-over";
}
const skins=[...new Set(Object.values(JSON.parse(fs.readFileSync(mapa,"utf8"))))];
const indice={};
for (const nombre of skins){
  const acc=data.findSkin(nombre); if(!acc){ console.error("sin skin",nombre); continue; }
  const piezas=new Set(acc.getAttachments().map(e=>e.attachment));
  const mix=new spine.Skin("mix"); mix.addSkin(data.findSkin(base)); mix.addSkin(acc);
  sk.setSkin(mix); sk.setSlotsToSetupPose();
  const seguro=nombre.replace(/[^\w]+/g,"_"); const carpeta=path.join(out,seguro); fs.mkdirSync(carpeta,{recursive:true});
  const meta={fps,anims:{}};
  for (const an of anims){
    const a=data.findAnimation(an); if(!a) continue;
    const frames=Math.max(1,Math.round(a.duration*fps));
    const pose=(f)=>{ sk.setToSetupPose(); state.setAnimation(0,an,true); state.update(f/fps); state.apply(sk); sk.updateWorldTransform(spine.Physics.update); };
    for (const capa of ["atras","delante"]){
      let minX=1e9,minY=1e9,maxX=-1e9,maxY=-1e9, hay=false;
      for (let f=0;f<frames;f++){ pose(f); for (const {s,capa:c} of piezas_del_cuadro(piezas)){ if(c!==capa) continue; const g=geo(s); if(!g) continue; hay=true;
        for (let k=0;k<g.n;k+=2){ minX=Math.min(minX,verts[k]); maxX=Math.max(maxX,verts[k]); minY=Math.min(minY,verts[k+1]); maxY=Math.max(maxY,verts[k+1]); } } }
      if(!hay) continue;
      const pad=3, W=Math.ceil(maxX-minX)+pad*2, H=Math.ceil(maxY-minY)+pad*2;
      const cols=Math.min(frames,8), rows=Math.ceil(frames/cols);
      const hoja=createCanvas(W*cols,H*rows); const ctx=hoja.getContext("2d");
      for (let f=0;f<frames;f++){ pose(f); const fx=(f%cols)*W, fy=Math.floor(f/cols)*H; ctx.save(); ctx.beginPath(); ctx.rect(fx,fy,W,H); ctx.clip(); dibujar(ctx,fx+pad-minX,fy+pad+maxY,piezas_del_cuadro(piezas),capa); ctx.restore(); }
      fs.writeFileSync(path.join(carpeta,`${an}_${capa}.png`), hoja.toBuffer("image/png"));
      meta.anims[an]=meta.anims[an]||{}; meta.anims[an][capa]={frames,cols,w:W,h:H,pivot:[pad-minX,pad+maxY]};
    }
  }
  fs.writeFileSync(path.join(carpeta,"meta.json"),JSON.stringify(meta));
  indice[nombre]=seguro; console.log(nombre, Object.keys(meta.anims).length);
}
fs.writeFileSync(path.join(out,"indice.json"),JSON.stringify(indice,null,1));
