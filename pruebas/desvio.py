"""Cuánto se apartan las balas del punto de mira en ráfaga, con la patada y el regreso del Ajax.
Estimación: el golpe sube en 0.05 s y vuelve en línea recta; los de bala a bala se suman."""
import math, random, statistics as st
random.seed(3)
CICLO, SUBE, VUELVE = 0.133, 0.05, 0.14
def rafaga(ads, desvio, n=30, patada=(0.6, 0.9), fuerza=1.0):
    x = y = calor = 0.0; r = []
    queda = max(0.0, 1 - (CICLO - SUBE) / (VUELVE * (0.5 + desvio / 100)))
    for _ in range(n):
        r.append(math.hypot(x, y))
        k = random.uniform(*patada) * fuerza * (1 + ((1.3 if ads else 2.0) - 1) * calor)
        a = random.randrange(8) * math.pi / 4
        x, y = (x + k * math.cos(a)) * queda, (y + k * math.sin(a)) * queda
        calor = min(1, calor + (0.12 if ads else 0.25))
    return r
for cansado in False, True:
    for ads in True, False:
        for d in 0, 50, 100:
            v = [q for _ in range(400) for q in rafaga(ads, d, patada=(1.2, 1.8) if cansado else (.6, .9))[3:]]
            m = st.median(v)
            print(f"{'cansado ' if cansado else 'fresco  '}{'apuntando' if ads else 'cadera   '} desvio {d:3}: "
                  f"mediana {m:.2f} grados = {math.tan(math.radians(m)) * 1000:.0f} cm a 10 m".replace(f"{math.tan(math.radians(m)) * 1000:.0f} cm", f"{math.tan(math.radians(m)) * 1000:.0f} cm"))
