<div align="center">

<img src="publicar/portada.png" alt="Black Recoil - Night City" width="100%">

# Black Recoil – Night City

**A recoil overhaul for Cyberpunk 2077.**<br>
Each shot kicks in a random direction around your point of aim, and then your sights return.

[![Nexus Mods](https://img.shields.io/badge/Download-Nexus%20Mods-fcee0a?style=flat-square&labelColor=14171f)](https://www.nexusmods.com/cyberpunk2077/mods/41929)
[![GitHub Releases](https://img.shields.io/badge/Download-GitHub-fcee0a?style=flat-square&labelColor=14171f)](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest)
![Game version](https://img.shields.io/badge/Game-2.51-8a929c?style=flat-square&labelColor=14171f)
[![License](https://img.shields.io/badge/License-GPL--3.0-8a929c?style=flat-square&labelColor=14171f)](LICENSE)

[Features](#features) · [Presets](#presets) · [Installation](#installation) · [Compatibility](#compatibility) · [Development](#development) · **[Español](#español)**

</div>

## How it works

<img src="publicar/como-funciona-en.png" alt="1. Each shot moves the view in one of eight random directions. 2. The sights go back toward the point of aim. 3. Kicks grow while you keep firing and settle when you stop." width="100%">

There is no constant climb to fight and no pattern to memorize. Short bursts stay controlled, and long bursts open up. The mod only changes how your own weapons behave. Enemies shoot as they always did.

## Features

| | |
|---|---|
| **Every gun is different** | Each weapon type has its own curve, and more than 50 guns have their own calibre and handling on top of it. Slow, heavy guns hit hard with every shot. Automatics start gently and open up as you hold the trigger. |
| **Aiming matters** | Recoil grows more when you fire from the hip than when you aim. |
| **Stance matters** | 20% less kick while crouching and up to 30% more while moving. |
| **Your character still counts** | Recoil perks, attachments and stamina still count. You choose how much fatigue matters. |
| **Straight bullets** | Bullets go exactly where your sights point, so only the kick moves your shots. Shotguns and smart weapons keep their original spread. Optional. |
| **Camera effects** | A short tilt and zoom with each shot. You can adjust either one or turn it off. |
| **Reactive crosshair** | The crosshair opens with each kick. You can adjust it or keep it still. |

## Optional: Chrome

A separate download that lets V's cyberware help with the recoil. It needs the main mod, version 0.2.0 or newer, and adds its own section to the same settings page.

<img src="publicar/cromo-en.png" alt="Chrome add-on, Hard preset. 1. Arms: each shot kicks less, 25% with Gorilla Arms. 2. Bones: long bursts spread 10% less. 3. Joints: the sights return 10% sooner. 4. Legs: moving adds 10% kick instead of 30% with Lynx Paws." width="100%">

| Cyberware | What it does |
|---|---|
| **Gorilla Arms** | Up to 25% less kick |
| **Mantis Blades, Projectile Launch System** | Up to 15% less kick |
| **Monowire** | Up to 10% less kick |
| **Titanium Bones** | Long bursts spread up to 10% less |
| **Bionic Joints** | Your sights return 10% sooner |
| **Leg cyberware** | Moving adds 10% to 20% kick instead of 30%. Lynx Paws help the most. |

Heavy weapons get the full help from arms and bones, and light ones get less, so small guns still kick. If a netrunner shuts down your cyberware, the help stops until it comes back.

Five settings: **Off**, **Soft** (half the help), **Hard** (the values above), **Full Metal** (one and a half times) and **Your Chrome**. Every preset has its own sliders for arms, bones, joints and legs, and you can restore them.

## Presets

Choose one in the settings menu. You can change it at any time.

| Preset | Recoil | First shot | Eighth shot, aiming | Eighth shot, hip |
|---|---|:---:|:---:|:---:|
| **Veteran Merc** | Smooth | 0.2° | 0.3° | 0.9° |
| **Edgerunner** | Default | 0.3° | 0.6° | 1.9° |
| **Rookie Merc** | Brutal | 0.4° | 0.9° | 3.3° |
| **Your Build** | Your own settings | – | – | – |
| **Off** | The game's original recoil | – | – | – |

<sub>Average distance from the point of aim. Simulated values for the Ajax rifle, standing still and rested.</sub>

Every preset except Off has six sliders: kick strength, kick growth in bursts, fatigue effect, burst drift, camera tilt and camera punch. You can edit any preset and restore its original values from the same menu. The menu shows the sliders of the preset in use: apply to switch.

## Installation

**Required**

- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)
- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)
- [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885) and the requirements listed on its page

**Optional**

- [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) shows the menu in Spanish when the game is in Spanish. Without it, the menu is in English.
- [Mod Configuration Menu](https://www.nexusmods.com/cyberpunk2077/mods/31640) also shows these settings.

**Steps**

1. Download the mod from [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41929) or [GitHub Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest). Every file includes both languages.
2. Install it with your mod manager, or copy the `r6` folder into the game folder.
3. If you want the Chrome add-on, install it the same way. Keep the main mod installed.
4. Open the mod settings in the game and choose a preset.

**To uninstall,** remove it with your mod manager, or delete the `r6/scripts/BlackRecoilNC` folder and, if you have the add-on, `r6/scripts/BlackRecoilNC_Cromo`.

## Compatibility

| | |
|---|---|
| **Game version** | 2.51 |
| **Tested together with** | [Shift (Dynamic First Person Camera)](https://www.nexusmods.com/cyberpunk2077/mods/22340) and [Reflex Engine](https://www.nexusmods.com/cyberpunk2077/mods/31017) |
| **Not tested yet** | Controllers, most smart weapons, and the add-on while playing as Johnny. Reports are welcome. |
| **Possible conflicts** | Other mods that change recoil or bullet spread. Their effects may add up. |
| **Not changed** | Enemies, melee weapons, heavy machine guns, grenade launchers and vehicle weapons |

## Development

<details>
<summary>Project structure, building and testing</summary>

<br>

The code and its comments are in Spanish. The mod wraps game methods and never replaces them.

| Folder | Contents |
|---|---|
| `prototipo/r6/scripts/BlackRecoilNC` | The mod (redscript). The header of `ajustes.reds` lists what each file does. |
| `cromo/r6/scripts/BlackRecoilNC_Cromo` | Optional add-on: V's cyberware helps with the kick. Needs the mod. The header of `cromo.reds` explains how the two connect. |
| `prototipo/bin/.../BlackRecoilNC` | Development panel for Cyber Engine Tweaks that measures every shot. Not included in the downloads. |
| `pruebas` | Simulations and checks that run outside the game |
| `herramientas` | Packaging, compiling, log analysis and images |

To build both packages into `publicar/dist` (Python 3, no dependencies):

```powershell
python herramientas/publicar.py 0.2.0
```

This removes the development code and checks that every menu text has a Spanish translation.

To run the development version, copy `prototipo/r6`, `prototipo/bin` and, for the add-on, `cromo/r6` into the game folder and turn on **Pruebas → Modo dev** in the settings.

Some scripts need extra setup:

- `pruebas/armas.py` and `pruebas/cromo.py` read the REDmod tweaks. Set `CP2077` to the game folder.
- `pruebas/correr.py` needs LuaJIT. Set `LUAJIT` to a 64-bit DLL, such as `lua51.dll` from OBS Studio.
- `herramientas/compilar.sh` compiles every way of installing the two mods without opening the game. Its header lists the variables it needs.
- `herramientas/portada.py` and `herramientas/figuras.py` need Pillow.

</details>

## Credits and license

Thanks to CD PROJEKT RED and to the authors of redscript, RED4ext and Mod Settings. This mod is based on [RoN Black Recoil](https://github.com/AXC000001/RoN-Black-Recoil), made for Ready or Not.

Free and open source under the [GPL-3.0](LICENSE) license.

<sub>Unofficial fan mod. Cyberpunk 2077 and its assets belong to CD PROJEKT RED. No game files are included.</sub>

---

<div align="center">

# Español

**Un cambio completo al retroceso de Cyberpunk 2077.**<br>
Cada disparo patea en una dirección al azar alrededor de donde apuntas, y luego la mira regresa.

</div>

## Cómo funciona

<img src="publicar/como-funciona-es.png" alt="1. Cada disparo mueve la vista en una de ocho direcciones al azar. 2. La mira vuelve hacia el punto al que apuntabas. 3. La patada crece mientras disparas y baja cuando sueltas." width="100%">

La mira no sube sin parar y no hay patrones que memorizar. Las ráfagas cortas se controlan bien y las largas se abren. El mod solo cambia cómo se comportan tus armas. Los enemigos disparan como siempre.

## Características

| | |
|---|---|
| **Cada arma es distinta** | Cada tipo de arma tiene su propia curva y, encima, más de 50 armas tienen su propio calibre y manejo. Las lentas y pesadas pegan fuerte en cada tiro. Las automáticas empiezan suave y se abren mientras sostienes el gatillo. |
| **Importa si apuntas** | El retroceso crece más al disparar desde la cadera que al apuntar. |
| **Importa la postura** | 20% menos patada agachado y hasta 30% más en movimiento. |
| **Tu personaje sigue contando** | Los perks de retroceso, los accesorios y la stamina siguen contando. Tú eliges cuánto pesa el cansancio. |
| **Balas rectas** | Las balas van justo a donde apunta la mira, así que solo la patada mueve tus tiros. Las escopetas y las armas inteligentes conservan su dispersión original. Opcional. |
| **Efectos de cámara** | Una inclinación y un acercamiento breves con cada disparo. Puedes ajustar o apagar cada uno. |
| **Retícula reactiva** | La retícula se abre con cada patada. Puedes ajustarla o dejarla quieta. |

## Opcional: Cromo

Una descarga aparte para que el cromo de V ayude con el retroceso. Necesita el mod principal, versión 0.2.0 o más nueva, y agrega su propia sección a la misma página de ajustes.

<img src="publicar/cromo-es.png" alt="Opcional de cromo, preset Duro. 1. Brazos: cada disparo patea menos, 25% con los brazos de gorila. 2. Huesos: las ráfagas largas se abren 10% menos. 3. Articulaciones: la mira regresa 10% antes. 4. Piernas: moverte suma 10% de patada en vez de 30% con las Lynx Paws." width="100%">

| Cromo | Qué hace |
|---|---|
| **Brazos de gorila** | Hasta 25% menos patada |
| **Mantis y lanzaproyectiles** | Hasta 15% menos patada |
| **Monocable** | Hasta 10% menos patada |
| **Huesos de titanio** | Las ráfagas se abren hasta 10% menos |
| **Articulaciones biónicas** | La mira vuelve 10% antes |
| **Cromo de piernas** | Moverte suma de 10% a 20% de patada en vez de 30%. Las Lynx Paws son las que más ayudan. |

Las armas pesadas reciben toda la ayuda de brazos y huesos, y las ligeras menos, así que las armas chicas siguen pateando. Si un netrunner te apaga el cromo, la ayuda se va hasta que regrese.

Cinco opciones: **Apagado**, **Blando** (la mitad de la ayuda), **Duro** (los valores de arriba), **Metálico** (una vez y media) y **Tu cromo**. Cada preset tiene sus propias barras de brazos, huesos, articulaciones y piernas, y las puedes restaurar.

## Presets

Elige uno en el menú de ajustes. Puedes cambiarlo cuando quieras.

| Preset | Retroceso | Primer disparo | Octavo, apuntando | Octavo, cadera |
|---|---|:---:|:---:|:---:|
| **Merc Veterano** | Suave | 0.2° | 0.3° | 0.9° |
| **Edgerunner** | De fábrica | 0.3° | 0.6° | 1.9° |
| **Merc Novato** | Brutal | 0.4° | 0.9° | 3.3° |
| **Tu build** | Tus propios ajustes | – | – | – |
| **Apagado** | El retroceso original del juego | – | – | – |

<sub>Distancia promedio al punto donde apuntas. Valores simulados con el fusil Ajax, quieto y descansado.</sub>

Cada preset, menos Apagado, tiene seis barras: fuerza, crecimiento en ráfaga, cansancio, desvío en ráfaga, giro y golpe de la cámara. Puedes editar cualquiera y restaurar sus valores originales desde el mismo menú. El menú muestra las barras del preset en uso: aplica para cambiar.

## Instalación

**Necesario**

- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)
- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)
- [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885) y los requisitos que indica su página

**Opcional**

- [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) muestra el menú en español cuando el juego está en español. Sin él, el menú sale en inglés.
- [Mod Configuration Menu](https://www.nexusmods.com/cyberpunk2077/mods/31640) también muestra estos ajustes.

**Pasos**

1. Descarga el mod de [Nexus Mods](https://www.nexusmods.com/cyberpunk2077/mods/41929) o de [GitHub Releases](https://github.com/AXC000001/Black-Recoil-Night-City/releases/latest). Cada archivo incluye los dos idiomas.
2. Instálalo con tu gestor de mods, o copia la carpeta `r6` en la carpeta del juego.
3. Si quieres el opcional de cromo, instálalo igual. Deja instalado también el principal.
4. Abre los ajustes del mod en el juego y elige un preset.

**Para desinstalar,** quítalo con tu gestor de mods, o borra la carpeta `r6/scripts/BlackRecoilNC` y, si tienes el opcional, `r6/scripts/BlackRecoilNC_Cromo`.

## Compatibilidad

| | |
|---|---|
| **Versión del juego** | 2.51 |
| **Probado junto con** | [Shift (Dynamic First Person Camera)](https://www.nexusmods.com/cyberpunk2077/mods/22340) y [Reflex Engine](https://www.nexusmods.com/cyberpunk2077/mods/31017) |
| **Sin probar todavía** | Control, la mayoría de las armas inteligentes y el opcional jugando como Johnny. Se agradecen los reportes. |
| **Posibles conflictos** | Otros mods que cambien el retroceso o la dispersión. Sus efectos pueden sumarse. |
| **No cambia** | Enemigos, cuerpo a cuerpo, ametralladoras pesadas, lanzagranadas y armas de vehículos |

## Créditos y licencia

Gracias a CD PROJEKT RED y a los autores de redscript, RED4ext y Mod Settings. Este mod se basa en [RoN Black Recoil](https://github.com/AXC000001/RoN-Black-Recoil), hecho para Ready or Not.

Libre y de código abierto con licencia [GPL-3.0](LICENSE).

<sub>Mod de fans, no oficial. Cyberpunk 2077 y sus recursos pertenecen a CD PROJEKT RED. No incluye archivos del juego.</sub>
