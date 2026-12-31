"""El peso del tiro suelto: las semiautomáticas y las lentas pegan más, y más mientras más potentes; las automáticas se
quedan en la curva de RoN. Con las patadas que tienen las armas en el juego sin cansancio (medidas en diciembre de 2026;
Burya, Nekomata y Grad salen de la TweakDB). Apuntando, Edgerunner."""
import math, random
import modelo as m
random.seed(4)
T = {c.nombre: c for c in m.tabla().values()}; P = m.armas()
#         clase                patada ciclo tiro a tiro
ARMAS = {"Guillotine": ("Subfusil", .62, .075, False), "Copperhead": ("Fusil", .86, .09, False), "Ajax": ("Fusil", .9, .133, False),
         "Unity": ("Pistola", 2.09, .3, True), "Omaha": ("Pistola", 2.43, .178, True), "Overture": ("Revolver", 3.5, .4, True),
         "SOR-22": ("Fusil de precision", 4.2, .5, True), "Burya": ("Revolver", 7.2, .6, True), "Satara": ("Escopeta", 12.3, .3, True),
         "Nekomata": ("Francotirador", 7.2, .6, True), "Grad": ("Francotirador", 6.4, 2.7, True), "Carnage": ("Escopeta", 10.5, 1.25, True)}
primera = {}; cam = {}
print("arma        | 1a bala: RoN   ahora  peor suerte | cámara: ladeo  empuje  dura  llega arriba")
for n, (c, k, ci, semi) in ARMAS.items():
    c, l = T[c].con(P[n.lower().replace("-", "")]), m.lento(ci, semi)
    v = lambda l: [math.hypot(*m.mod(c, k, ci, True, 1, lento=l)[0][0]) for _ in range(1500)]
    a, b = v(0), v(l); primera[n] = sum(b) / len(b); cam[n] = c.camara(k, ci, semi)
    print(f"{n:11} | {sum(a) / len(a):12.2f} {primera[n]:7.2f} {min(b):12.2f} | {cam[n][0] * 3.5:13.1f} {cam[n][1] * 1.7:7.1f} {cam[n][2]:5.2f} {cam[n][2] * cam[n][3]:8.3f}")
    if semi:
        assert primera[n] > 1.8 * sum(a) / len(a) and min(b) > .6 * max(b), n
        assert .06 < cam[n][2] * cam[n][3] < .08, (n, "la cámara tiene que llegar arriba rápido")
    else: assert l == 0 and cam[n][3] == .5, (n, "una automática no cambia")
orden = "Copperhead", "Unity", "Overture", "Nekomata", "Carnage"
for a, b in zip(orden, orden[1:]): assert primera[a] < primera[b] and cam[a][1] <= cam[b][1], (a, b)
assert max(primera.values()) < 4.5 and cam["Carnage"][0] >= 2.6 and cam["Carnage"][1] >= 2.6   # la Carnage que ya gustaba
print("peso: bien")
