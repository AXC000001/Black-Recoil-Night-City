# Black Recoil - Night City. Copyright (C) 2026 AXC000001
# SPDX-License-Identifier: GPL-3.0-only
"""Dibuja las figuras de la descripción, en inglés y en español: cómo funciona, cuánto patea cada preset y qué hace el cromo.
Los grados son los de pruebas/presets.py (Ajax) y los del cromo, los de piezas.reds. Uso: python herramientas/figuras.py"""
import math, os
from PIL import Image, ImageDraw, ImageFont
E = 3; W = 1600
FONDO, PANEL, BORDE = (13, 15, 22), (20, 23, 33), (42, 47, 62)
TINTA, SUAVE, TENUE = (242, 243, 245), (176, 183, 195), (74, 81, 98)
AMA, CIAN = (252, 238, 10), (0, 229, 255)
SALE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "publicar")

def fuente(t, peso=400):
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", t * E); f.set_variation_by_axes([peso, 100]); return f

class Lienzo:
    def __init__(s, alto):
        s.alto = alto; s.img = Image.new("RGB", (W * E, alto * E), FONDO); s.d = ImageDraw.Draw(s.img)
    def texto(s, x, y, t, f, c, ancla="ls"): s.d.text((x * E, y * E), t, font=f, fill=c, anchor=ancla)
    def caja(s, x0, y0, x1, y1, r, c, borde=None):
        s.d.rounded_rectangle([x0 * E, y0 * E, x1 * E, y1 * E], r * E, fill=c, outline=borde, width=2 * E if borde else 1)
    def linea(s, a, b, c, w): s.d.line([(a[0] * E, a[1] * E), (b[0] * E, b[1] * E)], fill=c, width=round(w * E))
    def aro(s, x, y, r, c, w=2): s.d.ellipse([(x - r) * E, (y - r) * E, (x + r) * E, (y + r) * E], outline=c, width=round(w * E))
    def punto(s, x, y, r, c):
        s.d.ellipse([(x - r) * E, (y - r) * E, (x + r) * E, (y + r) * E], fill=c)
    def flecha(s, a, b, c, w, p=13):
        g = math.atan2(b[1] - a[1], b[0] - a[0])
        s.linea(a, (b[0] - math.cos(g) * p * .8, b[1] - math.sin(g) * p * .8), c, w)
        s.d.polygon([(b[0] * E, b[1] * E)] + [((b[0] - math.cos(g + k) * p * 1.3) * E, (b[1] - math.sin(g + k) * p * 1.3) * E) for k in (.42, -.42)], fill=c)
    def parrafo(s, x, y, t, f, c, ancho, salto):
        linea = ""
        for p in t.split() + [None]:
            if p is None or s.d.textlength((linea + " " + p).strip(), font=f) > ancho * E:
                s.texto(x, y, linea, f, c); y += salto; linea = p or ""
            else: linea = (linea + " " + p).strip()
        return y
    def guardar(s, nombre):
        s.img.resize((W, s.alto), Image.LANCZOS).save(os.path.join(SALE, nombre), optimize=True); print(nombre)

def mira(l, x, y, c):
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): l.linea((x + dx * 9, y + dy * 9), (x + dx * 23, y + dy * 23), c, 3.5)
    l.punto(x, y, 3.5, c)
def polo(x, y, r, g): a = math.radians(g); return x + math.sin(a) * r, y - math.cos(a) * r

FUNCIONA = {
 "en": [("1", "The shot kicks", "Each shot moves the view in one of eight random directions."),
        ("2", "The sights return", "Your sights go back toward the point you were aiming at."),
        ("3", "Holding fire adds up", "Kicks grow while you keep firing and settle when you stop.")],
 "es": [("1", "El disparo patea", "Cada disparo mueve la vista en una de ocho direcciones al azar."),
        ("2", "La mira regresa", "La mira vuelve hacia el punto al que apuntabas."),
        ("3", "Sostener el fuego suma", "La patada crece mientras disparas y baja cuando sueltas.")]}
def funciona(idioma):
    l = Lienzo(560); m, h = 40, 32; an = (W - 2 * m - 2 * h) / 3
    for i, (n, titulo, texto) in enumerate(FUNCIONA[idioma]):
        x = m + i * (an + h); cx, cy = x + an / 2, 214
        l.caja(x, 40, x + an, 520, 14, PANEL, BORDE)
        if i == 0:
            for k in range(8):
                fuerte = k == 1
                l.flecha(polo(cx, cy, 40, k * 45), polo(cx, cy, 128, k * 45), AMA if fuerte else TENUE, 6 if fuerte else 3.5, 17 if fuerte else 13)
            mira(l, cx, cy, TINTA)
        elif i == 1:
            l.aro(cx, cy, 128, BORDE); q = polo(cx, cy, 128, 45)
            mira(l, *q, TENUE); l.flecha(polo(cx, cy, 94, 45), polo(cx, cy, 36, 45), CIAN, 6, 17); mira(l, cx, cy, TINTA)
        else:
            base = cy + 112; paso = 38; x0 = cx - 3.5 * paso
            l.linea((x0 - 30, base), (x0 + 7 * paso + 30, base), TENUE, 2)
            for k in range(8):                       # esquema: sube con cada disparo
                px, a = x0 + k * paso, 58 + k * 21
                l.d.rounded_rectangle([(px - 11) * E, (base - a) * E, (px + 11) * E, base * E], 4 * E, fill=AMA, corners=(True, True, False, False))
        l.punto(x + 50, 400, 19, AMA); l.texto(x + 50, 401, n, fuente(24, 700), FONDO, "mm")
        l.texto(x + 82, 410, titulo, fuente(30, 700), TINTA)
        l.parrafo(x + 32, 456, texto, fuente(23), SUAVE, an - 60, 32)
    l.guardar(f"como-funciona-{idioma}.png")

GRADOS = [(.2, .3, .9), (.3, .6, 1.9), (.4, .9, 3.3)]
PRESETS = {
 "en": ("How far each preset moves your sights", "Ajax rifle, standing still and rested. Simulated values, in degrees.",
        [("Veteran Merc", "Smooth"), ("Edgerunner", "Default"), ("Rookie Merc", "Brutal")],
        ("First shot", "Eighth shot, aiming", "Eighth shot, from the hip")),
 "es": ("Cuánto mueve la mira cada preset", "Fusil Ajax, quieto y descansado. Valores simulados, en grados.",
        [("Merc Veterano", "Suave"), ("Edgerunner", "De fábrica"), ("Merc Novato", "Brutal")],
        ("Primer disparo", "Octavo disparo, apuntando", "Octavo disparo, desde la cadera"))}
def presets(idioma):
    titulo, nota, nombres, medidas = PRESETS[idioma]
    l = Lienzo(560); m, h = 40, 32; an = (W - 2 * m - 2 * h) / 3
    l.texto(m, 74, titulo, fuente(36, 700), TINTA); l.texto(m, 112, nota, fuente(23), SUAVE)
    for i, (nombre, clase) in enumerate(nombres):
        x = m + i * (an + h); l.caja(x, 144, x + an, 520, 14, PANEL, BORDE)
        l.texto(x + 32, 198, nombre, fuente(30, 700), TINTA); l.texto(x + an - 32, 198, clase, fuente(23), SUAVE, "rs")
        largo = an - 64 - 78                          # misma escala en los tres
        for k, (medida, g) in enumerate(zip(medidas, GRADOS[i])):
            y = 252 + k * 90
            l.texto(x + 32, y, medida, fuente(22), SUAVE)
            fin = x + 32 + largo * g / GRADOS[-1][-1]
            l.d.rounded_rectangle([(x + 32) * E, (y + 14) * E, fin * E, (y + 36) * E], 4 * E, fill=AMA, corners=(False, True, True, False))
            l.texto(fin + 12, y + 34, f"{g:.1f}°", fuente(25, 700), TINTA)
    l.guardar(f"presets-{idioma}.png")

CROMO = {
 "en": ("Chrome: V's cyberware helps with the recoil", "Optional file. Needs the main mod.", "No chrome",
        [("Arms", "Each shot kicks less.", "Gorilla Arms", "-25%"), ("Bones", "Long bursts spread less.", "Titanium Bones", "-10%"),
         ("Joints", "Your sights return sooner.", "Bionic Joints", "-10%"), ("Legs", "Moving adds less kick.", "Lynx Paws", "+10%")],
        "You choose how much it helps", ("Off", "Soft", "Hard", "Full Metal", "Your Chrome"),
        "Values for Hard with the best piece for each part. Light weapons get less help from arms and bones."),
 "es": ("Cromo: el cuerpo de V ayuda con el retroceso", "Archivo opcional. Necesita el mod principal.", "Sin cromo",
        [("Brazos", "Cada disparo patea menos.", "Brazos de gorila", "-25%"), ("Huesos", "Las ráfagas largas se abren menos.", "Huesos de titanio", "-10%"),
         ("Articulaciones", "La mira regresa antes.", "Articulaciones biónicas", "-10%"), ("Piernas", "Moverte suma menos patada.", "Lynx Paws", "+10%")],
        "Tú eliges cuánto ayuda", ("Apagado", "Blando", "Duro", "Metálico", "Tu cromo"),
        "Valores de Duro con la mejor pieza de cada parte. Las armas ligeras reciben menos ayuda de brazos y huesos.")}
def cromo(idioma):
    titulo, nota, sin, partes, eliges, opciones, pie = CROMO[idioma]
    l = Lienzo(900); figura = (58, 65, 84)
    def tubo(c, *p):                                 # puntos (x, y, ancho): se afina de uno a otro
        for (x0, y0, a0), (x1, y1, a1) in zip(p, p[1:]):
            for k in range(121): t = k / 120; l.punto(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, (a0 + (a1 - a0) * t) / 2, c)
    l.texto(40, 80, titulo, fuente(42, 700), TINTA); l.texto(40, 120, nota, fuente(25), SUAVE)
    # V de frente: el cuerpo en gris y encima lo que es cromo
    l.caja(40, 152, 500, 724, 14, PANEL, BORDE); cx = 270
    l.d.ellipse([(cx - 32) * E, 176 * E, (cx + 32) * E, 254 * E], fill=figura)
    tubo(figura, (cx, 250, 30), (cx, 290, 34))
    l.d.polygon([(x * E, y * E) for x, y in ((cx - 76, 296), (cx - 30, 278), (cx + 30, 278), (cx + 76, 296), (cx + 62, 380), (cx + 50, 430),
                 (cx + 60, 482), (cx - 60, 482), (cx - 50, 430), (cx - 62, 380))], fill=figura)
    for s in (-1, 1):
        hombro, codo, cadera, rodilla = (cx + s * 90, 310), (cx + s * 112, 394), (cx + s * 36, 478), (cx + s * 46, 574)
        tubo(AMA, (*hombro, 42), (cx + s * 101, 350, 38), (*codo, 29), (cx + s * 121, 424, 32), (cx + s * 132, 472, 20))
        tubo(AMA, (cx + s * 133, 482, 24), (cx + s * 132, 504, 16))
        tubo(AMA, (*cadera, 54), (cx + s * 41, 522, 48), (*rodilla, 34), (cx + s * 50, 612, 38), (cx + s * 52, 676, 21))
        tubo(AMA, (cx + s * 52, 690, 18), (cx + s * 68, 694, 14))
        for q in (hombro, codo, cadera, rodilla): l.punto(*q, 12, PANEL); l.punto(*q, 7.5, CIAN)
    tubo(TINTA, (cx, 296, 7), (cx, 456, 7))
    for k, a in enumerate((40, 44, 39, 31)):           # costillas
        for s in (-1, 1): tubo(TINTA, (cx, 314 + k * 26, 6), (cx + s * a * .6, 316 + k * 26, 6), (cx + s * a, 326 + k * 26, 5))
    def numero(x, y, n): l.punto(x, y, 19, AMA); l.texto(x, y + 1, n, fuente(24, 700), FONDO, "mm")
    for n, (x, y), *ruta in (("1", (84, 440), (140, 440)), ("2", (84, 220), (190, 220), (232, 318)),
                             ("3", (456, 394), (396, 394)), ("4", (456, 626), (342, 626))):
        for a, b in zip([(x, y)] + ruta, ruta): l.linea(a, b, SUAVE, 2)
        numero(x, y, n)
    # qué cambia cada parte: gris sin cromo, amarillo con cromo; en cada cuadro lo de "sin" es la barra llena
    an, al = 498, 270
    for i, ((parte, texto, pieza, valor), queda) in enumerate(zip(partes, (.75, .9, .9, 1 / 3))):
        x, y = 532 + i % 2 * (an + 32), 152 + i // 2 * (al + 32)
        l.caja(x, y, x + an, y + al, 14, PANEL, BORDE); numero(x + 50, y + 50, str(i + 1))
        l.texto(x + 82, y + 60, parte, fuente(30, 700), TINTA); l.texto(x + 32, y + 106, texto, fuente(23), SUAVE)
        largo = an - 64 - 92
        for k, (nombre, v, c) in enumerate(((sin, 1, TENUE), (pieza, queda, AMA))):
            b = y + 156 + k * 58
            l.texto(x + 32, b, nombre, fuente(20), SUAVE)
            fin = x + 32 + largo * v
            l.d.rounded_rectangle([(x + 32) * E, (b + 10) * E, fin * E, (b + 30) * E], 4 * E, fill=c, corners=(False, True, True, False))
            cifra = valor if k else ("+30%" if i == 3 else "")
            l.texto(fin + 12, b + 29, cifra.replace("-", "–"), fuente(25, 700), TINTA)
    l.texto(40, 790, eliges, fuente(28, 700), TINTA)
    x = 1560
    for k, o in reversed(list(enumerate(opciones))):
        w = l.d.textlength(o, font=fuente(24, 700)) / E + 44; x -= w
        l.caja(x, 758, x + w, 806, 24, AMA if k == 2 else PANEL, None if k == 2 else BORDE)
        l.texto(x + w / 2, 783, o, fuente(24, 700), FONDO if k == 2 else TINTA, "mm"); x -= 14
    l.texto(40, 858, pie, fuente(22), SUAVE)
    l.guardar(f"cromo-{idioma}.png")

for idioma in ("en", "es"): funciona(idioma); presets(idioma); cromo(idioma)
