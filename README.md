<div align="center">

<img src="publicar/portada.png" alt="Black Recoil - Night City" width="100%">

# Black Recoil – Night City

### It kicks. It comes back. Like you to your ex.

A recoil overhaul for **Cyberpunk 2077**: every shot kicks around your point of aim, then your sights come home.

[![Releases](https://img.shields.io/badge/Download-GitHub%20Releases-fcee0a?style=for-the-badge&labelColor=0b0c12)](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest)
[![License](https://img.shields.io/badge/License-GPL--3.0-00e5ff?style=for-the-badge&labelColor=0b0c12)](LICENSE)
![Game](https://img.shields.io/badge/Game-2.51-ff2d46?style=for-the-badge&labelColor=0b0c12)

**ROOKIE MERC &nbsp;·&nbsp; EDGERUNNER &nbsp;·&nbsp; VETERAN MERC &nbsp;·&nbsp; YOUR BUILD**

[How it feels](#feel) · [Presets](#presets) · [Install](#install) · [Compatibility](#compat) · [Build](#build) · [Español](#español)

</div>

---

<a id="feel"></a>

## ▌ How it feels

No endless climb. Each shot kicks your view in one of eight directions **around where you are aiming**, and the sights come back. The first shots are easy to control. Hold the trigger and the weapon heats up: every kick gets bigger until you ease off.

| | Effect |
|---|---|
| **Sustained fire** | Short bursts stay tight, full auto opens up. Pausing cools the weapon down. |
| **Aiming vs hip** | From the hip it grows faster and wider. |
| **Weapon type** | Pistols, revolvers, SMGs, rifles, LMGs, precision rifles, snipers and shotguns each have their own values, scaled from the weapon's original recoil. |
| **Stance** | 20% less while crouching, up to 30% more on the move. |
| **Your V** | Recoil perks, attachments and stamina still count. You choose how much fatigue hurts. |
| **Straight bullets** (optional) | Shots go exactly where your sights point, and only the kick throws them off. Shotguns keep their spread and smart weapons keep the way they fire. |
| **Camera punch** | A short tilt and FOV push with every shot. Both can be set to 0. |
| **Live crosshair** | It opens with the kick. |

<a id="presets"></a>

## ▌ Presets

| Preset | First shot | After eight, aiming / hip |
|---|:---:|:---:|
| **ROOKIE MERC** (brutal)<br>*First day in Night City. Watch your aim and every shot.* | ~1.3° | ~2.2° / 4.1° |
| **EDGERUNNER** (default)<br>*Watch out for the enemy, not your weapon.* | ~0.9° | ~1.3° / 2.3° |
| **VETERAN MERC** (smooth)<br>*Let them watch out for you and your weapon.* | ~0.7° | ~0.8° / 1.2° |
| **YOUR BUILD**<br>*Your way, your chrome.* | yours | yours |

<sub>Ajax, standing still and rested, from simulation.</sub>

Every preset has six sliders (strength, growth, fatigue, burst drift, tilt and push). Edit any of them and restore it whenever you want.

<a id="install"></a>

## ▌ Installation

**Required:** [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511), [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) and [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885) (with its own requirements).<br>
**Optional:** [Mod Configuration Menu](https://www.nexusmods.com/cyberpunk2077/mods/31640), which also shows these settings.

1. Download **one** zip from [Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest), English or Spanish. Only the menu language changes.
2. Install it with your mod manager, or copy the `r6` folder into the game folder.

To uninstall, delete `r6/scripts/BlackRecoilNC`.

<a id="compat"></a>

## ▌ Compatibility

- Made and tested on game version **2.51**.
- Tested together with [Shift](https://www.nexusmods.com/cyberpunk2077/mods/22340) and [Reflex Engine](https://www.nexusmods.com/cyberpunk2077/mods/31017).
- Other mods that change weapon recoil or spread may add up with this one.
- Not touched: enemies, melee, heavy machine guns, grenade launchers and vehicle weapons.
- Not tested yet: controller and smart weapons.

<a id="build"></a>

## ▌ For modders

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

## ▌ Shout outs

- **CD PROJEKT RED**, for Night City.
- The authors of **redscript**, **RED4ext** and **Mod Settings**.
- [RoN Black Recoil](https://github.com/AXC000001/RoN-Black-Recoil), the Ready or Not mod where this recoil was born.

## ▌ License

Free and open source under [GPL-3.0](LICENSE). Cyberpunk 2077 and its assets belong to CD PROJEKT RED. This is an unofficial fan mod and no game files are included.

---

<a id="español"></a>

<details>
<summary><h2>▌ Español (clic para abrir)</h2></summary>

### Patea y regresa. Como tú con tu ex.

Cada bala patea hacia una de ocho direcciones **alrededor de donde apuntas** y la mira regresa. Las primeras balas se controlan fácil; si sostienes el gatillo, el arma se calienta y cada golpe crece. Cuentan el tipo de arma, la postura, los perks, los accesorios y la stamina.

- **MERC NOVATO** (brutal): *Primer día en Night City. Cuida tu puntería y cada disparo.*
- **EDGERUNNER** (de fábrica): *Cuídate más del enemigo que de tu arma.*
- **MERC VETERANO** (suave): *Que se cuiden de ti y de tu arma.*
- **TU BUILD**: *A tu modo, tu cromo.*

Cada preset tiene seis barras que puedes editar y restaurar.

**Instalación:** necesitas [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511), [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) y [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885) (con lo que pida). Baja **un solo** zip de [Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest), el de tu idioma, e instálalo con tu gestor de mods o copia la carpeta `r6` en la del juego. Para desinstalar, borra `r6/scripts/BlackRecoilNC`.

**Compatibilidad:** probado en la versión 2.51 junto con Shift y Reflex Engine. Faltan por probar el control y las armas inteligentes.

**Licencia:** libre y de código abierto, [GPL-3.0](LICENSE).

</details>
