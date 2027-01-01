"""Compara los tres presets de presets.reds en varias armas, con la patada base y la curva de cansancio
medidas en el juego (2026-12-21). Comprueba también que el menú diga los mismos números que el código."""
import re,math,os,random
import modelo
from modelo import lee
EN={"Merc Veterano":"Veteran Merc","Edgerunner":"Edgerunner","Merc Novato":"Rookie Merc","Tu build":"Your Build"}   # el menú está en inglés
campos=["fuerza","crece","cansancio","desvio","ladeo","empuje"]; menu=lee("opciones.reds"); cod=lee("presets.reds")
V={n:(float(x),float(d),c) for c,d,n,x in re.findall(r'"ModSettings\.category", "([^"]*)"\)\n(?:  @[^\n]*\n)*?[^\n]*Default: ([\d.]+)\."\)\n(?:  @[^\n]*\n)*  public let (\w+): Float = ([\d.]+);',menu)}
assert len(V)==24,len(V)
P={}
for n,args in re.findall(r'this\.Pon\("([^"]+)", ([^)]*)\)',cod):
    a=[x.strip()[2:] for x in args.split(",")]
    if n=="Apagado": assert a==campos; continue                            # no tiene barras ni se usan
    assert [x.lower()[-len(c):] for x,c in zip(a,campos)]==campos,(n,a)      # cada barra en su sitio
    for x in a: assert V[x][0]==V[x][1] and V[x][2]=="Sliders in use: "+EN[n],(n,x,V[x])  # dice su valor y su categoría
    assert f'n"Sliders in use: {EN[n]}"' in lee("ajustes.reds"),n                                       # y se puede restaurar
    P[n]=[V[x][0] for x in a]
P.pop("Tu build"); P={n:P[n] for n in("Merc Veterano","Edgerunner","Merc Novato")}
for i in range(6): assert P["Merc Veterano"][i]<P["Edgerunner"][i]<=P["Merc Novato"][i],campos[i]
# El preset va primero, y cada grupo de barras solo se ve con el suyo
orden=re.findall(r'category", "([^"]*)"\)\n[^\n]*category\.order", "(\d)"\)\n(?:[^\n]*dependency", "preset=(\w+)")?',menu)
assert len(orden)==menu.count('"ModSettings.category"')==30
clave=dict(re.findall(r'case PresetRecoil\.(\w+): this\.Pon\("([^"]+)"',cod)); clave["MiBuild"]="Tu build"; assert clave.pop("Apagado")=="Apagado"
valores=re.findall(r"^  (\w+) = (\d),?$",cod,re.M); assert valores==[("Veterano","0"),("Edgerunner","1"),("Novato","2"),("MiBuild","3"),("Apagado","4")],valores   # los publicados no se mueven
assert set(re.findall(r"displayValues\.(\w+)",menu))=={v for v,_ in valores} and 'case PresetRecoil.Apagado: return n"None";' in lee("ajustes.reds")
for c,o,d in orden:
    if c.startswith("Sliders in use: "): assert o=="2" and c=="Sliders in use: "+EN[clave[d]],(c,o,d)
    else: assert (c,o,d) in(("Preset","1",""),("General (any preset)","3",""),("Pruebas","6","")),(c,o,d)
for k,n in clave.items():
    assert re.search((r"case PresetRecoil\.%s"%k if k!="MiBuild" else "default")+r': return n"Sliders in use: %s";'%EN[n],lee("ajustes.reds")),n
CURVA=[(100,1),(76,1.01),(60,1.05),(43,1.15),(28,1.38),(14,1.77),(0,2)]   # stamina -> patada del juego
def cansa(s):
    for (a,x),(b,y) in zip(CURVA,CURVA[1:]):
        if s>=b: return y+(x-y)*(s-b)/(a-b)
    return 2
# patada del juego sin cansancio, clase, segundos entre balas, stamina por bala, balas por ráfaga, tiro a tiro
ARMAS={"Ajax":(.9,"Fusil",.133,12,12,False),"Guillotine":(.62,"Subfusil",.075,4,12,False),"Unity":(2.09,"Pistola",.3,12,12,True),"Satara":(12.3,"Escopeta",.3,69,2,True)}
CLASES={c.nombre:c for c in modelo.tabla().values()}
random.seed(3)
med=lambda v:sum(math.hypot(*p) for p in v)/len(v)
print("grados      preset         | llega la mira: 1a bala  última mira/cadera | le falta por volver mira/cadera")
for n,(k,cl,ci,gasta,balas,semi) in ARMAS.items():
    antes=0
    for p,(f,cr,ca,de,_,_) in P.items():
        cansado=lambda i:1+(cansa(max(0,100-gasta*(i+1)))-1)*ca/100
        o=[]
        for mira in True,False:
            r=[modelo.mod(CLASES[cl],k,ci,mira,balas,f,cr,de,cansado,lento=modelo.lento(ci,semi)) for _ in range(600)]
            o.append((med([a[0] for a,_ in r]),med([a[-1] for a,_ in r]),med([b[-1] for _,b in r])))
        assert o[1][1]>antes,(n,p); antes=o[1][1]
        print(f"{n:11} {p:14} | {o[0][0]:18.2f} {o[0][1]:12.2f} / {o[1][1]:.2f}    | {o[0][2]:.2f} / {o[1][2]:.2f}")
# Los grados que se publican: el Ajax descansado, primera bala y octava, como los dan el README y herramientas/figuras.py
fila=modelo.armas()["ajax"]; ajax=CLASES["Fusil"].con(fila); publica=[]
for p,(f,cr,_,de,_,_) in P.items():
    random.seed(3); r={m:[[math.hypot(*a[i]) for i in (0,7)] for a,_ in (modelo.mod(ajax,fila[0],.133,m,8,f,cr,de) for _ in range(3000))] for m in (True,False)}
    publica.append(tuple(round(sum(x[i] for x in r[m])/3000,1) for m,i in ((True,0),(True,1),(False,1))))
raiz=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); texto=lambda *f:open(os.path.join(raiz,*f),encoding="utf-8").read()
figura=re.search(r"GRADOS = (.*)",texto("herramientas","figuras.py"))[1]
assert eval(figura)==publica,(figura,publica)
for (a,b,c),en,es in zip(publica,("Veteran Merc","Edgerunner","Rookie Merc"),P):
    for n in (en,es): assert re.search(rf"\*\*{n}\*\* \| [\w ]+ \| {a}° \| {b}° \| {c}° \|",texto("README.md")),(n,a,b,c)
print("publicado (Ajax):",publica)
print("presets: bien")
