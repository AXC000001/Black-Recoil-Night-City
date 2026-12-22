"""Copia en Python de Sacudida.PonerLadeo (camara.reds) contra un cuadro simulado: el mod repasa el
ladeo en tres momentos y Shift reescribe la cámara en medio. Si cambia una, cambiar la otra.
Comprueba que se ve completo si algún repaso cae entre Shift y el dibujo, que nunca se acumula y que
la cámara queda limpia. No dice cuál cae ahí en el juego: eso lo mide ladeo.csv."""
import math, random, itertools
random.seed(3)
def mul(a, b):
    ai, aj, ak, ar = a; bi, bj, bk, br = b
    return (ar*bi+ai*br+aj*bk-ak*bj, ar*bj-ai*bk+aj*br+ak*bi, ar*bk+ai*bj-aj*bi+ak*br, ar*br-ai*bi-aj*bj-ak*bk)
def giro(g): return (0.0, math.sin(math.radians(g)/2), 0.0, math.cos(math.radians(g)/2))   # eje de la vista: Y
def cabeceo(g): return (math.sin(math.radians(g)/2), 0.0, 0.0, math.cos(math.radians(g)/2))
def iguales(a, b): return sum(abs(x-y) for x, y in zip(a, b)) < .0002
def angulo(a, b):       # grados entre dos giros
    return math.degrees(2*math.acos(min(1.0, abs(sum(x*y for x, y in zip(a, b))))))
NADA = giro(0)
class Mod:
    puesto = 0.0; escrito = leido = limpio = (0.0,)*4
    def poner(s, cam, ladeo):
        g = cam.leer()
        if not iguales(g, s.escrito) and not iguales(g, s.leido): s.limpio = g
        s.leido = g
        s.escrito = mul(s.limpio, giro(ladeo)); cam.valor = s.escrito; s.puesto = ladeo
class Camara:
    valor = viejo = NADA; atrasada = False
    def leer(s): return s.viejo if s.atrasada else s.valor
def correr(orden, shift, atrasada=False):
    cam, m, peor, t, dur = Camara(), Mod(), 0.0, 0.0, .133
    cam.atrasada = atrasada
    ini, prev, golpe = 0.0, 0.0, 0.0; limpio = NADA; lado = 1
    def onda():
        p = min(1.0, max(0.0, (t-ini)/dur)); return prev*(1-p) + (golpe*math.sin(math.pi*p) if p < 1 else 0)
    visto_max, raros = 0.0, 0
    for n in range(6000):
        t += random.uniform(.8, 1.2)/150
        cam.viejo = cam.valor
        if n < 5500 and t-ini > dur: lado = -lado; prev, golpe, ini = m.puesto, 3.5*lado, t
        for paso in orden:
            if paso == "shift":
                if shift: limpio = mul(cabeceo(random.uniform(-1, 1)), giro(random.uniform(-.2, .2))); cam.valor = limpio
            elif paso == "dibujo":
                d = angulo(limpio, cam.valor); visto_max = max(visto_max, d); peor = max(peor, abs(d-abs(m.puesto))); raros += abs(d-abs(m.puesto)) > .05
            elif paso == "aviso":
                if m.puesto or onda(): m.poner(cam, onda())
            elif m.puesto: m.poner(cam, onda())
    assert angulo(limpio, cam.valor) < .02, (orden, shift, "la cámara no quedó limpia")
    return visto_max, peor, raros
bien = 0
for orden in itertools.permutations(("lua", "shift", "estado", "aviso", "dibujo")):
    for shift in (False, True):
        v, peor, raros = correr(orden, shift)
        # ¿Algún repaso después de Shift y antes de dibujar? (el cuadro da la vuelta)
        i, j = orden.index("shift"), orden.index("dibujo")
        entre = orden[i+1:j] if i < j else orden[i+1:]+orden[:j]
        assert v < 3.6, (orden, shift, v, "se acumula")
        # A veces la sacudida cae justo en lo que dejamos el cuadro anterior y se confunde con lo nuestro.
        # Solo pasa con ladeos menores que lo que Shift ladea entre cuadros (.4 aquí) y dura un cuadro.
        if not shift or entre: assert peor < .4 and raros <= 6 and v > 3.4, (orden, shift, v, peor, raros)
        else: assert v < .05
        bien += 1
for orden in itertools.permutations(("lua", "estado", "aviso")):
    v = correr(orden+("dibujo",), False, atrasada=True)[0]
    assert v < 3.6, (orden, "lectura atrasada", v)
print("ladeo:", bien, "ordenes bien")
