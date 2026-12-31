"""Resume lo que grabó el modo dev, por sesión y arma.
Uso: python analizar.py <carpeta con disparos.csv y muestras.csv>"""
import bisect, collections, csv, math, os, statistics as st, sys

RAFAGA = 0.3  # segundos: balas más separadas son ráfagas distintas
carpeta = sys.argv[1]

def leer(nombre):
    with open(os.path.join(carpeta, nombre), encoding="utf-8", errors="replace") as f:
        return [r for r in csv.DictReader(f) if None not in r.values()]

def dif(a, b): return (a - b + 180) % 360 - 180

def golpe(vista, t, hasta):
    """Lo más lejos que llega la vista desde el cuadro del disparo: (dirección, fuerza)."""
    i = bisect.bisect_left(vista, (t - 0.001,))
    lejos = (0.0, 0.0)
    for v in vista[i:]:
        if v[0] > min(t + 0.09, hasta): break
        p = (dif(v[2], vista[i][2]) * math.cos(math.radians(v[1])), v[1] - vista[i][1])
        if math.hypot(*p) > math.hypot(*lejos): lejos = p
    return math.degrees(math.atan2(*lejos)) % 360, math.hypot(*lejos)

vistas = collections.defaultdict(list)
for m in leer("muestras.csv"):
    vistas[m["sesion"]].append((float(m["t"]), float(m["arriba"]), float(m["rumbo"])))
grupos = collections.defaultdict(list)
for d in leer("disparos.csv"):
    grupos[d["sesion"], d["arma"]].append(d)

for (sesion, arma), balas in grupos.items():
    print(f"\n{sesion}  {arma}  {len(balas)} balas")
    print("  stats: " + ", ".join(f"{s[6:]} {st.median(float(b[s]) for b in balas):.3f}" for s in
          ("RecoilAngle", "RecoilKickMin", "RecoilKickMax", "RecoilHoldDuration", "RecoilRecoveryTime")))
    # Se recalcula con las muestras: las primeras grabaciones tomaban mal el punto de partida
    tiempos = [float(b["t"]) for b in balas] + [1e9]
    golpes = [golpe(vistas[sesion], t, sig - 0.005) for t, sig in zip(tiempos, tiempos[1:])]
    dirs = [g[0] for g in golpes if g[1] > 0.02]
    print(f"  fuerza: mediana {st.median(g[1] for g in golpes):.2f}, maxima {max(g[1] for g in golpes):.2f} grados")
    sectores = [0] * 8
    for x in dirs: sectores[int(x / 45 + 0.5) % 8] += 1
    chi = sum((k - len(dirs) / 8) ** 2 / (len(dirs) / 8) for k in sectores)
    eje = st.mean(min(x % 45, 45 - x % 45) for x in dirs)
    print(f"  sectores {sectores}  chi2 {chi:.1f} (parejo si < 14.07)")
    print(f"  distancia al eje de 45 mas cercano: {eje:.1f} (11.25 = cualquier angulo, 0 = 8 exactas)")

    # ¿Obedece el juego? En RecoilDir los positivos van a la izquierda; aquí, a la derecha
    errores = [abs(dif(g[0], -float(b["RecoilDir"]))) for g, b in zip(golpes, balas) if g[1] > 0.02]
    print(f"  direccion medida contra la pedida: error mediano {st.median(errores):.1f}, "
          f"maximo {max(errores):.1f} (90 = sin relacion)")

    rafagas = [[balas[0]]]
    for a, b in zip(balas, balas[1:]):
        if float(b["t"]) - float(a["t"]) < RAFAGA: rafagas[-1].append(b)
        else: rafagas.append([b])
    vista, antes, lejos = vistas[sesion], [], []
    for r in rafagas:
        if len(r) < 4: continue
        t0, t1 = float(r[0]["t"]), float(r[-1]["t"])
        # origen: 2 cuadros antes de la primera bala no siempre está grabado; vale el primero
        tramo = [v for v in vista if t0 - 0.001 <= v[0] <= t1 + 0.09]
        if not tramo: continue
        _, p0, y0 = tramo[0]
        dist = lambda v: math.hypot(v[1] - p0, dif(v[2], y0))
        lejos.append(max(map(dist, tramo)))
        for b in r[1:]:
            previas = [v for v in tramo if v[0] < float(b["t"]) - 0.005]
            if previas: antes.append(dist(previas[-1]))
    if antes:
        print(f"  rafagas de 4+ balas: {len(lejos)}")
        print(f"  lejos del inicio justo antes de la siguiente bala: mediana {st.median(antes):.2f} grados")
        print(f"  lo mas lejos por rafaga: mediana {st.median(lejos):.2f}, maximo {max(lejos):.2f} grados")

# Cámara (desde A4): lo que pide el script contra lo que se ve
camaras = collections.defaultdict(list)
ruta = os.path.join(carpeta, "camara.csv")
if os.path.exists(ruta):
    with open(ruta, encoding="utf-8", errors="replace") as f:
        for r in csv.DictReader(f):
            if None not in r.values(): camaras[r["sesion"]].append({k: float(v) for k, v in r.items() if k != "sesion"})
for sesion, filas in camaras.items():
    quieta = [r for r in filas if not r["ladeo_pedido"] and not r["empuje_pedido"]]
    print(f"\n{sesion}  camara, {len(filas)} cuadros")
    for ver, pide in ("ladeo", "ladeo_pedido"), ("fov", "empuje_pedido"):
        print(f"  {ver}: visto de {min(r[ver] for r in filas):.2f} a {max(r[ver] for r in filas):.2f}, "
              f"pedido de {min(r[pide] for r in filas):.2f} a {max(r[pide] for r in filas):.2f}")
    if quieta: print(f"  en reposo queda ladeo {st.median(r['ladeo'] for r in quieta):.3f} "
                     f"(ultimo {quieta[-1]['ladeo']:.3f}), fov {quieta[-1]['fov']:.2f}")
    if quieta: print(f"  FOV en reposo, primero {quieta[0]['fov']:.2f} y ultimo {quieta[-1]['fov']:.2f} "
                     f"(si baja solo, se esta acumulando)")
    for d in range(-2, 3):   # ¿con cuántos cuadros de desfase se ve lo que se pide?
        pares = [(filas[i]["ladeo"], filas[i + d]["ladeo_pedido"]) for i in range(2, len(filas) - 2)]
        if len(pares) > 2 and len({a for a, _ in pares}) > 1 and len({b for _, b in pares}) > 1:
            print(f"  ladeo visto contra pedido {d:+d} cuadros: correlacion {st.correlation(*zip(*pares)):.2f}")

ruta = os.path.join(carpeta, "dispersion.csv")
if os.path.exists(ruta):
    porsesion = collections.defaultdict(list)
    for r in leer("dispersion.csv"): porsesion[r["sesion"], r["modo"]].append(r)
    for (sesion, modo), filas in porsesion.items():
        print(f"\n{sesion}  dispersion, {len(filas)} balas {modo}: " + ", ".join(
            f"{k} {max(float(r[k]) for r in filas):.2f}" for k in filas[0] if k.startswith("Spread")) + " (maximos)")

# Con la stamina llena, la patada sin la parte del mod tiene que ser siempre la misma
ruta = os.path.join(carpeta, "fuerza.csv")
if os.path.exists(ruta):
    porsesion = collections.defaultdict(list)
    for r in leer("fuerza.csv"):
        if r["fuerza_mod"] and float(r["fuerza_mod"]) > 0: porsesion[r["sesion"]].append(r)
    for sesion, filas in porsesion.items():
        print(f"\n{sesion}  patada del juego sin el mod, por stamina:")
        for a, b in (0, 1), (1, 40), (40, 85), (85, 101):
            v = [float(r["kickmax"]) / float(r["fuerza_mod"]) for r in filas if a <= float(r["stamina"]) < b]
            if v: print(f"  {a:3}-{b - 1:3}: de {min(v):.2f} a {max(v):.2f} ({len(v)} balas)")

# ¿Llega la mira a donde el mod quería? Solo ráfagas (el primer tiro es el punto de partida) y mejor sin mover el ratón
ruta = os.path.join(carpeta, "golpe.csv")
if os.path.exists(ruta):
    porsesion = collections.defaultdict(list)
    for r in leer("golpe.csv"): porsesion[r["sesion"]].append({k: float(v) for k, v in r.items() if k != "sesion"})
    for sesion, balas in porsesion.items():
        vista, inicio, fallos = vistas[sesion], None, collections.defaultdict(list)
        for i, b in enumerate(balas):
            k = bisect.bisect_left(vista, (b["t"] - 0.001,))
            if k >= len(vista): continue
            if i == 0 or b["t"] - balas[i - 1]["t"] > 0.6: inicio, numero = vista[k], 0
            else: numero += 1
            sig = balas[i + 1]["t"] - 0.005 if i + 1 < len(balas) else 1e9
            meta = (-b["meta_izquierda"], b["meta_arriba"])
            tramo = [(dif(v[2], inicio[2]) * math.cos(math.radians(v[1])), v[1] - inicio[1])
                     for v in vista[k:] if v[0] <= min(b["t"] + 0.09, sig)] if k < len(vista) else []
            if tramo: fallos[min(numero, 10) // 5].append((min(math.dist(p, meta) for p in tramo), math.hypot(*meta)))
        print(f"\n{sesion}  a cuánto pasó la mira de su meta (mediana), por bala de la ráfaga:")
        for g, v in sorted(fallos.items()):
            print(f"  {('1 a 5', '6 a 10', '11 o más')[g]:9}: {st.median(a for a, _ in v):.2f} grados, con la meta a {st.median(b for _, b in v):.2f} ({len(v)} balas)")
