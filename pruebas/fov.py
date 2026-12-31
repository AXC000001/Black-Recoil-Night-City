"""Copia en Python de Sacudida.PonerFov (camara.reds) contra un juego simulado que se acerca al FOV
pedido como el real (2 por segundo). Si cambia una, cambiar la otra."""
import math, random
random.seed(int(__import__("sys").argv[1]) if len(__import__("sys").argv) > 1 else 7)
class Mod:
    base = escrito = leido = reloj = ult = opcion = previo = puesto = 0.0
    listo = False; activa = False; pico = .5
    def disparo(s, t, emp, dur):
        s.emp, s.previo, s.ini, s.dur, s.activa = emp, s.puesto, t, dur, True
    def cuadro(s, t, real, j):
        if not s.activa: return
        p = min(1.0, max(0.0, (t - s.ini) / s.dur))
        onda = math.sin(math.pi / 2 * p / s.pico) if p < s.pico else math.cos(math.pi / 2 * (p - s.pico) / (1 - s.pico))
        e = s.previo * (1 - p) + s.emp * onda if p < 1 else 0.0
        s.poner(e, real, j); s.puesto = e
        s.activa = p < 1 or s.escrito != s.base
    def poner(s, e, ahora, j):
        if s.emp == 0 and s.previo == 0 and s.escrito == s.base: return
        dt, actual = ahora - s.reloj, j.fov
        if actual <= 1 or dt <= 0: return
        antes, s.leido, s.reloj = s.leido, actual, ahora
        if dt > 0.25: s.listo = False; return
        av = 2 * dt / (1 + dt)
        if not s.listo:
            quieta = abs(actual - antes) < .0002
            if j.opcion != s.opcion: s.opcion, s.base, s.escrito = j.opcion, 0.0, 0.0
            if s.base <= 1:
                if not quieta: return
                s.base = s.escrito = actual
            elif quieta and ahora - s.ult > 3 and abs(actual - s.base) > .05 and abs(actual - s.escrito) > .05:
                s.base = s.escrito = actual
            s.listo = True
        if e == 0: s.escrito, s.listo = s.base, False
        else: mg = .45 if s.pico < .5 else .25; s.escrito = min(s.base * (1 + mg), max(s.base * (1 - mg), actual + .8 * (s.base * (1 - e / 100) - actual) / av))
        j.pedido = s.escrito; s.ult = ahora
class Juego: fov = pedido = opcion = 51.0
def correr(fps, tiros, ciclo=.133, lento=1.0, cambio=None, tirones=False, emp=1.7, pausa=None, golpe=.2, pico_en=.5):
    j, m, t, real, minimo, sig, n = Juego(), Mod(), 5.0, 5.0, 99.0, 5.5, 0
    m.pico = pico_en; picos, pico, quiere = [], 99.0, 51.0; t0 = tp = 0.0; llega = []
    while n < tiros or t < sig + 4:
        dt = random.uniform(.85, 1.15) / fps * (random.choice((1,) * 60 + (6,)) if tirones else 1)
        j.fov += (j.pedido - j.fov) * (1 - math.exp(-2 * dt * random.uniform(.7, 1.3))); real += dt; t += dt * lento
        if n < tiros and t >= sig:
            if n: picos.append(1 - pico / quiere); llega.append(tp - t0)
            pico = 99.0; t0 = t; m.disparo(t, emp, max(.06, min(golpe, ciclo))); n += 1
            sig = t + (ciclo if n % 30 else random.uniform(.3, 6))
            if cambio and n == tiros // 2: j.pedido = j.opcion = quiere = cambio; real += 5; pico = 99.0
            if pausa and n % 100 == 50: real += 3    # menú en pleno golpe, sin cambiar nada
        m.cuadro(t, real, j)
        if j.fov < pico: pico, tp = j.fov, t
    med = sorted(picos)[len(picos) // 2] * 100
    print(f"{fps:4} fps, {tiros} balas, final {j.fov:.3f} (quiere {quiere}), golpe visto {med:.2f}% a los {sorted(llega)[len(llega) // 2]:.3f} s, el mayor {max(picos) * 100:.2f}%")
    assert not emp or abs(m.base - quiere) < .03, f"la base se corrio a {m.base:.3f}"
    assert abs(j.fov - quiere) < .3, "el FOV no regresa"
    return med
for fps in 30, 60, 150, 240: correr(fps, 6000)
print("cambio de FOV en opciones, en pleno golpe:")
for c in 68.0, 45.0, 54.0, 49.0: correr(150, 3000, cambio=c); correr(60, 3000, cambio=c, emp=7.6)
print("menu en pleno golpe:"); correr(150, 3000, pausa=True)
print("tirones de cuadros:"); correr(60, 6000, tirones=True)
print("tiempo lento:"); correr(150, 2000, lento=.2)
print("arma rapida y tope de empuje:"); correr(150, 3000, ciclo=.06, emp=8); correr(60, 6000, emp=7.6); correr(150, 3000, emp=0)
print("escopetas lentas, golpe seco (Edgerunner 4.42, Novato 6.5, barra al tope):")
for f in 30, 60, 110, 240:
    for e in 4.42, 6.5: assert .6 * e < correr(f, 1500, ciclo=1.25, emp=e, golpe=.35, pico_en=.2) < 1.35 * e
correr(60, 3000, ciclo=1.25, emp=6.5, golpe=.35, pico_en=.2, tirones=True)
print("tiros sueltos: semiautomatica (Edgerunner 4.5, Novato 6.6) y francotirador con el tope (9.75):")
for f in 30, 45, 60, 150:
    for e in 4.5, 6.6: assert .6 * e < correr(f, 1500, ciclo=.35, emp=e, golpe=.278, pico_en=.252) < 1.35 * e
    assert .6 * 9.75 < correr(f, 1000, ciclo=1.2, emp=9.75, golpe=.35, pico_en=.2) < 1.35 * 9.75
print("escopetas rapidas:"); correr(110, 3000, ciclo=.3, emp=2.1, pico_en=.3); correr(60, 3000, ciclo=.2, emp=3.1, pico_en=.3)
print("bien")
