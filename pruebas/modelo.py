"""Lo que comparten las pruebas: lee los números de los .reds y simula una ráfaga en RoN y en el mod.

El mod: copia en Python de Golpe (direcciones.reds), Perfil.Distancia y Calor.Actualizar. Si cambia una, cambiar
la otra. El juego: cada patada se suma a lo que la mira no ha vuelto y la vuelta empieza otra vez desde ahí, con la
forma medida en las grabaciones de los días 21 y 22 de diciembre de 2026.
RoN: copia de su main.lua. Cada bala cambia el punto al que un resorte lleva la cámara."""
import copy, math, os, random, re
SCRIPTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), r"..\prototipo\r6\scripts\BlackRecoilNC")
def lee(f): return open(os.path.join(SCRIPTS, f), encoding="utf-8").read()

# Los de RoN (config.lua, nivel 1), para que un cambio sin querer en perfil.reds se note
RON = {"Pistola": (.90, 2.35, 3.80, .24, .34, .42), "Revolver": (1.40, 2.60, 4.00, .30, .40, .30),
       "Subfusil": (.65, 2.05, 4.10, .12, .24, .37), "Fusil": (.60, 2.00, 4.50, .12, .25, .35),
       "Escopeta": (1.60, 2.80, 4.50, .30, .40, .20)}

class Clase:
    """Una fila de la tabla de perfil.reds"""
    def __init__(s, nombre, curva, calor, camara, suelto):
        s.nombre = nombre
        s.referencia, s.minimo, s.apuntar, s.cadera = curva
        s.calor_mira, s.calor, s.enfria = calor
        s.ladeo, s.empuje = camara; s.suelto, = suelto; s.vuelve = s.trepa = 1
    def con(s, fila):
        """Con lo propio de un arma: su fila de armas.reds"""
        c = copy.copy(s); patada, calibre, c.vuelve, c.trepa = fila; c.referencia = patada / calibre
        return c
    def tope(s, mira): return s.apuntar if mira else s.cadera
    def camara(s, patada, ciclo, semi):
        """(ladeo, empuje, duración, pico) de la sacudida: copia de Perfil.Pesar"""
        l = lento(ciclo, semi); p = min(1.4, max(.7, patada / s.referencia))
        dura = .2 + .15 * min(l / 1.4, 1) if l > .5 else min(.2, max(.06, ciclo))
        return min(s.ladeo * p * (1 + .2 * l), 2.7), min(s.empuje * p * (1 + .5 * l), 3), dura, .07 / dura if l > .5 else .5
    def por_bala(s, mira, ciclo): return (s.calor_mira if mira else s.calor) * min(1, max(.6, ciclo / .085))

def lento(ciclo, semi):
    """Copia de Perfil.Tiempos: 0 en las automáticas, 1 con medio segundo entre tiros"""
    return min(1.75, math.sqrt(max(0, (max(.33, ciclo) if semi and ciclo > .15 else ciclo) - .14) / .36))

def tabla():
    """{tipo de arma del juego: Clase}"""
    r = {}
    for tipos, cuerpo in re.findall(r"((?:\s*case gamedataItemType\.\w+:[^\n]*)+)(.*?)break;", lee("perfil.reds"), re.S):
        n = lambda f: [float(x) for x in re.search(f + r'\((?:"[^"]+", )?([\d., ]+)\)', cuerpo)[1].split(",")]
        c = Clase(re.search(r'Curva\("([^"]+)"', cuerpo)[1], n("Curva"), n("Calienta"), n("Camara"), n("Suelto"))
        for t in re.findall(r"gamedataItemType\.(\w+)", tipos): r[t] = c
    assert len({c.nombre for c in r.values()}) == 8, "no entiendo la tabla de perfil.reds"
    return r

def armas():
    """{sonido del arma: (patada, calibre, vuelve, trepa)}, de armas.reds"""
    r = {}
    for casos, fila in re.findall(r'((?:\s*case n"\w+":)+)\s*p\.Propia\(([\d., ]+)\); break;', lee("armas.reds")):
        for a in re.findall(r'"wea_set_(\w+)"', casos):
            assert a not in r, a; r[a] = tuple(float(x) for x in fila.split(","))
    return r

def queda(x):
    """Qué parte del pico falta por volver, con x = parte de la vuelta que ya pasó"""
    return 1 if x <= 0 else 0 if x >= .95 else (1 - x) * (1 - 1.1 * x * x)

def sortear(peor=.4):
    a, s = math.radians(random.randrange(8) * 45 + random.uniform(-8.6, 8.6)), random.uniform(peor, 1)
    return math.cos(a) * s, math.sin(a) * s

def subida(ciclo): return min(.05, ciclo * .6)

def mod(c, patada, ciclo, mira, n, fuerza=100, crece=100, desvio=50, cansa=None, vuelta=.3, tarda=.008, error=0, lento=0, cromo=(1, 1, 1)):
    """(picos, dónde está la mira al salir cada bala) en grados. patada: la del juego sin cansancio.
    cansa(i): por cuánto la multiplica la stamina. error: en cuánto se equivoca queda() respecto al juego.
    lento: ver lento(); en 0 es la curva de RoN sin el peso del tiro suelto.
    cromo: patada, trepa y vuelta de Ayuda (enchufe.reds)."""
    ref = patada / min(1.6, max(.5, patada / c.referencia))
    vuelta *= c.vuelve * (.5 + desvio / 100) * cromo[2]
    q = x = y = px = py = 0; picos, antes = [], []
    for i in range(n):
        resto = queda((ciclo - subida(ciclo)) / vuelta) if i else 0            # lo que el mod descuenta
        d = .625 * (c.minimo * (1 + c.suelto * lento) + (c.tope(mira) - c.minimo) * q * c.trepa * cromo[1] * crece / 100) * cromo[0] / ref * fuerza / 100
        dx, dy = sortear(.4 + .3 * min(lento, 1)); gx, gy = dx * d - px * resto, dy * d - py * resto
        px, py = px * resto + gx, py * resto + gy
        t = ciclo + random.uniform(0, 2 * tarda)                                # lo que hace el juego
        real = min(1, max(0, queda((t - subida(ciclo)) / vuelta) * (1 + error))) if i else 0
        k = patada * (cansa(i) if cansa else 1)
        x, y = x * real, y * real; antes.append((x, y))
        x, y = x + gx * k, y + gy * k; picos.append((x, y))
        q = max(0, min(1, q + c.por_bala(mira, ciclo)) - c.enfria * ciclo)
    return picos, antes

def ron(c, ciclo, mira, n):
    """Lo mismo en RoN, cuadro a cuadro"""
    dt = 1 / 480; q = x = y = ox = oy = 0; picos, antes = [], []
    ko, kc = math.exp(-9 * dt), 1 - math.exp(-35 * dt)
    for _ in range(n):
        antes.append((x, y)); d = c.minimo + (c.tope(mira) - c.minimo) * q
        dx, dy = sortear(); ox, oy = dx * d, dy * d
        q = min(1, q + c.por_bala(mira, ciclo))
        pasos = round(ciclo / dt); arriba = min(round(.052 / dt), pasos - 1)
        for p in range(pasos):
            q = max(0, q - c.enfria * dt); ox *= ko; oy *= ko; x += (ox - x) * kc; y += (oy - y) * kc
            if p == arriba: picos.append((x, y))
    return picos, antes
