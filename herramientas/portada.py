# Black Recoil - Night City. Copyright (C) 2026 AXC000001
# SPDX-License-Identifier: GPL-3.0-only
"""Dibuja publicar/portada.png (1920x1080): apuntas, el disparo patea la vista, la mira regresa. Uso: python herramientas/portada.py"""
import math, os
from PIL import Image, ImageDraw, ImageFont
E, W, H, M = 3, 1920, 1080, 80
FONDO, PANEL, BORDE = (13, 15, 22), (20, 23, 33), (42, 47, 62)
TINTA, SUAVE, FIGURA = (242, 243, 245), (176, 183, 195), (58, 65, 84)
AMA, CIAN = (252, 238, 10), (0, 229, 255)
SALE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "publicar", "portada.png")

def fuente(t, peso=400):
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", round(t * E)); f.set_variation_by_axes([peso, 100]); return f
def mezcla(a, b, k): return tuple(round(x + (y - x) * k) for x, y in zip(a, b))

def portada():
    img = Image.new("RGB", (W * E, H * E), FONDO); d = ImageDraw.Draw(img)
    def texto(x, y, t, f, c, ancla="ls"): d.text((x * E, y * E), t, font=f, fill=c, anchor=ancla)
    def linea(p, c, w):
        d.line([(x * E, y * E) for x, y in p], fill=c, width=round(w * E), joint="curve")
        for x, y in (p[0], p[-1]): d.ellipse([(x - w / 2) * E, (y - w / 2) * E, (x + w / 2) * E, (y + w / 2) * E], fill=c)
    def flecha(a, b, c, w, p):
        g = math.atan2(b[1] - a[1], b[0] - a[0])
        linea([a, (b[0] - math.cos(g) * p, b[1] - math.sin(g) * p)], c, w)
        d.polygon([(b[0] * E, b[1] * E)] + [((b[0] - math.cos(g + k) * p * 1.5) * E, (b[1] - math.sin(g + k) * p * 1.5) * E) for k in (.5, -.5)], fill=c)
    def vista(cx, cy, giro, c, w, mira=True, an=420, al=250):   # lo que ve el jugador: esquinas y mira
        s, k = math.sin(math.radians(giro)), math.cos(math.radians(giro))
        r = lambda x, y: (cx + x * k - y * s, cy + x * s + y * k)
        for sx in (-1, 1):
            for sy in (-1, 1):
                x, y = sx * an / 2, sy * al / 2
                linea([r(x - sx * 52, y), r(x, y), r(x, y - sy * 52)], c, w)
        if mira:
            for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1)): linea([r(x * 14, y * 14), r(x * 38, y * 38)], c, w)
            x, y = r(0, 0); d.ellipse([(x - 5) * E, (y - 5) * E, (x + 5) * E, (y + 5) * E], fill=c)
    # título a todo lo ancho
    alto = 372
    d.rectangle([0, 0, W * E, alto * E], fill=AMA)
    def tinta_real(t):                           # borde real de las letras, sin su espacio lateral
        g = Image.new("L", (W * E, 400 * E)); ImageDraw.Draw(g).text((0, 300 * E), "BLACK RECOIL", font=fuente(t, 700), fill=255, anchor="ls")
        c = g.getbbox(); return c[0], c[1] - 300 * E, c[2], c[3] - 300 * E
    t = 200
    while (lambda c: c[2] - c[0])(tinta_real(t + 2)) <= (W - 2 * M) * E: t += 2
    caja = tinta_real(t)
    base = 66 - caja[1] / E
    d.text((M * E - caja[0], base * E), "BLACK RECOIL", font=fuente(t, 700), fill=FONDO, anchor="ls")
    texto(M, base + 72, "NIGHT CITY", fuente(46, 700), FONDO)
    texto(W - M, base + 72, "Recoil overhaul for Cyberpunk 2077", fuente(42, 600), FONDO, "rs")
    # tres momentos
    hueco = 40; an = (W - 2 * M - 2 * hueco) / 3; y0, y1 = 450, 1010
    centros = [M + an / 2 + i * (an + hueco) for i in range(3)]
    for i, cx in enumerate(centros):
        x = cx - an / 2; d.rounded_rectangle([x * E, y0 * E, (x + an) * E, y1 * E], 18 * E, fill=PANEL, outline=BORDE, width=2 * E)
    for i, (cx, (titulo, nota)) in enumerate(zip(centros, (("You aim", "Put your sights on the target"),
            ("The shot kicks", "In one of eight random directions"), ("Your sights return", "Back toward your point of aim")))):
        cy = 652
        # blanco quieto: no se mueve entre cuadros, se mueve la vista
        d.ellipse([(cx - 34) * E, (cy - 42) * E, (cx + 34) * E, (cy + 38) * E], fill=FIGURA)
        d.rounded_rectangle([(cx - 82) * E, (cy + 50) * E, (cx + 82) * E, (cy + 172) * E], 44 * E, fill=FIGURA, corners=(True, True, False, False))
        dx, dy, giro = 88, -88, 8
        if i == 0: vista(cx, cy, 0, TINTA, 7)
        elif i == 1:
            vista(cx, cy, 0, mezcla(PANEL, SUAVE, .22), 4, False)
            for k in range(8):                       # las ocho direcciones; esta vez tocó una
                u, v = math.sin(math.radians(k * 45)), -math.cos(math.radians(k * 45))
                if k != 1: flecha((cx + u * 26, cy + v * 26), (cx + u * 76, cy + v * 76), (128, 137, 158), 5, 12)
            flecha((cx + 14, cy - 14), (cx + 64, cy - 64), AMA, 9, 15)
            vista(cx + dx, cy + dy, giro, AMA, 9)
        else:
            vista(cx + dx, cy + dy, giro, mezcla(PANEL, AMA, .3), 4)
            vista(cx, cy, 0, TINTA, 7)
            flecha((cx + dx * .84, cy + dy * .84), (cx + dx * .36, cy + dy * .36), CIAN, 9, 15)
        x = cx - an / 2 + 34
        d.ellipse([x * E, 874 * E, (x + 50) * E, 924 * E], fill=AMA)
        texto(x + 25, 900, str(i + 1), fuente(32, 700), FONDO, "mm")
        texto(x + 68, 914, titulo, fuente(44, 700), TINTA)
        texto(x, 974, nota, fuente(30), SUAVE)
    img.resize((W, H), Image.LANCZOS).save(SALE, optimize=True); print(SALE)

portada()
