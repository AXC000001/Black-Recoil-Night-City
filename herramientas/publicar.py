# Black Recoil - Night City. Copyright (C) 2026 AXC000001
# SPDX-License-Identifier: GPL-3.0-only
"""Arma los paquetes para publicar, sin panel dev: el mod principal y el opcional de cromo, cada uno en su zip y con
el menú en inglés y en español.
Uso: python herramientas/publicar.py [version]. Sale en publicar/dist. Falla si queda un texto sin traducir.
Sin versión solo deja los archivos en publicar/dist/<carpeta>, para compilarlos. Nunca pisa un zip que ya existe."""
import glob, io, os, re, shutil, sys, zipfile
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIST = os.path.join(RAIZ, "publicar", "dist")
VERSION = sys.argv[1] if len(sys.argv) > 1 else None
# carpeta en publicar/dist: de dónde sale, carpeta del mod en r6/scripts y nombre del zip
MODS = {"mod": ("prototipo", "BlackRecoilNC", "Black-Recoil-Night-City"),
        "cromo": ("cromo", "BlackRecoilNC_Cromo", "Black-Recoil-Night-City-Chrome")}
DEV = {"dev.reds", "armero.reds"}
RESTOS = re.compile(r"Probar|modoDev|\bdev\.\w|//dev|Diagnostico|Armero|armero|[Ff]ingi|Hackear")
IGUALES = {"Preset", "Edgerunner (normal)"}   # se escriben igual en los dos idiomas
MENU = re.compile(r'"ModSettings\.(?:category|displayName|description|displayValues\.\w+)", "([^"]*)"')
TEXTO = re.compile(r'this\.Text\("([^"]*)",\s*"([^"]+)"\);')

def sin_dev(s):
    # Los tramos entre //dev{ y //dev}, con una línea en blanco de las que los rodean, y las líneas que acaban en //dev
    s = re.sub(r"\n?[ \t]*//dev\{[^\n]*\n.*?//dev\}\n", "\n", s, flags=re.S)
    s = re.sub(r"[^\n]*//dev\n", "", s)
    return re.sub(r"\n{3,}", "\n\n", s)

def limpios(origen, carpeta):
    """{archivo: texto} de un mod, ya sin lo de pruebas y con el menú traducido completo"""
    r = {}
    for f in sorted(glob.glob(os.path.join(RAIZ, origen, "r6", "scripts", carpeta, "*.reds"))):
        if os.path.basename(f) in DEV: continue
        s = sin_dev(re.sub(r"//   Pruebas    dev\.reds[^\n]*\n", "", io.open(f, encoding="utf-8").read()))
        assert not RESTOS.search(s), (f, RESTOS.search(s)[0])
        r[os.path.basename(f)] = s
    menu, es = set(MENU.findall(r["opciones.reds"])) - IGUALES, set(k for k, _ in TEXTO.findall(r["idioma.reds"]))
    assert menu == es, f"{carpeta}. Sin traducir: {menu - es}. De más: {es - menu}"
    return r, len(es)

zips = {d: os.path.join(DIST, f"{m[2]}-{VERSION}.zip") for d, m in MODS.items()}
hechos = [os.path.basename(z) for z in zips.values() if VERSION and os.path.exists(z)]
if hechos: sys.exit(f"Ya existe {', '.join(hechos)}: usa otra versión, ese puede estar publicado")
listos = {d: limpios(m[0], m[1]) for d, m in MODS.items()}   # los dos antes de escribir nada
for d, (archivos, textos) in listos.items():
    carpeta = MODS[d][1]; sale = os.path.join(DIST, d, "r6", "scripts", carpeta)
    shutil.rmtree(os.path.join(DIST, d), ignore_errors=True); os.makedirs(sale)
    for nombre, s in archivos.items():
        io.open(os.path.join(sale, nombre), "w", encoding="utf-8", newline="\n").write(s)
    shutil.copy(os.path.join(RAIZ, "LICENSE"), os.path.join(sale, "LICENSE.txt"))
    dicho = f"{len(archivos)} archivos, {textos} textos en español"
    if not VERSION:
        print(f"publicar/dist/{d}: {dicho}, sin zip"); continue
    with zipfile.ZipFile(zips[d], "w", zipfile.ZIP_DEFLATED) as p:
        for f in sorted(os.listdir(sale)): p.write(os.path.join(sale, f), f"r6/scripts/{carpeta}/{f}")
    print(f"{os.path.basename(zips[d])}: {dicho}, {os.path.getsize(zips[d])} bytes")
