"""Saca de la TweakDB (REDmod) todas las armas del juego y calcula, con los números de perfil.reds, su
patada y cuánto se abren las balas en ráfaga. Comprueba que cada una tenga su
fila en armas.reds y que ninguna quede rara, sin entrar al juego.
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
    while n in rec and n not in c: c.append(n); n=rec[n][0]   # hay fichas que heredan de otra con su mismo nombre
    return c
def valores(n):
    v={}; grupos=[]
    for r in cadena(n):
        m=re.search(r"^\t(?:fk< StatModifierGroup >\[\] )?statModifierGroups (\+?=)\s*\[(.*?)\]",rec[r][1],re.S|re.M)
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

def ciclo(v,n,mira):
    """(segundos entre balas, ¿tiro a tiro?) desde la cadera o apuntando: copia de Perfil.Cadencia"""
    m1,m2=(campo(n,r"%sTriggerMode = .*?TriggerMode[.](\w+)"%q) for q in ("primary","secondary"))
    otro=mira and m2 not in ("?",m1); q="Secondary" if otro else ""
    b,t=v.get("NumShotsInBurst"+q,0),v.get("CycleTime_Burst"+q,0)
    return max(min(v["CycleTime"],t) if b>1.5 and t>0 else v["CycleTime"],.04), (m2 if otro else m1) in ("SemiAuto","Charge")
def peso(n):
    """Por cuánto multiplica el juego la patada según lo pesada que sea el arma"""
    g=" ".join(rec[r][1] for r in cadena(n))
    return next((x for w,x in (("VeryHeavy",1.5),("HeavyLMG",1.33),("Heavy",1.33),("Medium",1.25)) if f"EquipmentGLP.{w}Weapon\"" in g),1)
def sonido(n): return campo(n,r'audioName = "wea_set_(\w+)"')
if __name__=="__main__":
    random.seed(5); filas=[]; raras=[]; clases=modelo.tabla(); propias=modelo.armas()
    med=lambda v:sum(math.hypot(*p) for p in v)/len(v)
    tipo=lambda n:campo(n,r'itemType = "ItemType\.(\w+)"')
    # Todas las que hay en el juego, icónicas incluidas, tienen su fila, y ninguna fila sobra
    suyas={sonido(n) for n in rec if n.startswith("Preset_") and tipo(n) in clases}-{"?"}
    assert suyas==set(propias),suyas^set(propias)
    for n in rec:
        if not re.fullmatch(r"Preset_\w+_Default|Preset_Base_Slaughtomatic|Preset_Silverhand_3516",n) or tipo(n) not in clases or "RocketLauncher" in n: continue
        v=valores(n); fila=propias[sonido(n)]; k=v.get("RecoilKickMax",0)*peso(n); nombre=re.sub("^Preset_(Base_)?|_Default$|_3516$","",n).replace("Tech_Sniper_Rifle","Rasetsu")
        assert abs(k-fila[0])<.005 if k else nombre=="Warden",(n,k,fila)          # la patada escrita es la del juego
        assert .5<=fila[1]<=1.6 and .8<=fila[2]<=1.35 and .75<=fila[3]<=1.3,(n,fila)
        k=k or fila[0]; vieja=clases[tipo(n)]; c=vieja.con(fila); r={}; cam={}
        for m in (True,False):
            ci,semi=ciclo(v,n,m); r[m]=[modelo.mod(c,k,ci,m,12,lento=modelo.lento(ci,semi)) for _ in range(150)]; cam[m]=c.camara(k,ci,semi)
        ci,semi=ciclo(v,n,True); antes=med([modelo.mod(vieja,k,ci,True,1,lento=modelo.lento(ci,semi))[0][0] for _ in range(150)])
        d=[med([a[0] for a,_ in r[True]])]+[med([a[-1] for a,_ in r[m]]) for m in (True,False)]
        filas.append((c.nombre,nombre,*fila,ci,ciclo(v,n,False)[0],antes,*d,cam[True][0]*3.5,cam[True][1]*1.7))
        if not .12<d[0]<4.2 or d[2]>5.5: raras.append(nombre)
    assert len(filas)==52 and not raras,(len(filas),raras)
    uno={f[1]:f[9] for f in filas}                                                # primera bala, apuntando
    for orden in ("Kappa Lexington Liberty Unity Silverhand","Quasar Nova Overture Metel Burya","Dian Saratoga Guillotine Pulsar Borg4a",
                  "Sidewinder Ajax Umbra Kyubi","Achilles Sor22 Kolac","Ashura Nekomata Rasetsu","Zhuo Igla Testera Carnage"):
        o=[uno[x] for x in orden.split()]; assert o==sorted(o),(orden,o)
    assert uno["Grad"]>.93*max(uno.values()),"la Grad es de las más fuertes"
    # Los botones del panel dev piden armas que existen y que están en el grupo que dicen
    panel=open(os.path.join(modelo.SCRIPTS,r"..\..\..\bin\x64\plugins\cyber_engine_tweaks\mods\BlackRecoilNC\init.lua"),encoding="utf-8").read(); vistas=set()
    GRUPO={"Pistolas":"Pistola","Revolveres":"Revolver","Escopetas":"Escopeta","Francotiradores":"Francotirador","Fusiles de precision":"Fusil de precision","Fusiles":"Fusil","Subfusiles":"Subfusil","Ametralladoras":"Ametralladora"}
    for g,l in re.findall(r'\{ "([^"]+)", "([^"]+)" \},',panel.split("local ARMAS")[1].split("local otra")[0]):
        for x in l.split():
            n="Preset_"+(x.split("=")[1] if "=" in x else x+"_Default"); t=campo(n,r'itemType = "ItemType\.(\w+)"'); vistas.add(n)
            assert n in rec and clases[t].nombre==GRUPO[g],(g,n,t)
    # y están todas, menos el lanzacohetes, que V no usa
    todas={n for n in rec if re.fullmatch(r"Preset_\w+_Default|Preset_Base_Slaughtomatic|Preset_Silverhand_3516",n) and campo(n,r'itemType = "ItemType\.(\w+)"') in clases}
    assert todas-vistas=={"Preset_RocketLauncher_Default"},todas^vistas
    print("clase              arma              calibre vuelve trepa | ciclo mira/cadera | 1a bala antes  ahora | última mira/cadera | ladeo empuje")
    for t,n,k,ca,vu,tr,ci,cj,an,a,b,c,la,em in sorted(filas,key=lambda x:(x[0],x[9])):
        print(f"{t:18} {n:17} {ca:7.2f} {vu:6.2f} {tr:5.2f} | {ci:9.3f} / {cj:.3f} | {an:13.2f} {a:6.2f} | {b:11.2f} / {c:.2f} | {la:5.1f} {em:5.1f}")
    print(len(filas),"armas, todas con su fila")
