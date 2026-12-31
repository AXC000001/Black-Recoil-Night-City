"""Saca de la TweakDB (REDmod) todas las armas del juego y calcula, con los números de perfil.reds, su
patada y cuánto se abren las balas en ráfaga. Sirve para ver si alguna queda rara sin entrar al juego.
Es una estimación: calidad, perks y accesorios no entran."""
import glob,math,os,random,re
import modelo
R=os.path.join(os.environ["CP2077"],"tools","redmod","tweaks")   # CP2077: carpeta del juego, con REDmod instalado
rec={}
for f in glob.glob(R+r"\**\*.tweak",recursive=True):
    s=open(f,encoding="utf-8",errors="replace").read()
    for m in re.finditer(r"^(\w+)\s*:\s*(\w+(?:\.\w+)?)\s*\n\{(.*?)^\}",s.replace("\r",""),re.S|re.M):
        rec[m[1]]=(m[2].split(".")[-1],m[3],f)
def mods(g):
    b=rec.get(g,("","",""))[1]; o=[]
    for m in re.finditer(r"value = (-?[\d.]+)\.?f?;\s*\} : (\w+)Modifier\b",b):
        if m[2]!="ConstantStat": o.append((m[2],"Additive",float(m[1])))
    for m in re.finditer(r'statType = "BaseStats\.(\w+)";\s*modifierType = "(\w+)";\s*value = (-?[\d.]+)f?;\s*\} : ConstantStatModifier',b): o.append((m[1],m[2],float(m[3])))
    return o
def cadena(n):
    c=[]
    while n in rec: c.append(n); n=rec[n][0]
    return c
def valores(n):
    v={}; grupos=[]
    for r in cadena(n):
        m=re.search(r"^\tstatModifierGroups (\+?=)\s*\[(.*?)\]",rec[r][1],re.S|re.M)
        if m:
            grupos+=re.findall(r"Items\.(\w+)",m[2])
            if m[1]=="=": break
    mult={}
    for g in grupos:
        for s,t,x in mods(g):
            if t=="Additive": v[s]=v.get(s,0)+x
            else: mult[s]=mult.get(s,1)*x if t=="Multiplier" else mult.get(s,1)*(1+x)
    for s in mult:
        if s in v: v[s]*=mult[s]
    return v
def campo(n,c):
    for r in cadena(n):
        m=re.search(c,rec[r][1])
        if m: return m[1]
    return "?"

def ciclo(v):
    c=v["CycleTime"]
    for b,t in (("NumShotsInBurst","CycleTime_Burst"),("NumShotsInBurstSecondary","CycleTime_BurstSecondary")):
        if v.get(b,0)>1.5 and v.get(t,0)>0: c=min(c,v[t])
    return max(c,.04)
if __name__=="__main__":
    random.seed(5); filas=[]; raras=[]; clases=modelo.tabla()
    med=lambda v:sum(math.hypot(*p) for p in v)/len(v)
    for n in rec:
        f=rec[n][2].replace("\\","/")
        if not re.fullmatch(r"Base_\w+",n) or re.search("Stats|Data|NPC|Ammo",n) or "/ranged/" not in f and "/ep1/" not in f: continue
        v=valores(n); t=campo(n,r'itemType = "ItemType\.(\w+)"')
        if t in clases and v.get("RecoilKickMax") and v.get("CycleTime"):
            c,k,ci=clases[t],v["RecoilKickMax"],ciclo(v); l=modelo.lento(ci,campo(n,r'primaryTriggerMode = .*?TriggerMode[.](\w+)') in ('SemiAuto','Charge'))
            r={m:[modelo.mod(c,k,ci,m,12,lento=l) for _ in range(150)] for m in (True,False)}
            d=[med([a[0] for a,_ in r[True]])]+[med([a[-1] for a,_ in r[m]]) for m in (True,False)]+[med([b[-1] for _,b in r[m]]) for m in (True,False)]
            filas.append((c.nombre,n[5:],k,k/c.referencia,ci,*d))
            if not .12<d[0]<4.2 or d[2]>5.5: raras.append(n[5:])
    assert len(filas)>=50,len(filas)
    # Los botones del panel dev piden armas que existen y que están en el grupo que dicen
    panel=open(os.path.join(modelo.SCRIPTS,r"..\..\..\bin\x64\plugins\cyber_engine_tweaks\mods\BlackRecoilNC\init.lua"),encoding="utf-8").read(); vistas=set()
    GRUPO={"Pistolas":"Pistola","Revolveres":"Revolver","Escopetas":"Escopeta","Francotiradores":"Francotirador","Fusiles de precision":"Fusil de precision","Fusiles":"Fusil","Subfusiles":"Subfusil","Ametralladoras":"Ametralladora"}
    for g,l in re.findall(r'\{ "([^"]+)", "([^"]+)" \},',panel.split("local ARMAS")[1].split("local otra")[0]):
        for x in l.split():
            n="Preset_"+x.split("=")[-1]+"_Default"; t=campo(n,r'itemType = "ItemType\.(\w+)"'); vistas.add(n)
            assert n in rec and clases[t].nombre==GRUPO[g],(g,n,t)
    # y están todas, menos el lanzacohetes, que V no usa
    todas={n for n in rec if re.fullmatch(r"Preset_\w+_Default",n) and campo(n,r'itemType = "ItemType\.(\w+)"') in clases}
    assert todas-vistas=={"Preset_RocketLauncher_Default"},todas^vistas
    print("clase              arma            juego  /típica | llega la mira: 1a bala, última mira/cadera | por volver mira/cadera | ciclo")
    for t,n,k,x,ci,a,b,c,d,e in sorted(filas,key=lambda x:(x[0],x[2])):
        print(f"{t:18} {n:14} {k:6.2f} {x:8.2f} | {a:22.2f} {b:9.2f} / {c:.2f}   | {d:12.2f} / {e:.2f}    | {ci:.3f}")
    print(len(filas),"armas. Revisar:",", ".join(raras) or "ninguna")
