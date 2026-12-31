"""Cuánto se apartan las balas del punto de mira en ráfaga (Ajax), según la barra de desvío."""
import math, random, statistics as st
import modelo
random.seed(3)
fusil = next(c for c in modelo.tabla().values() if c.nombre == "Fusil")
for mira in True, False:
    antes = -1
    for d in 0, 50, 100:
        m = st.median(math.hypot(*p) for _ in range(400) for p in modelo.mod(fusil, .9, .133, mira, 30, desvio=d)[1][3:])
        print(f"{'apuntando' if mira else 'cadera   '} desvio {d:3}: mediana {m:.2f} grados = {math.tan(math.radians(m)) * 1000:.0f} cm a 10 m")
        assert m > antes, "más desvío tiene que abrir más las balas"
        antes = m
print("desvio: bien")
