# Black Recoil - Night City. Copyright (C) 2026 AXC000001
# SPDX-License-Identifier: GPL-3.0-only
"""Arma el paquete para publicar, sin panel dev: un solo zip con el menú en inglés y en español.
Uso: python herramientas/publicar.py [version]. Sale en publicar/dist. Falla si queda un texto sin traducir.
Sin versión solo deja los archivos en publicar/dist/mod, para compilarlos. Nunca pisa un zip que ya existe."""
import glob, io, os, re, shutil, sys, zipfile
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERSION = sys.argv[1] if len(sys.argv) > 1 else None
DEV = {"dev.reds", "armero.reds"}
IGUALES = {"Preset", "Edgerunner (normal)"}   # se escriben igual en los dos idiomas
MENU = re.compile(r'"ModSettings\.(?:category|displayName|description|displayValues\.\w+)", "([^"]*)"')
TEXTO = re.compile(r'this\.Text\("([^"]*)",\s*"([^"]+)"\);')

def sin_dev(s):
    # Los tramos entre //dev{ y //dev}, con una línea en blanco de las que los rodean, y las líneas que acaban en //dev
    s = re.sub(r"\n?[ \t]*//dev\{[^\n]*\n.*?//dev\}\n", "\n", s, flags=re.S)
    s = re.sub(r"[^\n]*//dev\n", "", s)
    return re.sub(r"\n{3,}", "\n\n", s)

archivos = {}
for f in sorted(glob.glob(os.path.join(RAIZ, "prototipo", "r6", "scripts", "BlackRecoilNC", "*.reds"))):
    if os.path.basename(f) in DEV: continue
    s = sin_dev(re.sub(r"//   Pruebas    dev\.reds[^\n]*\n", "", io.open(f, encoding="utf-8").read()))
    assert not re.search(r"Probar|modoDev|\bdev\.\w|//dev|Diagnostico|Armero|armero", s), f
    archivos[os.path.basename(f)] = s

menu = set(MENU.findall(archivos["opciones.reds"])) - IGUALES
es = dict(TEXTO.findall(archivos["idioma.reds"]))
assert menu == set(es), f"Sin traducir: {menu - set(es)}. De más: {set(es) - menu}"

dist = os.path.join(RAIZ, "publicar", "dist")
z = os.path.join(dist, f"Black-Recoil-Night-City-{VERSION}.zip")
if VERSION and os.path.exists(z): sys.exit(f"Ya existe {os.path.basename(z)}: usa otra versión, ese puede estar publicado")
sale = os.path.join(dist, "mod", "r6", "scripts", "BlackRecoilNC")
shutil.rmtree(os.path.join(dist, "mod"), ignore_errors=True); os.makedirs(sale)
for nombre, s in archivos.items():
    io.open(os.path.join(sale, nombre), "w", encoding="utf-8", newline="\n").write(s)
shutil.copy(os.path.join(RAIZ, "LICENSE"), os.path.join(sale, "LICENSE.txt"))
if not VERSION: sys.exit(print("publicar/dist/mod:", len(archivos), "archivos, sin zip,", len(es), "textos en español"))
with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as p:
    for f in sorted(os.listdir(sale)): p.write(os.path.join(sale, f), "r6/scripts/BlackRecoilNC/" + f)
print(os.path.basename(z), len(os.listdir(sale)), "archivos,", os.path.getsize(z), "bytes,", len(es), "textos en español")
