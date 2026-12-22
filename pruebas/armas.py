"""Saca de la TweakDB (REDmod) todas las armas del juego y calcula, con los números de perfil.reds, su
patada y cuánto se abren las balas en ráfaga. Sirve para ver si alguna queda rara sin entrar al juego.
Es una estimación: la vuelta se supone lineal, y calidad, perks y accesorios no entran."""
import random
import re,glob,os,math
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

AQUI=os.path.dirname(os.path.abspath(__file__))
P=open(os.path.join(AQUI,r"..\prototipo\r6\scripts\BlackRecoilNC\perfil.reds"),encoding="utf-8").read()
CAT={}
for bloque in re.findall(r"((?:\s*case gamedataItemType\.\w+:)+)(.*?)break;",P,re.S):
    n=lambda f,d:[float(x) for x in m[1].split(",")] if (m:=re.search(f+r"\((?:\"[^\"]+\", )?([\d., ]+)\)",bloque[1])) else d
    dat=n("Patada",[1,1,2,1.3])+n("Calienta",[.25,.12,.35])+n("Camara",[1,1])
    for t in re.findall(r"gamedataItemType\.(\w+)",bloque[0]): CAT[t]=dat
def rafaga(v,c,mira,n=30,vueltas=150):
    ciclo=v["CycleTime"]
    for b,t in (("NumShotsInBurst","CycleTime_Burst"),("NumShotsInBurstSecondary","CycleTime_BurstSecondary")):
        if v.get(b,0)>1.5 and v.get(t,0)>0: ciclo=min(ciclo,v[t])
    sube=min(max(v.get("RecoilTime",.05),.015),ciclo*.375); vuelve=min(.3,max(.07,ciclo*1.05))
    queda=max(0,1-(ciclo-sube)/vuelve); esc,tope=(c[1],c[3]) if mira else (c[0],c[2]); cal=(c[5] if mira else c[4])*min(1,max(.6,ciclo/.085))
    lo,hi=v["RecoilKickMin"]*esc,v["RecoilKickMax"]*esc; d=[]; lejos=0
    for _ in range(vueltas):
        x=y=q=0.0
        for i in range(n):
            if i: d.append(math.hypot(x,y))
            f=random.uniform(lo,hi)*(1+(tope-1)*q); a=math.radians(random.randrange(8)*45+random.uniform(-8.6,8.6))
            x+=f*math.sin(a); y+=f*math.cos(a); lejos=max(lejos,math.hypot(x,y)); x*=queda; y*=queda
            q=max(0,min(1,q+cal)-c[6]*ciclo)
    return ciclo,sube,vuelve,queda,hi,hi*tope,sorted(d)[len(d)//2],lejos
if __name__=="__main__":
    random.seed(5); filas=[]; malas=[]
    for n in rec:
        f=rec[n][2].replace("\\","/")
        if not re.fullmatch(r"Base_\w+",n) or re.search("Stats|Data|NPC|Ammo",n) or "/ranged/" not in f and "/ep1/" not in f: continue
        v=valores(n); t=campo(n,r'itemType = "ItemType\.(\w+)"')
        if t in CAT and v.get("RecoilKickMax") and v.get("CycleTime"):
            m,h=rafaga(v,CAT[t],True),rafaga(v,CAT[t],False)
            filas.append((t[4:],n[5:],v["RecoilKickMax"],m,h))
            if not .1<m[4]<6.5 or m[6]>2 or m[3]>.6: malas.append(n[5:])
    print("tipo            arma            juego | fria  caliente (mira/cadera) | desvio en rafaga (mira/cadera) | ciclo sube vuelve queda | mas lejos")
    for t,n,k,m,h in sorted(filas,key=lambda x:(x[0],x[2])):
        print(f"{t:15} {n:14} {k:6.2f} | {m[4]:4.2f} {m[5]:5.2f} {h[5]:5.2f} | {m[6]:4.2f} {h[6]:4.2f} | {m[0]:.3f} {m[1]:.3f} {m[2]:.2f} {m[3]:.2f} | {m[7]:.1f} {h[7]:.1f}")
    print(len(filas),"armas. Revisar:",", ".join(malas) or "ninguna")
