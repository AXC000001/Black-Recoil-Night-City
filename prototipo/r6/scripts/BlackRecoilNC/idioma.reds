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
    this.Text("ROOKIE MERC: First day in Night City. Watch your aim and every shot. EDGERUNNER: Watch out for the enemy, not your weapon. VETERAN MERC: Let them watch out for you and your weapon. YOUR BUILD: Your way, your chrome. After you apply, the sliders of your choice show up below.",
      "MERC NOVATO: primer día en Night City. Cuida tu puntería y cada disparo. EDGERUNNER: cuídate más del enemigo que de tu arma. MERC VETERANO: que se cuiden de ti y de tu arma. TU BUILD: a tu modo, tu cromo. Al aplicar, abajo salen las barras del que elegiste.");
    this.Text("Veteran Merc (smooth)",
      "Merc Veterano (suave)");
    this.Text("Rookie Merc (brutal)",
      "Merc Novato (brutal)");
    this.Text("Your Build",
      "Tu build");
    this.Text("Restore this preset",
      "Restaurar este preset");
    this.Text("Turn it on and apply: the chosen preset's sliders go back to their defaults. The other presets are left alone. It turns itself off once you are back in the game.",
      "Ponlo en Sí y aplica: las barras del preset elegido regresan a sus valores de fábrica. Los demás presets no se tocan. Al volver al juego se apaga solo.");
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
    this.Text("Settings: Your Build",
      "Ajustes: Tu build");
    this.Text("Kick strength (%)",
      "Fuerza del culatazo (%)");
    this.Text("Power of each kick. Default: 100.",
      "Potencia de cada golpe. De fábrica: 100.");
    this.Text("Growth on sustained fire (%)",
      "Cuánto crece al sostener (%)");
    this.Text("How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 100.",
      "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 100.");
    this.Text("Fatigue effect (%)",
      "Efecto del cansancio (%)");
    this.Text("How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 30.",
      "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 30.");
    this.Text("Burst drift (%)",
      "Desvío en ráfaga (%)");
    this.Text("How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 50.",
      "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 50.");
    this.Text("Tilt per shot (degrees)",
      "Ladeo por disparo (grados)");
    this.Text("How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 3.5.",
      "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 3.5.");
    this.Text("Push per shot (% of FOV)",
      "Empuje por disparo (% del FOV)");
    this.Text("Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 1.7.",
      "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 1.7.");
    this.Text("Settings: Rookie Merc",
      "Ajustes: Merc Novato");
    this.Text("Power of each kick. Default: 140.",
      "Potencia de cada golpe. De fábrica: 140.");
    this.Text("How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 130.",
      "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 130.");
    this.Text("How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 50.",
      "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 50.");
    this.Text("How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 70.",
      "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 70.");
    this.Text("How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 5.",
      "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 5.");
    this.Text("Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 2.5.",
      "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 2.5.");
    this.Text("Settings: Edgerunner",
      "Ajustes: Edgerunner");
    this.Text("Settings: Veteran Merc",
      "Ajustes: Merc Veterano");
    this.Text("Power of each kick. Default: 75.",
      "Potencia de cada golpe. De fábrica: 75.");
    this.Text("How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 60.",
      "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 60.");
    this.Text("How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 10.",
      "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 10.");
    this.Text("How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 30.",
      "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 30.");
    this.Text("How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 2.5.",
      "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 2.5.");
    this.Text("Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 1.2.",
      "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 1.2.");
  }
}
