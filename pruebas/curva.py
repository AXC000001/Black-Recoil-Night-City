"""¿El mod se porta como RoN? Compara, bala por bala, hasta dónde llega la mira, cuánto le falta por volver al salir la
siguiente y cuánto brinca de una a otra. Con Edgerunner y un arma que patea lo normal en su clase,
sin el peso del tiro suelto, que no es de RoN (ver peso.py)."""
import math, random, statistics as st
import modelo as m
random.seed(2)
T = {c.nombre: c for c in m.tabla().values()}
for n, v in m.RON.items():
    c = T[n]; assert (c.minimo, c.apuntar, c.cadera, c.calor_mira, c.calor, c.enfria) == v, (n, "no son los números de RoN")
largo = lambda p: math.hypot(*p)
def resumen(f, veces=1200, n=14):
    R = [f(n) for _ in range(veces)]; med = lambda g: st.mean(map(g, R))
    return [med(lambda r: largo(r[0][i])) for i in (0, 4, 13)] + [med(lambda r: largo(r[1][13])), med(lambda r: math.dist(r[0][13], r[0][12]))]
CICLO = {"Pistola": .25, "Revolver": .45, "Subfusil": .075, "Fusil": .133, "Escopeta": .6}
print("grados               | pico 1a   5a   14a | por volver  brinco")
for n, ci in CICLO.items():
    for mira in True, False:
        c = T[n]; a = resumen(lambda k: m.ron(c, ci, mira, k)); b = resumen(lambda k: m.mod(c, c.referencia, ci, mira, k))
        for q, r in ("RoN", a), ("mod", b):
            print(f"{n:9}{'mira  ' if mira else 'cadera'} {q} | {r[0]:7.2f} {r[1]:4.2f} {r[2]:5.2f} | {r[3]:10.2f} {r[4]:7.2f}")
        for i in 0, 1, 2: assert abs(b[i] / a[i] - 1) < .1, (n, mira, i, a[i], b[i])
        assert abs(b[4] / a[4] - 1) < .15, (n, mira, "brinco", a[4], b[4])
        assert abs(a[3] - b[3]) < .25, (n, mira, a[3], b[3])
        # La vuelta de 0.3 s está sacada de la forma de otras más cortas. Si en el juego quedara un 20% más o menos,
        # la mira no se tiene que ir de paseo
        for e in -.2, .2:
            r = resumen(lambda k: m.mod(c, c.referencia, ci, mira, k, error=e), 600)
            assert abs(r[2] / a[2] - 1) < .2, (n, mira, "con error", e, a[2], r[2])
print("curva: bien, el mod queda a menos del 10% de RoN en alcance y del 15% en brinco")
