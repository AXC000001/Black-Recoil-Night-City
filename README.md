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
**Optional:** [Mod Configuration Menu](https://www.nexusmods.com/cyberpunk2077/mods/31640), which also shows these settings.

1. Download **one** zip from [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41929) or [Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest), English or Spanish. Only the menu language changes.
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

Build both zips into `publicar/dist` (Python 3, no dependencies). It removes the dev panel and translates the menu:

```powershell
python herramientas/publicar.py 0.1.0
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

<details>
<summary><h2>▌ Español (clic para abrir)</h2></summary>

### Patea y regresa. Como tú con tu ex.

En Night City cada fierro tiene su carácter. Cada bala patea hacia **una de ocho direcciones alrededor de donde apuntas** y la mira regresa a casa. Las primeras balas son tuyas; si dejas el dedo puesto, el arma se calienta y cada golpe pega más fuerte que el anterior. Cuentan el tipo de arma, la postura, los perks, los accesorios y la stamina.

- **MERC NOVATO** (brutal): *Primer día en Night City. Cuida tu puntería y cada disparo.*
- **EDGERUNNER** (de fábrica): *Cuídate más del enemigo que de tu arma.*
- **MERC VETERANO** (suave): *Que se cuiden de ti y de tu arma.*
- **TU BUILD**: *A tu modo, tu cromo.*

Cada preset tiene seis barras que puedes editar y restaurar.

**Instalación:** necesitas [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511), [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) y [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885) (con lo que pida). Baja **un solo** zip de [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41929) o de [Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest), el de tu idioma, e instálalo con tu gestor de mods o copia la carpeta `r6` en la del juego. Para desinstalar, borra `r6/scripts/BlackRecoilNC`.

**Compatibilidad:** probado en la versión 2.51 junto con Shift y Reflex Engine. Faltan por probar el control y las armas inteligentes.

**Licencia:** libre y de código abierto, [GPL-3.0](LICENSE).

</details>

<div align="center">

`> CONNECTION CLOSED. SEE YOU IN THE AFTERLIFE_`

</div>
