"""Dibuja publicar/portada.png (1920x1080), hermana de la de RoN Black Recoil, con un ojo cibernético de mira. Uso: python herramientas/portada.py"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont
random.seed(77); E = 2; W, H = 1920 * E, 1080 * E
AMA, CIAN, ROJO, BLANCO, GRIS = (252, 238, 10), (0, 229, 255), (255, 45, 70), (242, 243, 245), (138, 146, 156)
def fuente(t, peso):
    f = ImageFont.truetype("C:/Windows/Fonts/bahnschrift.ttf", t * E); f.set_variation_by_axes([peso, 100]); return f
img = Image.new("RGB", (W, H), (9, 10, 15)); CX, CY = 1400 * E, 500 * E
# resplandor detrás de la mira y en el horizonte
luz = Image.new("RGB", (W // 8, H // 8)); d = ImageDraw.Draw(luz)
d.ellipse([(CX - 420 * E) // 8, (CY - 420 * E) // 8, (CX + 420 * E) // 8, (CY + 420 * E) // 8], fill=(8, 34, 46))
d.rectangle([0, 900 * E // 8, W // 8, H // 8], fill=(46, 10, 34))
luz = luz.filter(ImageFilter.GaussianBlur(44)).resize((W, H), Image.BICUBIC)
img = Image.composite(Image.new("RGB", (W, H)), img, Image.new("L", (W, H), 0))
from PIL import ImageChops
img = ImageChops.add(img, luz)
# ciudad
def ciudad(base, alto, color, ventanas):
    d = ImageDraw.Draw(img); x = -20
    while x < 1920:
        a = random.randint(46, 120); h = random.randint(alto // 3, alto); y = base - h
        d.rectangle([x * E, y * E, (x + a) * E, H], fill=color)
        if random.random() < .35: d.rectangle([(x + a // 2 - 1) * E, (y - 34) * E, (x + a // 2 + 1) * E, y * E], fill=color)
        if ventanas:
            for vy in range(y + 14, 1080, 17):
                for vx in range(x + 9, x + a - 10, 14):
                    if random.random() < .10: d.rectangle([vx * E, vy * E, (vx + 5) * E, (vy + 6) * E], fill=random.choice([(92, 84, 24), (12, 74, 84), (92, 24, 44)]))
        x += a + random.choice((0, 0, 8, 20))
ciudad(1080, 230, (19, 15, 27), False); ciudad(1080, 135, (11, 11, 17), True)
# mira: un ojo cibernético; la pupila es la retícula y alrededor hay ocho impactos en el cristal
random.seed(2077); NARANJA, MAGENTA = (255, 138, 30), (255, 30, 120)
def pol(r, g): a = math.radians(g); return CX + math.sin(a) * r * E, CY - math.cos(a) * r * E
def mezcla(a, b, k): return tuple(round(x + (y - x) * k) for x, y in zip(a, b))
def capa(): c = Image.new("RGBA", (W, H)); return c, ImageDraw.Draw(c)
def arco(d, r, g0, g1, c, w): d.arc([CX - r * E, CY - r * E, CX + r * E, CY + r * E], g0 - 90, g1 - 90, fill=c, width=round(w * E))
def disco(d, x, y, r, c): d.ellipse([x - r * E, y - r * E, x + r * E, y + r * E], fill=c)
def poner(c, brillo=0, fuerza=1):
    if brillo:
        chica = c.resize((W // 4, H // 4), Image.BOX).filter(ImageFilter.GaussianBlur(brillo * E / 4)).resize((W, H), Image.BICUBIC)
        for _ in range(fuerza): ojo.alpha_composite(chica)
    ojo.alpha_composite(c)
ojo = Image.new("RGBA", (W, H))
c, d = capa()                                             # fondo del ojo
disco(d, CX, CY, 262, (6, 9, 15, 255)); poner(c)
c, d = capa()                                             # fibras del iris, de amarillo a magenta
for n in range(1700):
    g = random.uniform(0, 360); r0 = random.uniform(98, 128); r1 = random.uniform(150, 222); giro = random.uniform(-5, 5)
    for k in range(6):
        a, b = k / 6, (k + 1) / 6; r = r0 + (r1 - r0) * a
        col = mezcla(AMA, NARANJA, min(1, (r - 98) / 60)) if r < 158 else mezcla(NARANJA, MAGENTA, min(1, (r - 158) / 55))
        d.line([pol(r, g + giro * a), pol(r0 + (r1 - r0) * b, g + giro * b)], fill=col + (round(random.uniform(120, 255) * (1 - a * .4)),), width=E)
poner(c, 14, 3)
c, d = capa()                                             # chispas claras junto a la pupila
for n in range(260):
    g = random.uniform(0, 360); r0 = random.uniform(104, 112)
    d.line([pol(r0, g), pol(r0 + random.uniform(14, 58), g + random.uniform(-2, 2))], fill=(255, 250, 190, random.randint(120, 230)), width=round(1.3 * E))
poner(c, 5, 1)
c, d = capa()                                             # placas mecánicas sobre el iris
for k in range(8):
    g = k * 45 + 22.5
    d.polygon([pol(236, g - 9), pol(236, g + 9), pol(196, g + 3), pol(196, g - 3)], fill=(9, 12, 19, 255), outline=CIAN + (150,), width=E)
    disco(d, *pol(221, g), 3, CIAN + (255,))
arco(d, 250, 0, 360, (14, 19, 28, 255), 16)
for k in range(24): arco(d, 247, k * 15 + 1.2, k * 15 + 13.8, (CIAN if k % 3 else AMA) + (210,), 3)
arco(d, 100, 0, 360, (6, 8, 12, 255), 8); arco(d, 101, 0, 360, AMA + (255,), 2.5)
poner(c, 7, 1)
c, d = capa()                                             # anillo de fuera, partido
for g0, g1, r, w, col in ((8, 82, 345, 4, CIAN), (98, 128, 345, 10, ROJO), (134, 172, 345, 4, CIAN), (188, 262, 345, 4, CIAN), (278, 308, 345, 10, AMA), (314, 352, 345, 4, CIAN),
                          (20, 70, 274, 2, CIAN), (110, 160, 274, 2, CIAN), (200, 250, 274, 2, CIAN), (290, 340, 274, 2, CIAN)): arco(d, r, g0, g1, col + (215,), w)
for k in range(120):
    if 2 < k % 30 < 28: d.line([pol(328, k * 3), pol(334 if k % 5 else 322, k * 3)], fill=CIAN + (110 if k % 5 else 220,), width=round(1.5 * E))
poner(c, 9, 1)
# ocho patadas: estela del centro al impacto y cristal roto
for k in range(8):
    g = k * 45 + random.uniform(-7, 7); r = random.uniform(286, 304) if k % 2 else random.uniform(262, 278); col = CIAN if k % 2 else AMA
    c, d = capa(); x, y = pol(r, g)
    lado = lambda q, m: pol(q, g + math.degrees(m / q))
    d.polygon([lado(112, .5), lado(r, 5), lado(r, -5), lado(112, -.5)], fill=col + (150,)); d.line([pol(120, g), (x, y)], fill=(255, 255, 255, 190), width=2 * E)
    poner(c, 8, 2)
    c, d = capa(); puntas = []
    n = random.randint(11, 14)
    for q in range(n):                                    # grietas
        a = q * 360 / n + random.uniform(-10, 10); px, py = x, y; largo = random.uniform(20, 58)
        for t in range(3):
            b = math.radians(a + random.uniform(-16, 16)); nx, ny = px + math.sin(b) * largo / 3 * E, py - math.cos(b) * largo / 3 * E
            d.line([px, py, nx, ny], fill=mezcla(col, BLANCO, .55) + (235 - 60 * t,), width=round((2.4 - .6 * t) * E)); px, py = nx, ny
            if t == 0: puntas.append((nx, ny))
    d.line(puntas + puntas[:1], fill=mezcla(col, BLANCO, .4) + (150,), width=E)
    disco(d, x, y, 13, col + (255,)); disco(d, x, y, 10.5, BLANCO + (255,)); disco(d, x, y, 8.5, (5, 6, 9, 255))
    poner(c, 8, 2)
c, d = capa()                                             # pupila y retícula
disco(d, CX, CY, 97, (4, 5, 8, 255)); poner(c)
c, d = capa()
for g in (0, 90, 180, 270): d.line([pol(30, g), pol(78, g)], fill=BLANCO + (255,), width=6 * E); d.line([pol(84, g), pol(92, g)], fill=ROJO + (255,), width=6 * E)
for g in (45, 135, 225, 315): arco(d, 62, g - 16, g + 16, ROJO + (230,), 3)
disco(d, CX, CY, 11, ROJO + (255,)); disco(d, CX, CY, 4.5, (255, 225, 225, 255)); poner(c, 11, 3)
c, d = capa()                                             # reflejo del cristal
d.pieslice([CX - 232 * E, CY - 232 * E, CX + 232 * E, CY + 232 * E], 205, 262, fill=(255, 255, 255, 20)); disco(d, CX, CY, 150, (0, 0, 0, 0)); poner(c)
# falla de imagen: franjas corridas, con rojo y cian asomando
def tinte(b, c): t = Image.new("RGBA", b.size, c + (0,)); t.putalpha(b.convert("RGBA").getchannel("A").point(lambda v: v * 7 // 10)); return t
for y0, alto, dx in ((336, 12, 24), (404, 6, -34), (574, 14, -20), (612, 6, 38)):
    caja = (0, y0 * E, W, (y0 + alto) * E); b = ojo.crop(caja); nueva = Image.new("RGBA", b.size)
    for parte, q in ((tinte(b, ROJO), dx + 8), (tinte(b, CIAN), dx - 8), (b, dx)):
        m = Image.new("RGBA", b.size); m.paste(parte, (q * E, 0)); nueva.alpha_composite(m)
    ojo.paste(nueva, caja[:2])
img = img.convert("RGBA"); img.alpha_composite(ojo); d = ImageDraw.Draw(img)
# textos
def texto(x, y, t, f, c, sep=0):
    for ch in t: d.text((x, y), ch, font=f, fill=c, anchor="ls"); x += d.textlength(ch, font=f) + sep * E
    return x
X = 150 * E
texto(X, 290 * E, "CYBERPUNK 2077  ·  MOD", fuente(34, 400), GRIS, 1)
texto(X, 440 * E, "BLACK", fuente(150, 700), BLANCO, 3)
f = fuente(232, 700); fin = X + sum(d.textlength(c, font=f) for c in "RECOIL")
texto(X - 5 * E, 634 * E, "RECOIL", f, CIAN); texto(X + 5 * E, 640 * E, "RECOIL", f, ROJO); texto(X, 637 * E, "RECOIL", f, AMA)
# etiqueta con esquina cortada
g = fuente(50, 700); t = "NIGHT CITY"; an = sum(d.textlength(c, font=g) + 7 * E for c in t) + 44 * E; y0, y1, q = 676 * E, 744 * E, 20 * E
d.polygon([(X, y0), (X + an, y0), (X + an, y1 - q), (X + an - q, y1), (X, y1)], fill=AMA); texto(X + 24 * E, 728 * E, t, g, (9, 10, 15), 7)
texto(X, 824 * E, "It kicks. It comes back. Like you to your ex.", fuente(39, 400), (205, 210, 216))
sale = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "publicar", "portada.png")
img.convert("RGB").resize((1920, 1080), Image.LANCZOS).save(sale, optimize=True); print(sale, os.path.getsize(sale), "ancho RECOIL hasta", fin / E)
