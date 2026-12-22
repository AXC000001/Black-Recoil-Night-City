"""Arma los paquetes para publicar, sin panel dev: uno en inglés y otro en español.
Uso: python herramientas/publicar.py [version]. Salen en publicar/dist. Falla si queda un texto sin traducir."""
import glob, io, os, re, shutil, sys, zipfile
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERSION = sys.argv[1] if len(sys.argv) > 1 else "0.1.0"
EN = {
 "Preset": "Preset", "Edgerunner": "Edgerunner", "Edgerunner (normal)": "Edgerunner (normal)",
 "Merc Novato (brutal)": "Rookie Merc (brutal)", "Merc Veterano (suave)": "Veteran Merc (smooth)", "Tu build": "Your Build",
 "Ajustes: Edgerunner": "Settings: Edgerunner", "Ajustes: Merc Novato": "Settings: Rookie Merc",
 "Ajustes: Merc Veterano": "Settings: Veteran Merc", "Ajustes: Tu build": "Settings: Your Build",
 "Merc Novato": "Rookie Merc", "Merc Veterano": "Veteran Merc",
 "General (con cualquier preset)": "General (any preset)",
 "¿Quién jala el gatillo?": "Who's pulling the trigger?", "Restaurar este preset": "Restore this preset",
 "Balas rectas": "Straight bullets", "La postura cuenta": "Stance matters", "Apertura de la retícula (%)": "Crosshair bloom (%)",
 "Fuerza del culatazo (%)": "Kick strength (%)", "Cuánto crece al sostener (%)": "Growth on sustained fire (%)",
 "Efecto del cansancio (%)": "Fatigue effect (%)", "Desvío en ráfaga (%)": "Burst drift (%)",
 "Ladeo por disparo (grados)": "Tilt per shot (degrees)", "Empuje por disparo (% del FOV)": "Push per shot (% of FOV)",
 "MERC NOVATO: primer día en Night City. Cuida tu puntería y cada disparo. EDGERUNNER: cuídate más del enemigo que de tu arma. MERC VETERANO: que se cuiden de ti y de tu arma. TU BUILD: a tu modo, tu cromo. Al aplicar, abajo salen las barras del que elegiste.":
 "ROOKIE MERC: First day in Night City. Watch your aim and every shot. EDGERUNNER: Watch out for the enemy, not your weapon. VETERAN MERC: Let them watch out for you and your weapon. YOUR BUILD: Your way, your chrome. After you apply, the sliders of your choice show up below.",
 "Ponlo en Sí y aplica: las barras del preset elegido regresan a sus valores de fábrica. Los demás presets no se tocan. Al volver al juego se apaga solo.":
 "Turn it on and apply: the chosen preset's sliders go back to their defaults. The other presets are left alone. It turns itself off once you are back in the game.",
 "La bala sale justo a donde apunta la mira. Solo el culatazo la desvía. Las escopetas conservan su abanico y las inteligentes su forma de disparar.":
 "Bullets go exactly where your sights point. Only the kick throws them off. Shotguns keep their spread and smart weapons keep the way they fire.",
 "Agachado el arma patea menos; en movimiento, más.": "Your weapon kicks less while crouching and more on the move.",
 "Cuánto se abre la retícula con cada culatazo. Solo es visual y solo con balas rectas. 0 la deja quieta.":
 "How far the crosshair opens with each kick. Visual only, and only with straight bullets. 0 keeps it still.",
 "Potencia de cada golpe.": "Power of each kick.",
 "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual.": "How much the kick heats up in long bursts. 0: every shot kicks the same.",
 "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas.":
 "How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed.",
 "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas.":
 "How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together.",
 "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga.":
 "How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off.",
 "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga.":
 "Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off.",
}
def traducir(t):
    m = re.fullmatch(r"(.*?) De fábrica: ([\d.]+?)\.", t)
    return f"{EN[m[1]]} Default: {m[2]}." if m else EN[t]
MENU = re.compile(r'("ModSettings\.(?:category|displayName|description|displayValues\.\w+)", ")([^"]*)(")')
usados = set()
def ingles(s):
    s = MENU.sub(lambda m: (usados.add(m[2]), m[1] + traducir(m[2]) + m[3])[1], s)
    s = re.sub(r'(n")(Ajustes: [^"]*|Preset)(")', lambda m: m[1] + EN[m[2]] + m[3], s)
    return re.sub(r'(this\.Pon\(")([^"]*)(")', lambda m: m[1] + EN[m[2]] + m[3], s)
def sin_dev(s):
    # La casilla Modo dev y los dos métodos que solo usa el panel
    s = re.sub(r"\n  // Solo en la versión de pruebas[^\n]*\n(?:  @[^\n]*\n)+  public let modoDev[^\n]*\n", "", s)
    return re.sub(r"  // Modo dev: [^\n]*\n  public func Probar\w+\(.*?\n  \}\n\n", "", s, flags=re.S)
dist = os.path.join(RAIZ, "publicar", "dist"); os.makedirs(dist, exist_ok=True)
for idioma, nombre in (("en", "English"), ("es", "Espanol")):
    sale = os.path.join(dist, idioma, "r6", "scripts", "BlackRecoilNC")
    shutil.rmtree(os.path.join(dist, idioma), ignore_errors=True); os.makedirs(sale)
    for f in sorted(glob.glob(os.path.join(RAIZ, "prototipo", "r6", "scripts", "BlackRecoilNC", "*.reds"))):
        s = sin_dev(io.open(f, encoding="utf-8").read())
        if idioma == "en": s = ingles(s)
        assert not re.search("Probar|modoDev|Modo dev\"", s), f
        io.open(os.path.join(sale, os.path.basename(f)), "w", encoding="utf-8", newline="\n").write(s)
    shutil.copy(os.path.join(RAIZ, "LICENSE"), os.path.join(sale, "LICENSE.txt"))
    z = os.path.join(dist, f"Black-Recoil-Night-City-{VERSION}-{nombre}.zip")
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as p:
        for f in sorted(os.listdir(sale)): p.write(os.path.join(sale, f), "r6/scripts/BlackRecoilNC/" + f)
    print(os.path.basename(z), len(os.listdir(sale)), "archivos,", os.path.getsize(z), "bytes")
print(len(usados), "textos traducidos")
