"""Simula quién tiene los modificadores del mod cuando el juego manda soltar el arma.

También apaga y prende el mod a medias: apagado, ninguna arma puede llevar nada suyo.
Copia en Python de ganchos.reds, calor.reds (Revisar) y patada.reds, no el script real. Los sucesos
salen de los scripts del juego (player.script): OnItemUnequipped avisa también por la mano izquierda, y
el aviso de stamina puede llegar con otra arma o con ninguna.
Bien = la primera bala sale con el mod, y ninguna arma guardada se queda con algo puesto.
Uso: python pruebas/soltar.py [--antes] [--sin-medir]     (--antes: como la 0.1.1; --sin-medir: retomar el arma
mientras se guarda dejaba su cámara floja, visto el 2026-12-31. Con cualquiera de los dos tiene que fallar)
"""
import itertools, sys
MIDE_OTRA_VEZ = "--sin-medir" not in sys.argv

class Juego:
    def __init__(s, nuevo):
        s.nuevo, s.puestos, s.mano, s.ranura, s.arma = nuevo, set(), None, None, None
        s.retomada = s.vigila = s.apagado = False
        s.retomadas = 0
        s.guardando = s.medida_mala = False               # mientras se guarda, el arma tiene la patada a medias
    # --- el mod
    def preparar(s, a):
        medir = s.mano != a or (s.retomada and MIDE_OTRA_VEZ)
        s.arma, s.retomada = a, False
        if s.apagado: s.soltar(); return
        if s.mano != a: s.soltar(); s.mano = a
        if medir: s.medida_mala = s.guardando
        s.puestos.add(a); s.vigila = True
    def soltar(s):
        if s.mano: s.puestos.discard(s.mano)
        s.mano = None
    def revisar(s):
        if not s.nuevo: return
        tiene = s.arma is not None and s.ranura == s.arma
        if s.mano:
            if s.retomada and not tiene: s.soltar(); s.retomada = False
            return
        s.retomada = False
        if tiene: s.preparar(s.arma); s.retomada = True; s.retomadas += 1
    def repaso(s):                                    # Calor.Call, 5 veces por segundo
        if not s.vigila: return
        if s.apagado: s.vigila = False; return
        s.revisar()
        s.vigila = s.mano is not None or (s.nuevo and s.arma is not None)
    def cuadro(s):                                    # Calor.Vigilar
        if s.apagado: s.soltar()
        elif s.mano is None or s.retomada: s.revisar()
    def pon(s, apagado): s.apagado = apagado; s.cuadro()
    # --- el juego
    def sacar(s, a): s.ranura, s.guardando = a, False; s.preparar(a)      # Ready
    def quitar(s): s.soltar()                         # RemoveHandlingModifiersFromWeapon, de la que sea
    def stamina(s, a):                                # UpdateModifier con el arma que el juego cree tener
        if s.mano and a != s.mano: s.soltar()
    def destruir(s, a):
        if s.arma == a: s.arma = None

def caso(nombre, nuevo, pasos, dispara):
    j = Juego(nuevo); pasos(j)
    for _ in range(3): j.cuadro(); j.repaso()         # pausa de 0.6 s antes de tirar
    if j.apagado: return not j.puestos and j.mano is None
    return (not dispara or j.ranura in j.puestos and not j.medida_mala) and j.puestos <= {j.ranura}

def izquierda(j): j.sacar("satara"); j.quitar()
def cruzado(j): j.sacar("ajax"); j.ranura = "satara"; j.preparar("satara"); j.quitar(); j.destruir("ajax")
def stamina_nada(j): j.sacar("satara"); j.stamina(None)
def stamina_vieja(j): j.sacar("satara"); j.stamina("ajax"); j.repaso(); j.stamina("ajax")
def guardar(j): j.sacar("satara"); j.ranura = None; j.quitar(); j.destruir("satara")
def guardar_tarde(j): j.sacar("satara"); j.quitar(); j.repaso(); j.ranura = None; j.repaso(); j.destruir("satara")
def guardar_y_destruir(j): j.sacar("satara"); j.quitar(); j.repaso(); j.ranura = None; j.destruir("satara")
def arrepentirse(j): j.sacar("satara"); j.guardando = True; j.quitar(); j.repaso(); j.sacar("satara")
def normal(j): j.sacar("satara")
def apagar(j): j.sacar("satara"); j.pon(True)
def apagado_otra(j): j.pon(True); j.sacar("ajax"); j.quitar(); j.sacar("satara"); j.stamina("ajax")
def prender(j): j.pon(True); j.sacar("satara"); j.pon(False)
casos = [("empezar a guardarla y volver a sacarla", arrepentirse, True),
         ("se vacía la mano izquierda", izquierda, True), ("el arma vieja se quita después de sacar la nueva", cruzado, True),
         ("stamina sin arma", stamina_nada, True), ("stamina con el arma vieja, dos veces", stamina_vieja, True),
         ("guardar el arma", guardar, False), ("guardar: la ranura se vacía tarde", guardar_tarde, False),
         ("guardar: además se destruye antes del repaso", guardar_y_destruir, False), ("sin sorpresas", normal, True),
         ("apagar el mod con el arma en la mano", apagar, True), ("cambiar de arma con el mod apagado", apagado_otra, True),
         ("prender el mod con el arma en la mano", prender, True)]
nuevo = "--antes" not in sys.argv
mal = 0
for nombre, pasos, dispara in casos:
    b = caso(nombre, nuevo, pasos, dispara); mal += not b
    print("bien" if b else "MAL ", nombre)

# Todos los órdenes posibles de hasta 5 sucesos: al final siempre queda bien
sucesos = {"nueva": lambda j: j.sacar("ajax" if j.ranura == "satara" else "satara"), "quitar": Juego.quitar,
           "sin": lambda j: j.stamina(None), "otra": lambda j: j.stamina("vieja"), "repaso": Juego.repaso,
           "apagar": lambda j: j.pon(True), "prender": lambda j: j.pon(False),
           "vaciar": lambda j: setattr(j, "ranura", None) or j.quitar()}
fallos = total = 0
for n in range(1, 6):
    for orden in itertools.product(sucesos, repeat=n):
        def pasos(j):
            j.sacar("satara")
            for o in orden: sucesos[o](j)
        j = Juego(nuevo); pasos(j)
        total += 1; fallos += not caso("", nuevo, pasos, j.ranura is not None)
print(f"órdenes con fallo: {fallos} de {total}")
print("bien" if not mal and not fallos else "NO CUADRA"); sys.exit(bool(mal or fallos))
