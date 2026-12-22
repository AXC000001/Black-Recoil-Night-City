<div align="center">

<img src="publicar/portada.png" alt="Black Recoil - Night City" width="100%">

# Black Recoil – Night City

### IT KICKS. IT COMES BACK.<br>LIKE YOU TO YOUR EX.

A recoil overhaul for **Cyberpunk 2077**: every shot kicks around your point of aim, then your sights come home.

</div>

```text
> KIROSHI OPTICS ......... ONLINE
> SMARTLINK .............. NOT FOUND
> RECOIL.SYS ............. OVERWRITTEN
> GOOD LUCK, CHOOM_
```

<div align="center">

[![Nexus Mods](https://img.shields.io/badge/Download-Nexus%20Mods-ff9f1c?style=for-the-badge&labelColor=0b0c12)](https://www.nexusmods.com/cyberpunk2077/mods/41929)
[![Releases](https://img.shields.io/badge/Download-GitHub%20Releases-fcee0a?style=for-the-badge&labelColor=0b0c12)](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest)
[![License](https://img.shields.io/badge/License-GPL--3.0-00e5ff?style=for-the-badge&labelColor=0b0c12)](LICENSE)
![Game](https://img.shields.io/badge/Game-2.51-ff2d46?style=for-the-badge&labelColor=0b0c12)

**ROOKIE MERC &nbsp;//&nbsp; EDGERUNNER &nbsp;//&nbsp; VETERAN MERC &nbsp;//&nbsp; YOUR BUILD**

[The gig](#feel) · [Presets](#presets) · [Install](#install) · [Compatibility](#compat) · [Source](#build) · [Español](#español)

</div>

---

<a id="feel"></a>

## ▌ 01 // THE GIG

In Night City every iron has a temper. Now you can feel it.

No endless climb, no pattern to memorize. Every shot kicks your view in **one of eight directions around the point you are aiming at**, and then your sights come home. The first rounds are yours. Keep the trigger down and the weapon heats up: every kick hits harder than the last, until you ease off.

> *You will not know which way it goes. You will know it comes back.*

## ▌ 02 // WHAT'S UNDER THE CHROME

| | |
|---|---|
| **HEAT** | Short bursts stay tight, full auto opens up. Let go and it cools down. |
| **HIP OR SIGHTS** | From the hip it grows faster and wider. Spray in an alley, aim across the street. |
| **EVERY IRON IS DIFFERENT** | Pistols, revolvers, SMGs, rifles, LMGs, precision rifles, snipers and shotguns have their own values, scaled from each weapon's original recoil. |
| **STANCE** | 20% less kick while crouching, up to 30% more on the move. |
| **YOUR V COUNTS** | Recoil perks, attachments and stamina still matter. You choose how much fatigue hurts. |

**And what your Kiroshis see:**

| | |
|---|---|
| **STRAIGHT BULLETS** (optional) | Rounds go exactly where your sights point. Only the kick throws them off. Shotguns keep their spread and smart weapons keep the way they fire. |
| **CAMERA PUNCH** | A sharp tilt and FOV push with every shot. Slow shotguns hit like a closing door. Each has its own slider and goes down to 0. |
| **LIVE CROSSHAIR** | It opens with the kick. |

<a id="presets"></a>

## ▌ 03 // WHO'S PULLING THE TRIGGER?

| Preset | First shot | After eight, aiming / hip |
|---|:---:|:---:|
| **ROOKIE MERC** (brutal)<br>*First day in Night City. Watch your aim and every shot.* | ~1.3° | ~2.2° / 4.1° |
| **EDGERUNNER** (default)<br>*Watch out for the enemy, not your weapon.* | ~0.9° | ~1.3° / 2.3° |
| **VETERAN MERC** (smooth)<br>*Let them watch out for you and your weapon.* | ~0.7° | ~0.8° / 1.2° |
| **YOUR BUILD**<br>*Your way, your chrome.* | yours | yours |

<sub>Ajax, standing still and rested, from simulation.</sub>

Every preset has **six sliders**: strength, growth, fatigue, burst drift, tilt and push. Tune any of them in the menu, wreck it, and restore it with one switch.

<a id="install"></a>

## ▌ 04 // INSTALL THE CHROME

**Required:** [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511), [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) and [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885) (with its own requirements).<br>
**Optional:** [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) shows the menu in Spanish if your game is in Spanish (without it, the menu is in English). [Mod Configuration Menu](https://www.nexusmods.com/cyberpunk2077/mods/31640) also shows these settings.

1. Download the mod from [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41929) or [Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest). **One file**, both languages.
2. Install it with your mod manager, or drop the `r6` folder into the game folder.
3. Open the settings, pick who's pulling the trigger and go make some noise.

**Uninstall:** remove it in your mod manager, or delete `r6/scripts/BlackRecoilNC`. No ripperdoc needed.

<a id="compat"></a>

## ▌ 05 // COMPATIBILITY SCAN

| Status | |
|:---:|---|
| `[ OK ]` | Game version **2.51** |
| `[ OK ]` | [Shift (Dynamic First Person Camera)](https://www.nexusmods.com/cyberpunk2077/mods/22340) |
| `[ OK ]` | [Reflex Engine](https://www.nexusmods.com/cyberpunk2077/mods/31017) |
| `[ ?? ]` | Controller and smart weapons: not tested yet. Tell me how it goes. |
| `[ !! ]` | Other mods that change recoil or spread may add up with this one. |

**Not touched:** enemies, melee, heavy machine guns, grenade launchers and vehicle weapons.

<a id="build"></a>

## ▌ 06 // JACK INTO THE SOURCE

The code and its comments are in Spanish. The mod only wraps game methods and never replaces them.

| Folder | What it holds |
|---|---|
| `prototipo/r6/scripts/BlackRecoilNC` | The mod (redscript) |
| `prototipo/bin/.../BlackRecoilNC` | Dev panel for Cyber Engine Tweaks: measures every shot. **Not in the downloads** |
| `pruebas` | Simulations and checks that run outside the game |
| `herramientas` | Packaging, log analysis and the cover image |

Build the zip into `publicar/dist` (Python 3, no dependencies). It removes the dev panel and checks that every menu text has its Spanish translation:

```powershell
python herramientas/publicar.py 0.1.1
```

To run the dev version, copy `prototipo/r6` and `prototipo/bin` into the game folder and turn on **Pruebas → Modo dev** in the settings.

Two checks need a path: `armas.py` reads the REDmod tweaks (`CP2077` = game folder) and `correr.py` needs a LuaJIT (`GMOD_BIN` = a folder with Garry's Mod's 64-bit `lua_shared.dll`). `portada.py` needs Pillow.

## ▌ 07 // SHOUT OUTS

- **CD PROJEKT RED**, for Night City.
- The authors of **redscript**, **RED4ext** and **Mod Settings**.
- [RoN Black Recoil](https://github.com/AXC000001/RoN-Black-Recoil), the Ready or Not mod where this recoil was born.

## ▌ 08 // NO CORPO STRINGS ATTACHED

Free and open source under [GPL-3.0](LICENSE). Read it, change it, share it, and keep it free. Arasaka hates this one.

<sub>Cyberpunk 2077 and its assets belong to CD PROJEKT RED. This is an unofficial fan mod and no game files are included.</sub>

---

<a id="español"></a>

## ▌ ESPAÑOL

### PATEA Y REGRESA.<br>COMO TÚ CON TU EX.

### ▌ LA CHAMBA

En Night City cada fierro tiene su carácter. Ahora lo puedes sentir.

Nada de una mira que sube sin parar ni de patrones que memorizar. Cada disparo patea la vista hacia **una de ocho direcciones alrededor de donde apuntas**, y luego la mira regresa a casa. Las primeras balas son tuyas. Si dejas el dedo puesto, el arma se calienta y cada golpe pega más fuerte que el anterior, hasta que aflojas.

> *No sabrás para dónde se va. Sabrás que regresa.*

### ▌ BAJO EL CROMO

| | |
|---|---|
| **CALOR** | Las ráfagas cortas van juntas; en automático se abre. Suelta el gatillo y se enfría. |
| **CADERA O MIRA** | Desde la cadera crece más rápido y más ancho. Rocía en el callejón, apunta para cruzar la calle. |
| **CADA FIERRO ES DISTINTO** | Pistolas, revólveres, subfusiles, fusiles, ametralladoras ligeras, fusiles de precisión, francotiradores y escopetas tienen sus propios valores, a partir del recoil original de cada arma. |
| **POSTURA** | 20% menos patada agachado, hasta 30% más en movimiento. |
| **TU V CUENTA** | Los perks de recoil, los accesorios y la stamina siguen contando. Tú decides cuánto pesa el cansancio. |

**Y lo que ven tus Kiroshis:**

| | |
|---|---|
| **BALAS RECTAS** (opcional) | La bala sale justo a donde apunta la mira. Solo el culatazo la desvía. Las escopetas conservan su abanico y las armas inteligentes su forma de disparar. |
| **GOLPE DE CÁMARA** | La vista se ladea y el FOV empuja con cada disparo. Las escopetas lentas pegan como portazo. Cada efecto tiene su barra y baja hasta 0. |
| **RETÍCULA VIVA** | Se abre con cada culatazo. |

### ▌ ¿QUIÉN JALA EL GATILLO?

| Preset | Primer tiro | Tras ocho, mira / cadera |
|---|:---:|:---:|
| **MERC NOVATO** (brutal)<br>*Primer día en Night City. Cuida tu puntería y cada disparo.* | ~1.3° | ~2.2° / 4.1° |
| **EDGERUNNER** (de fábrica)<br>*Cuídate más del enemigo que de tu arma.* | ~0.9° | ~1.3° / 2.3° |
| **MERC VETERANO** (suave)<br>*Que se cuiden de ti y de tu arma.* | ~0.7° | ~0.8° / 1.2° |
| **TU BUILD** (100% tuyo)<br>*A tu modo, tu cromo.* | tuyo | tuyo |

<sub>Ajax, quieto y descansado, calculado en simulación.</sub>

Cada preset tiene **seis barras**: fuerza, crecimiento, cansancio, desvío en ráfaga, ladeo y empuje. Muévelas en el menú, descompónlas y restáuralas con un solo botón.

### ▌ INSTALA EL CROMO

**Necesario:**
- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)
- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)
- [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885), con lo que pida su propia página

**Opcional:**
- [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780): pone el menú en español si tu juego está en español. Sin él, sale en inglés
- [Mod Configuration Menu](https://www.nexusmods.com/cyberpunk2077/mods/31640): también muestra estos ajustes

1. Baja el mod de [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41929) o de [Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest). Es **un solo archivo** con los dos idiomas.
2. Instálalo con tu gestor de mods, o copia la carpeta **r6** en la carpeta del juego.
3. Abre los ajustes, elige quién jala el gatillo y sal a hacer ruido.

**Desinstalar:** quítalo en tu gestor de mods, o borra `r6/scripts/BlackRecoilNC`. No hace falta un ripperdoc.

### ▌ ESCANEO DE COMPATIBILIDAD

| Estado | |
|:---:|---|
| `[ OK ]` | Versión **2.51** del juego |
| `[ OK ]` | [Shift (Dynamic First Person Camera)](https://www.nexusmods.com/cyberpunk2077/mods/22340) |
| `[ OK ]` | [Reflex Engine](https://www.nexusmods.com/cyberpunk2077/mods/31017) |
| `[ ?? ]` | Control y armas inteligentes: sin probar todavía. Cuéntame cómo te va. |
| `[ !! ]` | Otros mods que cambien el recoil o la dispersión pueden sumarse a este. |

**No toca:** enemigos, cuerpo a cuerpo, ametralladoras pesadas, lanzagranadas y armas de vehículos.

### ▌ SIN CADENAS CORPO

Libre y de código abierto con licencia [GPL-3.0](LICENSE). Léelo, cámbialo, compártelo y mantenlo libre. Arasaka lo odia.

<div align="center">

`> CONNECTION CLOSED. SEE YOU IN THE AFTERLIFE_`

</div>
