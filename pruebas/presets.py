"""Compara los tres presets de presets.reds en varias armas, con la patada base y la curva de cansancio
medidas en el juego (2026-12-21). Comprueba también que el menú diga los mismos números que el código."""
import re,os,math,random
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),r"..\prototipo\r6\scripts\BlackRecoilNC")
lee=lambda f:open(os.path.join(R,f),encoding="utf-8").read()
EN={"Merc Veterano":"Veteran Merc","Edgerunner":"Edgerunner","Merc Novato":"Rookie Merc","Tu build":"Your Build"}   # el menú está en inglés
campos=["fuerza","crece","cansancio","desvio","ladeo","empuje"]; menu=lee("ajustes.reds"); cod=lee("presets.reds")
V={n:(float(x),float(d),c) for c,d,n,x in re.findall(r'"ModSettings\.category", "([^"]*)"\)\n(?:  @[^\n]*\n)*?[^\n]*Default: ([\d.]+)\."\)\n(?:  @[^\n]*\n)*  public let (\w+): Float = ([\d.]+);',menu)}
assert len(V)==24,len(V)
P={}
for n,args in re.findall(r'this\.Pon\("([^"]+)", ([^)]*)\)',cod):
    a=[x.strip()[2:] for x in args.split(",")]
    assert [x.lower()[-len(c):] for x,c in zip(a,campos)]==campos,(n,a)      # cada barra en su sitio
    for x in a: assert V[x][0]==V[x][1] and V[x][2]=="Settings: "+EN[n],(n,x,V[x])  # dice su valor y su categoría
    assert f'n"Settings: {EN[n]}"' in menu,n                                       # y se puede restaurar
    P[n]=[V[x][0] for x in a]
P.pop("Tu build"); P={n:P[n] for n in("Merc Veterano","Edgerunner","Merc Novato")}
for i in range(6): assert P["Merc Veterano"][i]<P["Edgerunner"][i]<=P["Merc Novato"][i],campos[i]
# El preset va primero, y cada grupo de barras solo se ve con el suyo
orden=re.findall(r'category", "([^"]*)"\)\n[^\n]*category\.order", "(\d)"\)\n(?:[^\n]*dependency", "preset=(\w+)")?',menu)
assert len(orden)==menu.count('"ModSettings.category"')==30
clave=dict(re.findall(r'case PresetRecoil\.(\w+): this\.Pon\("([^"]+)"',cod)); clave["MiBuild"]="Tu build"
for c,o,d in orden:
    if c.startswith("Settings: "): assert o=="2" and c=="Settings: "+EN[clave[d]],(c,o,d)
    else: assert (c,o,d) in(("Preset","1",""),("General (any preset)","3",""),("Pruebas","4","")),(c,o,d)
for k,n in clave.items():
    assert re.search((r"case PresetRecoil\.%s"%k if k!="MiBuild" else "default")+r': return n"Settings: %s";'%EN[n],menu),n
CURVA=[(100,1),(76,1.01),(60,1.05),(43,1.15),(28,1.38),(14,1.77),(0,2)]   # stamina -> patada del juego
def cansa(s):
    for (a,x),(b,y) in zip(CURVA,CURVA[1:]):
        if s>=b: return y+(x-y)*(s-b)/(a-b)
    return 2
# kick max sin cansancio, escala, tope, topeMira, calor, calorMira, enfria, ciclo, subida, stamina por bala
ARMAS={"Ajax":(.9,1,2,1.3,.25,.12,.35,.133,.05,12),"Guillotine":(.62,1.3,1.7,1.25,.24*.88,.12*.88,.37,.075,.025,4),
 "Unity":(2.09,.75,1.3,1.1,.34,.24,.42,.3,.055,12),"Satara":(12.3,.35,1.15,1,.4,.3,.2,.3,.053,69)}
random.seed(3)
print("arma        preset         | 1a bala  8a bala mira/cadera (grados) | desvio mediano en rafaga mira/cadera")
for n,(k,e,t,tm,c,cm,en,ci,su,st) in ARMAS.items():
    antes=0
    for p,(f,cr,ca,de,_,_) in P.items():
        o=[]
        for tope,cal in((tm,cm),(t,c)):
            ds=[]; ult=0
            for _ in range(200):
                x=y=q=0; s=100
                for i in range(2 if n=="Satara" else 12):
                    if i: ds.append(math.hypot(x,y))
                    s=max(0,s-st); m=k*e*f/100*(1+(cansa(s)-1)*ca/100)*(1+(tope-1)*q*cr/100)
                    if i==0: pri=m
                    if i==(1 if n=="Satara" else 7): ult=m
                    g=m*random.uniform(.72,1); a=math.radians(random.randrange(8)*45+random.uniform(-8.6,8.6))
                    x+=g*math.sin(a); y+=g*math.cos(a); h=max(0,1-(ci-su)/(min(.3,max(.07,ci*1.05))*(.5+de/100))); x*=h; y*=h
                    q=max(0,min(1,q+cal)-en*ci)
            o.append((ult,sorted(ds)[len(ds)//2]))
        assert o[1][0]>antes,(n,p); antes=o[1][0]
        print(f"{n:11} {p:14} | {pri:5.2f}   {o[0][0]:5.2f} / {o[1][0]:5.2f} | {o[0][1]:.2f} / {o[1][1]:.2f}")
print("presets: bien")
