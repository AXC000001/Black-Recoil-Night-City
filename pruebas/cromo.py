"""Comprueba el mod opcional (carpeta cromo) sin entrar al juego: que las piezas de piezas.reds existen y se reconocen en
todas sus calidades, que el trato con el principal (enchufe.reds) está completo, y que ninguna combinación deja a un
arma sin patada. Con los números de los .reds, enseña cuánto ayuda en cada arma."""
import math, os, random, re
import armas, modelo
rec = armas.rec
CARPETA = os.path.join(modelo.SCRIPTS, r"..\..\..\..\cromo\r6\scripts\BlackRecoilNC_Cromo")
centro, piezas, menu, presets, atiende = (open(os.path.join(CARPETA, f + ".reds"), encoding="utf-8").read() for f in ("cromo", "piezas", "opciones", "presets", "menu"))
enchufe = modelo.lee("enchufe.reds")

# ---------- Las piezas ----------
DA = {n: (parte, float(x)) for n, parte, x in re.findall(r'case n"(\w+)": p\.(\w+) = (?:MaxF\(p\.\w+, )?([\d.]+)\)?;', piezas)}
assert len(DA) == piezas.count('case n"') == 12, DA
AREA = {"brazos": "ArmsCW", "huesos": "MusculoskeletalSystemCW", "articulaciones": "MusculoskeletalSystemCW", "piernas": "LegsCW"}
for a in set(AREA.values()): assert "gamedataEquipmentArea." + a in piezas, a
def familia(n): return armas.campo(n, r'cyberwareType = "(\w+)"')
def area(n): return armas.campo(n, r'equipArea = "EquipmentArea\.(\w+)"')
cuantas = {}
for n in rec:
    if familia(n) in DA and area(n) != "?":
        parte = DA[familia(n)][0]; assert area(n) == AREA[parte], (n, area(n), parte)
        cuantas[familia(n)] = cuantas.get(familia(n), 0) + 1
assert set(cuantas) == set(DA) - {"Johnny"}, set(DA) ^ set(cuantas)
# Ningún brazo ni pierna del juego se queda sin su fila
for n in rec:
    if re.match(r"(Iconic)?Advanced|Iconic", n) and area(n) in ("ArmsCW", "LegsCW") and familia(n) != "?": assert familia(n) in DA, (n, familia(n))

# ---------- El trato entre los dos mods ----------
CINCO = ["patada", "camara", "trepa", "vuelta", "mueve"]
for c in CINCO:
    assert f"public let {c}: Float = 1.0;" in enchufe and f"public let {c}: Float = 1.0;" in centro and f"this.{c} = cromo.{c};" in enchufe, c
    assert re.search(r"ayuda\." + c, "".join(modelo.lee(f) for f in ("perfil.reds", "calor.reds", "camara.reds"))), c   # y se usa
firma = r"\(jugador: ref<PlayerPuppet>, tipo: gamedataItemType, calibre: Float, queda: Float\) -> Void"
assert len(re.findall("func Leer" + firma, enchufe)) == 2 and len(re.findall("public func Calcular" + firma, centro)) == 1
hack = re.findall(r't"AIQuickHackStatusEffect\.(\w+)"', centro); assert set(hack) == {"HackCyberware"} and "HackCyberware" in rec

# ---------- El menú ----------
CAMPO = re.compile(r'((?:  @runtimeProperty\([^\n]*\n)+)  public let (\w+): (\w+) = ([\w.]+);')
campos = [(dict(re.findall(r'"ModSettings\.([\w.]+)", "([^"]*)"', e)), n, t, v) for e, n, t, v in CAMPO.findall(menu)]
assert len(campos) == menu.count("public let ") == 18 and all(e["mod"] == "Black Recoil Night City" for e, *_ in campos)
principal = set(re.findall(r"public let (\w+):", modelo.lee("opciones.reds")))
assert not principal & {n for _, n, _, _ in campos}, "un campo se llama igual que uno del principal"
OPCIONES = re.findall(r"^  (\w+) = \d", presets, re.M)                          # las del enum, todas con su texto
assert [k[14:] for k in campos[0][0] if k.startswith("displayValues.")] == OPCIONES and campos[0][1:3] == ("presetCromo", "PresetCromo")
assert [n for e, n, t, _ in campos if t == "Bool"] == ["restaurarCromo"] and campos[1][0]["category"] == campos[0][0]["category"] == "Chrome"
assert 'n"Black Recoil Night City", n"Chrome"' in atiende and 'n"Preset"' not in atiende and "Preset" not in {e["category"] for e, *_ in campos}   # Restaurar apaga su botón y ninguno más
PARTES = ["Brazos", "Huesos", "Articulaciones", "Piernas"]; BARRAS = {"Apagado": [0] * 4}
for p in OPCIONES[1:]:
    suyas = [(e, n, float(v)) for e, n, t, v in campos if e.get("dependency") == "presetCromo=" + p]
    assert [n for _, n, _ in suyas] == [p.lower() + x for x in PARTES], p
    assert f"case PresetCromo.{p}: piezas.Ajustar({', '.join('o.' + n for _, n, _ in suyas)}); break;" in presets, p
    cat = {e["category"] for e, *_ in suyas}; assert len(cat) == 1 and f'case PresetCromo.{p}: return n"{cat.pop()}";' in presets, p
    assert all((e["min"], e["max"], e["category.order"]) == ("0.0", "200.0", "5") for e, *_ in suyas)
    BARRAS[p] = [v for *_, v in suyas]
assert BARRAS["Normal"] == [100] * 4 and "= PresetCromo.Normal;" in menu
assert all(a < b < c for a, b, c in zip(BARRAS["Ligero"], BARRAS["Normal"], BARRAS["Fuerte"]))

# ---------- La ayuda ----------
PARTE = {}
for tipos, x in re.findall(r"((?:case gamedataItemType\.\w+:\s*)+)parte = ([\d.]+);", centro):
    for t in re.findall(r"gamedataItemType\.(\w+)", tipos): PARTE[t] = float(x)
def ayuda(puestas, tipo, calibre, queda=1, barras=(100,) * 4):
    """Copia de Cromo.Calcular, con las barras de Piezas.Ajustar"""
    p = dict.fromkeys(AREA, 0)
    for n in puestas: p[DA[n][0]] = max(p[DA[n][0]], DA[n][1])
    for x, b in zip(AREA, barras): p[x] *= b / 100
    p["piernas"] = min(1, p["piernas"])
    a = min(1, PARTE.get(tipo, 1) * min(1.3, max(.7, calibre)))
    patada = min(1, max(1 - p["brazos"] * a, min(1, .4 / queda)))
    return dict(patada=patada, camara=.5 + .5 * patada, trepa=1 - p["huesos"] * a, vuelta=1 - p["articulaciones"], mueve=1 - p["piernas"])
assert ayuda([], "Wea_Shotgun", 1) == dict.fromkeys(CINCO, 1)
for pierna, corriendo in (("CatPaws", 1.10), ("JenkinsTendons", 1.15), ("IconicJenkinsTendons", 1.15), ("BoostedTendons", 1.20), ("ReinforcedMuscles", 1.20)):
    assert abs(1 + .3 * ayuda([pierna], "Wea_Handgun", 1)["mueve"] - corriendo) < .002, pierna
assert ayuda(["CatPaws", "BoostedTendons"], "", 1) == ayuda(["CatPaws"], "", 1)          # cuenta la mejor
# El tope: los brazos nunca bajan de 40% de la de serie, y si el juego ya la dejó más abajo no quitan nada
for queda in [x / 100 for x in range(5, 300)]:
    for barras in [*BARRAS.values(), [200] * 4]:
        y = ayuda(["StrongArms"], "Wea_Shotgun", 1.3, queda, barras); k = y["patada"]
        assert 1 - .25 * barras[0] / 100 - 1e-9 <= k <= 1 and queda * k >= min(queda, .4) - 1e-9, (queda, k)
assert ayuda(list(DA), "Wea_Shotgun", 1.3, 1, BARRAS["Apagado"]) == dict.fromkeys(CINCO, 1)
# Con todo el cromo y las barras al máximo todavía hay patada, calor y vuelta, y moverse nunca resta
for t in [*PARTE, "Wea_Shotgun"]:
    y = ayuda(list(DA), t, 1.3, 1, [200] * 4); assert y["patada"] >= .5 and y["trepa"] >= .8 and y["vuelta"] >= .8 and y["mueve"] == 0, (t, y)
    if t in ("Wea_Handgun", "Wea_SubmachineGun"): assert y["patada"] > .65, (t, y)

random.seed(4); clases = modelo.tabla(); filas = []
tipo = lambda n: armas.campo(n, r'itemType = "ItemType\.(\w+)"')
med = lambda v: sum(math.hypot(*p) for p in v) / len(v)
TODO = ["StrongArms", "TitaniumInfusedBones", "BionicJoints"]
for n in rec:
    if not re.fullmatch(r"Preset_\w+_Default|Preset_Base_Slaughtomatic|Preset_Silverhand_3516", n) or tipo(n) not in clases or "RocketLauncher" in n: continue
    fila = modelo.armas()[armas.sonido(n)]; c = clases[tipo(n)].con(fila); ci, semi = armas.ciclo(armas.valores(n), n, False); l = modelo.lento(ci, semi)
    y = ayuda(TODO, tipo(n), fila[1]); tres = y["patada"], y["trepa"], y["vuelta"]
    def tiros(cromo):
        random.seed(4); r = [modelo.mod(c, fila[0], ci, False, 12, lento=l, cromo=cromo)[0] for _ in range(120)]
        return med([p[0] for p in r]), med([p[-1] for p in r])
    sin, con = tiros((1, 1, 1)), tiros(tres)
    assert con[0] < sin[0] and con[1] < sin[1] and con[0] > .7 * sin[0], (n, sin, con)
    filas.append((c.nombre, re.sub("^Preset_(Base_)?|_Default$|_3516$", "", n).replace("Tech_Sniper_Rifle", "Rasetsu"), 1 - y["patada"], *sin, *con))
assert len(filas) == 52, len(filas)
de = {f[1]: round(f[2] * 100) for f in filas}
assert (de["Kappa"], de["Unity"], de["Copperhead"], de["Burya"], de["Carnage"]) == (7, 12, 19, 20, 25), de   # lo acordado
print("Brazos de gorila, patada que quitan según el preset:")
for p, b in BARRAS.items(): print(f"  {p:8}", "  ".join(f"{n} {1 - ayuda(['StrongArms'], t, c, 1, b)['patada']:4.0%}" for n, t, c in (("Unity", "Wea_Handgun", 1.2), ("Copperhead", "Wea_Rifle", 1), ("Carnage", "Wea_Shotgun", 1.3))), f"  Lynx corriendo +{30 * ayuda(['CatPaws'], '', 1, 1, b)['mueve']:.0f}%")
print("Desde la cadera, con gorila, titanio y articulaciones\nclase              arma              brazos | 1a bala sin  con | en ráfaga sin  con")
for t, n, k, a, b, x, z in sorted(filas, key=lambda f: (f[0], f[2])): print(f"{t:18} {n:17} -{k:4.0%} | {a:10.2f} {x:5.2f} | {b:12.2f} {z:5.2f}")
print(len(filas), "armas;", sum(cuantas.values()), "piezas del juego reconocidas:", cuantas)
