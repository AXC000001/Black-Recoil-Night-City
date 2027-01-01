"""Simula la lista de modificadores del juego para explicar la patada que se duplicaba.

Suposición: el juego guarda cada modificador por (stat, tipo, valor), y dos iguales comparten ficha.
UncacheModifier borra la ficha; lo que siga puesto con ella ya no se puede quitar.
Repite las balas de una sesión grabada y compara la patada que queda en cada cargador con la medida.
"""
import csv, os, sys
aqui = os.path.dirname(os.path.abspath(__file__))
ruta = os.path.join(aqui, "datos", "2026-12-21_A2b_duplicado", "fuerza.csv")

class Stats:
    def __init__(s): s.fichas, s.puestos, s.n = {}, [], 0
    def poner(s, v):
        if v not in s.fichas: s.n += 1; s.fichas[v] = s.n
        s.puestos.append((s.fichas[v], v))
    def cambiar(s, viejo, nuevo):            # quitar, borrar ficha, poner: igual que UpdateModifier
        if viejo in s.fichas:
            par = (s.fichas[viejo], viejo)
            if par in s.puestos: s.puestos.remove(par)
            del s.fichas[viejo]
        if nuevo is not None: s.poner(nuevo)
    def total(s):
        r = 1.0
        for _, v in s.puestos: r *= v
        return r

filas = list(csv.DictReader(open(ruta, encoding="utf-8")))
cargadores, ant = [], -9
for r in filas:
    if float(r["t"]) - ant > .5: cargadores.append([])
    ant = float(r["t"]); cargadores[-1].append(r)

# Cansancio según stamina, sacado del primer cargador (sin nada pegado todavía)
# (3 decimales: los datos traen 4 y al dividir el 2.0 sale 1.9999)
curva = sorted({(float(r["stamina"]), round(float(r["kickmax"]) / float(r["fuerza_mod"]) / .9, 3)) for r in cargadores[0]})
def cansancio(st):
    if st >= curva[-1][0]: return 1.0
    for (a, x), (b, y) in zip(curva, curva[1:]):
        if a <= st <= b and b > a: return x + (y - x) * (st - a) / (b - a)
    return curva[0][1]

def correr(unido, espera, ritmo):
    s, juego, mio, base = Stats(), 1.0, 1.0, []
    s.poner(1.0)
    def pon(j, m):
        nonlocal juego, mio
        if unido:                            # un solo modificador: cansancio x mod
            if j * m != juego * mio: s.cambiar(juego * mio, j * m)
        else:                                # el mod y el cansancio, cada uno el suyo
            if m != mio: s.cambiar(mio if mio != 1 else None, m if m != 1 else None)
            if j != juego: s.cambiar(juego, j)
        juego, mio = j, m
    for c in cargadores:
        base.append(round(s.total(), 2))     # con todo descansado debería ser 1
        for r in c:
            pon(juego, float(r["fuerza_mod"]))       # el mod prepara la bala
            pon(cansancio(float(r["stamina"])), mio) # y llega el aviso de stamina
        calor, tope = 1.0, 2.0 if c[-1]["modo"] == "cadera" else 1.3
        pon(juego, tope)                             # la última bala deja el calor al máximo
        t, st = 0.0, 0.0
        while t < 6:                                 # soltar: cada uno baja a su ritmo
            t += 1 / 60
            if t > espera and st < 100: st += ritmo / 60; pon(cansancio(st), mio)
            if calor > 0 and int(t * 5) != int((t - 1 / 60) * 5):
                calor = max(0.0, calor - .07); pon(juego, 1 + (tope - 1) * calor)
    return base

real = [round(float(c[0]["kickmax"]) / .9, 1) for c in cargadores]
print("medido en el juego      ", real)
ok = True
for espera in .1, .5, 1.0:                           # no se midieron: tiene que salir igual con cualquiera
    for ritmo in 23, 37, 61:
        antes, ahora = correr(False, espera, ritmo), correr(True, espera, ritmo)
        print(f"espera {espera} ritmo {ritmo}: separados {antes}  unidos {ahora}")
        ok &= all(abs(a - b) < .1 for a, b in zip(real, antes)) and all(abs(a - 1) < .01 for a in ahora)

# Cambio de arma en que el juego ya apunta a la nueva (o a ninguna) al quitar los modificadores. Datos:
# Carnage del 2026-12-22, que pasó de 1 a 0.29 al guardarla con 1.1 de cansancio y el calor casi frío.
class Armas(Stats):
    def en(s, arma): return [v for a, _, v in s.puestos if a == arma]
    def pone(s, arma, v):
        s.fichas.setdefault(v, len(s.fichas) + 1 + s.n); s.n += 1; s.puestos.append((arma, s.fichas[v], v))
    def quita(s, arma, v):
        if v in s.fichas and (arma, s.fichas[v], v) in s.puestos: s.puestos.remove((arma, s.fichas[v], v))
def cambio(cree, limpiar):
    s, v = Armas(), round(.75 * .35 * 1.0045 * 1.1, 2)
    s.pone("carnage", v)
    s.quita(cree, v)                          # el juego, en el arma que cree tener
    if limpiar: s.quita("carnage", v)         # BrncLimpiar
    s.fichas.pop(v, None); s.pone("ma70", 1.5)   # borra la ficha y pone la de la nueva
    s.quita("ma70", 1.5); s.fichas.pop(1.5, None); s.quita("carnage", v)
    return s.en("carnage")
for cree in "carnage", "ma70", None:
    a, b = cambio(cree, False), cambio(cree, True)
    print(f"cambio de arma, el juego cree {cree}: antes pegado {a}  ahora {b}")
    ok &= not b and a == ([] if cree == "carnage" else [.29])
# Apagar el mod a media ráfaga: la patada queda como la del juego en cada aviso de stamina, y al prenderlo no se pega nada
s, puesto = Stats(), 1.0; s.poner(1.0)
def lleva(j, fuerza, parte):                      # BrncValor; BrncDejar es (1, 1)
    global puesto
    v = (1 + (j - 1) * parte if j > 1 else j) * fuerza
    if v != puesto: s.cambiar(puesto, v); puesto = v
for vuelta in range(3):
    for st, f in (90, .4), (60, .8), (20, 1.3), (0, 2.0): lleva(cansancio(st), f, .3)
    for st in 0, 15, 40, 70, 100, 30, 0, 100:
        lleva(cansancio(st), 1, 1); ok &= abs(s.total() - cansancio(st)) < 1e-9 and len(s.puestos) == 1
print("apagar y prender a media ráfaga:", "bien" if ok else "mal")
print("bien" if ok else "NO CUADRA"); sys.exit(not ok)
