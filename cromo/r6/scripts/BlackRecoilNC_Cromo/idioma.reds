// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - MENÚ: los textos en español. Cada texto en inglés de opciones.reds es la clave de su
// traducción: sin Codeware, o en otro idioma, se ve el inglés.
module BlackRecoilNC.Cromo

@if(ModuleExists("Codeware.Localization"))
import Codeware.Localization.*

@if(ModuleExists("Codeware.Localization"))
public class TextosCromo extends ModLocalizationProvider {
  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    switch language {
      case n"es-es": return new EspanolCromo();
      case n"es-mx": return new EspanolCromo();
      default: return null;
    };
  }

  public func GetFallback() -> CName {
    return n"";
  }
}

@if(ModuleExists("Codeware.Localization"))
public class EspanolCromo extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    this.Text("Chrome",
      "Cromo");
    this.Text("How good is your chrome?",
      "¿Qué tal aguanta tu cromo?");
    this.Text("How much your cyberware helps you hold a gun. Only what V has installed counts. ARMS: less kick, more so with heavy weapons; Gorilla Arms help the most. TITANIUM BONES: long bursts climb less. BIONIC JOINTS: your sights come back sooner. LEGS: steadier on the move; Lynx Paws help the most. If a netrunner shuts down your cyberware, all of this goes with it. Hand cyberware already works on its own. After you apply, the sliders of your choice show up below. Needs Black Recoil Night City 0.2.0 or newer.",
      "Cuánto te ayuda el cromo a sostener el arma. Solo cuenta lo que V trae puesto. BRAZOS: menos patada, sobre todo con armas pesadas; los de gorila son los que más ayudan. HUESOS DE TITANIO: las ráfagas largas trepan menos. ARTICULACIONES BIÓNICAS: la mira vuelve antes. PIERNAS: más firme en movimiento; las Lynx Paws son las que más ayudan. Si un netrunner te apaga el cromo, todo esto se va con él. El cromo de manos ya funciona por su cuenta. Al aplicar, abajo salen las barras de lo que elijas. Necesita Black Recoil Night City 0.2.0 o más nuevo.");
    this.Text("Off",
      "Apagado");
    this.Text("Secondhand (light)",
      "De segunda mano (ligero)");
    this.Text("Ripperdoc's Choice (normal)",
      "Recomendado por tu matasanos (normal)");
    this.Text("Borderline Cyberpsycho (strong)",
      "Al borde de la ciberpsicosis (fuerte)");
    this.Text("Your Chrome",
      "Tu cromo");
    this.Text("Restore this chrome preset",
      "Restaurar este preset de cromo");
    this.Text("Turn it on and apply: the chosen chrome preset's sliders go back to their defaults. The others are left alone. It turns itself off once you are back in the game with a gun in hand.",
      "Préndelo y aplica: las barras del preset de cromo elegido vuelven a sus valores de fábrica. Los demás no cambian. Se apaga solo cuando vuelves al juego con un arma en la mano.");
    this.Text("Chrome: Secondhand",
      "Cromo: De segunda mano");
    this.Text("Chrome: Ripperdoc's Choice",
      "Cromo: Recomendado por tu matasanos");
    this.Text("Chrome: Borderline Cyberpsycho",
      "Cromo: Al borde de la ciberpsicosis");
    this.Text("Chrome: Your Chrome",
      "Cromo: Tu cromo");
    this.Text("Arms (%)",
      "Brazos (%)");
    this.Text("How much your arm cyberware takes off the kick and the camera. 0: nothing. 100: as designed. Light weapons always keep most of their kick.",
      "Cuánto le quitan tus brazos a la patada y a la cámara. 0: nada. 100: como se diseñó. Las armas ligeras siempre conservan la mayor parte de su patada.");
    this.Text("Titanium Bones (%)",
      "Huesos de titanio (%)");
    this.Text("How much less long bursts climb. 0: no help. 100: as designed.",
      "Cuánto menos trepan las ráfagas largas. 0: sin ayuda. 100: como se diseñó.");
    this.Text("Bionic Joints (%)",
      "Articulaciones biónicas (%)");
    this.Text("How much sooner your sights come back. 0: no help. 100: as designed.",
      "Cuánto antes vuelve la mira. 0: sin ayuda. 100: como se diseñó.");
    this.Text("Legs (%)",
      "Piernas (%)");
    this.Text("How much steadier you fire on the move. 0: no help. 100: as designed. At best, moving adds no kick at all.",
      "Cuánto más firme disparas en movimiento. 0: sin ayuda. 100: como se diseñó. Como mucho, moverte ya no suma patada.");
  }
}
