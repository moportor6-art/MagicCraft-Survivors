"""Genera data/*.json del survivor a partir de las tablas originales (Configs de Magicraft).
Uso: python3 -I tools/datos_01.py <carpeta configs extraídas> <raiz_proyecto>"""
import json, sys, os, re
C, P = sys.argv[1], sys.argv[2]
L=lambda n: json.load(open(os.path.join(C,n+".txt"),encoding="utf-8-sig"))
def limpio(t): return re.sub(r"<[^>]+>","",str(t) if t else "").replace("\\n","\n").replace("\\","\n").strip()
TS={x["id"]:x for x in L("TextConfig_Spell")}; TW={x["id"]:x for x in L("TextConfig_Wand")}; TR={x["id"]:x for x in L("TextConfig_Relic")}
es=lambda T,i: limpio((T.get(i) or {}).get("spanish_spain") or (T.get(i) or {}).get("english"))
# --- hechizos del 0.1 (todos sus niveles)
PROY={1001:"bala",1002:"bola",1003:"mariposa",1004:"laser",1006:"fuego_fatuo",1007:"agujero_negro",1008:"explosion",1010:"serpiente",
      1013:"meteorito",1014:"arcoiris",1018:"tormenta",1022:"bumeran",1023:"espada",1028:"flecha",1031:"triple",1032:"bomba",1033:"frasco",1005:"mecha",
      1009:"absorcion",1011:"rayo_continuo",1012:"mina",1015:"nova",1016:"impulso",1017:"adava",1019:"chorro",1020:"moneda",1021:"rompemagia",
      1024:"burbuja",1025:"aliento",1026:"flecha_estelar",1027:"supernova",1029:"errante",1030:"arpon",
      2001:"inv_pop",2002:"inv_craneo",2003:"inv_mano",2004:"inv_pilar",2005:"inv_grimorio",2006:"inv_genio",2007:"inv_nido"}
MODS={3001:"salva",3002:"multiple",3006:"penetracion",3009:"orbita",3010:"rastreo",3011:"autonav",3012:"rebote",3013:"separacion",
      3102:"potenciador",3103:"duracion",3105:"preciso",3106:"acelerador",3107:"rango",3014:"glacial",3111:"llama",
      3003:"dispersion",3004:"limo",3005:"veneno",3007:"cadena_rayos",3008:"suspension",3015:"parasito",3101:"trueno",3104:"ahorro",
      3108:"suero",3109:"mimico",3110:"cordon",3112:"atraccion",3113:"aluvion",3114:"autorrastreo",3115:"fusion",3116:"teleporte_final",
      3117:"orbita_libre",3118:"explosion_cadaver",3119:"caida",3120:"esencia",3121:"refraccion",3122:"indomable",3123:"sobrecarga",
      3124:"expansion",3125:"inverso",3126:"ascenso",3127:"enlace",3128:"distorsion",3129:"colapso",3130:"teleporte_medio",
      3201:"dueto",3202:"fuegos",3203:"cadena",3204:"enredo",3205:"eco"}
PAS={4002:"reserva",4003:"serenidad",4004:"modo_carga",4005:"espiritu",4006:"recarga_forzada",4007:"capacidad",4008:"resonancia",
     4010:"aumento_area",4011:"uniforme",4012:"barrera",4013:"martillo",4014:"prisma",4015:"rompe_mov",4016:"rompe_quieto",4017:"rompe_tiempo",
     4018:"rompe_lanzar",4019:"espadas_bian",4021:"enredadera",4022:"a_distancia",4023:"transformador",4024:"arpon_pasivo",4025:"ashir",
     4026:"parati",4027:"nairu"}
U0={u["id"]:u for u in L("UnitConfig")}
H=[]
for s in L("SpellConfig"):
    a=s["abilityType"]; fam=s["id"]//10
    tipo = "proyectil" if a in PROY else "modificador" if a in MODS else "pasivo" if a in PAS else None
    if not tipo or fam not in PROY and fam not in MODS and fam not in PAS: continue
    if s["level"]<1: continue
    d={k:s[k] for k in ["id","level","icon","mpCost","damage","speed","duration","knockback","radius","angle","shootCount","criticalChance",
       "shootIntervalAddSubRevise","coolDownAddSubRevise","float1","float2","float3","int1","int2","int3","isDPS","DPSDamageInterval","priceCoin","slotCost","useType"]}
    d["familia"]=fam; d["tipo"]=tipo; d["comportamiento"]=(PROY.get(a) or MODS.get(a) or PAS.get(a))
    d["nombre"]=es(TS,7000000+s["id"]) or es(TS,7000000+fam*10+1); d["desc"]=es(TS,7100000+s["id"]) or es(TS,7100000+fam*10+1)
    if d["tipo"]=="proyectil" and str(d["comportamiento"]).startswith("inv_"):
        u=U0.get(int(s["int1"]) if s["int1"]>70000 else 0) or {}
        d["tipo"]="invocacion"; d["vida_inv"]=u.get("maxHP",60); d["vel_inv"]=u.get("moveSpeed",3.0)
    d["sonido"]="SE_Spell%dShoot"%(a) if a in PROY else ""
    d["sonido_impacto"]="SE_Spell%dHit"%(a) if a in PROY else ""
    H.append(d)
# --- varitas que caen en los pisos 1 y 2 + la inicial
V=[]
for w in L("WandConfig"):
    if w["dropStage"] not in (1,2,4,6,8,101): continue
    v={k:w[k] for k in ["id","icon","dropStage","shootInterval","coolDown","angle","maxMP","mpRecovery","shootCount","criticalChance","damageCorrection","costCorrection","priceCoin",
       "int1","int2","int3","float1","float2","float3","PostSlotTriggerChargeRatio"]}
    v["ranuras"]=[(x or {}).get("id",0) for x in w["normalSlots"]]
    v["secundarias"]=[(x or {}).get("id",0) for x in w["postSlots"]]
    v["bloqueadas"]=list(w["normalSlotIsLock"] or [])
    v["secundarias_bloqueadas"]=list(w["postSlotIsLock"] or [])
    v["gatillo"]=int(str(w["postSlotTriggerType"]) or 0)
    v["habilidad"]=int(str(w["specialAbility"]) or 0)
    v["nombre"]=es(TW,5000000+w["id"]) or "Varita %d"%w["id"]; v["desc"]=es(TW,5100000+w["id"])
    V.append(v)
# --- reliquias de estadísticas
RE={1:"vida",3:"regen",5:"replica",6:"vampiro",7:"almas",14:"monedas",22:"pm",23:"pm_regen",29:"pm_muerte",34:"armadura",42:"esquiva",
    44:"ranura",46:"revivir",47:"brasas",48:"critico",51:"dano",53:"empuje",55:"dano_critico",56:"area",57:"velocidad",75:"berserker"}
R=[]
for r in L("RelicConfig"):
    if r["id"] not in RE: continue
    R.append({"id":r["id"],"efecto":RE[r["id"]],"max":r["maxCount"],"rareza":r["dropType"],
      "int1":[r["int1"]["value"],r["int1"]["valueUpgrade"]],"int2":[r["int2"]["value"],r["int2"]["valueUpgrade"]],"int3":[r["int3"]["value"],r["int3"]["valueUpgrade"]],
      "float1":[r["float1"]["value"],r["float1"]["valueUpgrade"]],"float2":[r.get("float2",{"value":0})["value"],r.get("float2",{"valueUpgrade":0})["valueUpgrade"]],
      "icono":str(r["id"]),"nombre":es(TR,4000000+r["id"]),"desc":es(TR,4100000+r["id"])})
# --- enemigos del piso 1 (vida y velocidad originales)
U={u["id"]:u for u in L("UnitConfig")}
EN={"arana":(100101,"caminar"),"arana_roja":(100102,"caminar"),"limo_agua":(100401,"saltar"),"limo_moco":(100402,"saltar"),"limo_fuego":(100411,"saltar_disparo"),
    "bolita":(100501,"rapido"),"bolita_b":(100502,"rapido"),"seta":(100801,"caminar"),"seta_roja":(100803,"caminar"),"esfera_morada":(101001,"rodar"),
    "esfera_amarilla":(101002,"rodar"),"piedra":(101601,"embestir"),"calamar":(102301,"disparar"),"ojo":(102001,"volar"),
    "gusano":(300201,"elite_carga"),"jefe1":(500101,"jefe_salto")}
E={}
for k,(i,ia) in EN.items():
    u=U[i]; E[k]={"id":i,"vida":u["maxHP"],"velocidad":u["moveSpeed"],"empuje":u["knockbackRatio"],"vuela":u["isFly"],"ia":ia,"tipo":u["unitType"],
            "restos":u["corpseCount"],"tipo_restos":u["corpseType"],"sonidos_muerte":u["deadSEs"],"efecto_muerte":u["deadEF"]}
for n,o in [("hechizos",H),("varitas",V),("reliquias",R),("enemigos",E)]:
    json.dump(o,open(os.path.join(P,"data",n+".json"),"w",encoding="utf-8"),ensure_ascii=False,indent=1)
print(len(H),"hechizos",len(V),"varitas",len(R),"reliquias",len(E),"enemigos")
