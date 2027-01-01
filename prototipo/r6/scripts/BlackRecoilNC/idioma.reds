// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - MENÚ: los textos en español. Los textos del menú están en inglés en opciones.reds y aquí
// cada uno sirve de clave para su traducción: sin Codeware, o en otro idioma, se ve el inglés.
module BlackRecoilNC.Idioma

@if(ModuleExists("Codeware.Localization"))
import Codeware.Localization.*

@if(ModuleExists("Codeware.Localization"))
public class Textos extends ModLocalizationProvider {
  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    switch language {
      case n"es-es": return new Espanol();
      case n"es-mx": return new Espanol();
      default: return null;
    };
  }

  public func GetFallback() -> CName {
    return n"";
  }
}

@if(ModuleExists("Codeware.Localization"))
public class Espanol extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    this.Text("Who's pulling the trigger?",
      "¿Quién jala el gatillo?");
    this.Text("ROOKIE MERC: First day in Night City. Watch your aim and every shot. EDGERUNNER: Watch out for the enemy, not your weapon. VETERAN MERC: Let them watch out for you and your weapon. YOUR BUILD: Your way, your chrome. OFF: the game's own recoil, without anything from this mod. Apply to switch: its sliders show up below.",
      "MERC NOVATO: primer día en Night City. Cuida tu puntería y cada disparo. EDGERUNNER: cuídate más del enemigo que de tu arma. MERC VETERANO: que se cuiden de ti y de tu arma. TU BUILD: a tu modo, tu cromo. APAGADO: el retroceso original del juego, sin nada de este mod. Aplica para cambiar: sus barras salen abajo.");
    this.Text("Veteran Merc (smooth)",
      "Merc Veterano (suave)");
    this.Text("Rookie Merc (brutal)",
      "Merc Novato (brutal)");
    this.Text("Your Build",
      "Tu build");
    this.Text("Off (original recoil)",
      "Apagado (retroceso original)");
    this.Text("Restore the preset in use",
      "Restaurar el preset en uso");
    this.Text("Turn it on and apply: its sliders go back to their defaults. The other presets are left alone. It turns itself off when you return to the game.",
      "Ponlo en Sí y aplica: sus barras regresan a los valores de fábrica. Los demás presets no se tocan. Se apaga solo al volver al juego.");
    this.Text("General (any preset)",
      "General (con cualquier preset)");
    this.Text("Straight bullets",
      "Balas rectas");
    this.Text("Bullets go exactly where your sights point. Only the kick throws them off. Shotguns keep their spread and smart weapons keep the way they fire.",
      "La bala sale justo a donde apunta la mira. Solo el culatazo la desvía. Las escopetas conservan su abanico y las inteligentes su forma de disparar.");
    this.Text("Stance matters",
      "La postura cuenta");
    this.Text("Your weapon kicks less while crouching and more on the move.",
      "Agachado el arma patea menos; en movimiento, más.");
    this.Text("Crosshair bloom (%)",
      "Apertura de la retícula (%)");
    this.Text("How far the crosshair opens with each kick. Visual only, and only with straight bullets. 0 keeps it still.",
      "Cuánto se abre la retícula con cada culatazo. Solo es visual y solo con balas rectas. 0 la deja quieta.");
    this.Text("Sliders in use: Your Build",
      "Barras en uso: Tu build");
    this.Text("Kick strength (%)",
      "Fuerza de la patada (%)");
    this.Text("How hard each shot kicks. Higher: harder. Default: 100.",
      "Qué tan fuerte patea cada bala. Más alto: más fuerte. De fábrica: 100.");
    this.Text("Kick growth in bursts (%)",
      "Cuánto crece en ráfaga (%)");
    this.Text("How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 100.",
      "Cuánto crece la patada mientras sostienes el gatillo. Más alto: cuesta más controlarla. 0: todas las balas patean igual. De fábrica: 100.");
    this.Text("Fatigue effect (%)",
      "Efecto del cansancio (%)");
    this.Text("How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 30.",
      "Cuánto empeora la patada cuando V se queda sin stamina. Más alto: peor. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 30.");
    this.Text("Burst drift (%)",
      "Desvío en ráfaga (%)");
    this.Text("How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 50.",
      "Qué tan lejos del blanco sigue la mira cuando sale la siguiente bala. Más alto: la ráfaga se abre más. 0: las balas caen juntas. De fábrica: 50.");
    this.Text("Camera tilt (degrees)",
      "Giro de la cámara (grados)");
    this.Text("How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 3.5.",
      "Cuánto se inclina la vista con cada bala. Solo es visual. 0: apagado. El número es para fusiles; las demás armas, en proporción. De fábrica: 3.5.");
    this.Text("Camera punch (% zoom)",
      "Golpe de la cámara (% de zoom)");
    this.Text("Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 1.7.",
      "Zoom rápido con cada bala. Solo es visual. 0: apagado. El número es para fusiles; las demás armas, en proporción. De fábrica: 1.7.");
    this.Text("Sliders in use: Rookie Merc",
      "Barras en uso: Merc Novato");
    this.Text("How hard each shot kicks. Higher: harder. Default: 140.",
      "Qué tan fuerte patea cada bala. Más alto: más fuerte. De fábrica: 140.");
    this.Text("How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 130.",
      "Cuánto crece la patada mientras sostienes el gatillo. Más alto: cuesta más controlarla. 0: todas las balas patean igual. De fábrica: 130.");
    this.Text("How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 50.",
      "Cuánto empeora la patada cuando V se queda sin stamina. Más alto: peor. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 50.");
    this.Text("How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 70.",
      "Qué tan lejos del blanco sigue la mira cuando sale la siguiente bala. Más alto: la ráfaga se abre más. 0: las balas caen juntas. De fábrica: 70.");
    this.Text("How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 5.",
      "Cuánto se inclina la vista con cada bala. Solo es visual. 0: apagado. El número es para fusiles; las demás armas, en proporción. De fábrica: 5.");
    this.Text("Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 2.5.",
      "Zoom rápido con cada bala. Solo es visual. 0: apagado. El número es para fusiles; las demás armas, en proporción. De fábrica: 2.5.");
    this.Text("Sliders in use: Edgerunner",
      "Barras en uso: Edgerunner");
    this.Text("Sliders in use: Veteran Merc",
      "Barras en uso: Merc Veterano");
    this.Text("How hard each shot kicks. Higher: harder. Default: 75.",
      "Qué tan fuerte patea cada bala. Más alto: más fuerte. De fábrica: 75.");
    this.Text("How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 60.",
      "Cuánto crece la patada mientras sostienes el gatillo. Más alto: cuesta más controlarla. 0: todas las balas patean igual. De fábrica: 60.");
    this.Text("How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 10.",
      "Cuánto empeora la patada cuando V se queda sin stamina. Más alto: peor. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 10.");
    this.Text("How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 30.",
      "Qué tan lejos del blanco sigue la mira cuando sale la siguiente bala. Más alto: la ráfaga se abre más. 0: las balas caen juntas. De fábrica: 30.");
    this.Text("How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 2.5.",
      "Cuánto se inclina la vista con cada bala. Solo es visual. 0: apagado. El número es para fusiles; las demás armas, en proporción. De fábrica: 2.5.");
    this.Text("Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 1.2.",
      "Zoom rápido con cada bala. Solo es visual. 0: apagado. El número es para fusiles; las demás armas, en proporción. De fábrica: 1.2.");
  }
}
