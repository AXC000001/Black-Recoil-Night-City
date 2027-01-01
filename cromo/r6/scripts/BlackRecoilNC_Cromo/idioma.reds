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
    this.Text("How hard is your chrome?",
      "¿Qué tan duro es tu cromo?");
    this.Text("How much the cyberware V has installed helps you hold a gun. SOFT: half the help. HARD: the normal help. FULL METAL: one and a half times. YOUR CHROME: your way. Apply to switch: its sliders show up below. If a netrunner shuts down your cyberware, the help stops too. Needs Black Recoil Night City 0.2.0 or newer.",
      "Cuánto te ayuda el cromo que V trae puesto a sostener el arma. BLANDO: la mitad. DURO: lo normal. METÁLICO: una vez y media. TU CROMO: a tu modo. Aplica para cambiar: sus barras salen abajo. Si un netrunner te apaga el cromo, la ayuda se va con él. Necesita Black Recoil Night City 0.2.0 o más nuevo.");
    this.Text("Off",
      "Apagado");
    this.Text("Soft (all meat)",
      "Blando (pura carne)");
    this.Text("Hard (meat and metal)",
      "Duro (carne y metal)");
    this.Text("Full Metal (all chrome)",
      "Metálico (puro cromo)");
    this.Text("Your Chrome",
      "Tu cromo");
    this.Text("Restore the chrome in use",
      "Restaurar el cromo en uso");
    this.Text("Turn it on and apply: its sliders go back to their defaults. The others are left alone. It turns itself off when you return to the game.",
      "Ponlo en Sí y aplica: sus barras regresan a los valores de fábrica. Los demás no se tocan. Se apaga solo al volver al juego.");
    this.Text("Chrome in use: Soft",
      "Cromo en uso: Blando");
    this.Text("Chrome in use: Hard",
      "Cromo en uso: Duro");
    this.Text("Chrome in use: Full Metal",
      "Cromo en uso: Metálico");
    this.Text("Chrome in use: Your Chrome",
      "Cromo en uso: Tu cromo");
    this.Text("Arms (%)",
      "Brazos (%)");
    this.Text("Less kick and camera movement, above all with heavy weapons. Gorilla Arms help the most. Hand cyberware is not counted: the game already gives it its own bonus. Higher: more help. 0: none. 100: normal.",
      "Menos patada y menos movimiento de cámara, sobre todo con armas pesadas. Los de gorila son los que más ayudan. El cromo de manos no cuenta: el juego ya le da su propia ayuda. Más alto: más ayuda. 0: nada. 100: normal.");
    this.Text("Titanium Bones (%)",
      "Huesos de titanio (%)");
    this.Text("The kick grows less in long bursts. Higher: more help. 0: none. 100: normal.",
      "La patada crece menos en ráfagas largas. Más alto: más ayuda. 0: nada. 100: normal.");
    this.Text("Bionic Joints (%)",
      "Articulaciones biónicas (%)");
    this.Text("Your sights come back sooner. Higher: more help. 0: none. 100: normal.",
      "La mira vuelve antes. Más alto: más ayuda. 0: nada. 100: normal.");
    this.Text("Legs (%)",
      "Piernas (%)");
    this.Text("Steadier shots on the move. Lynx Paws help the most. Higher: more help, until moving adds no kick at all. 0: none. 100: normal.",
      "Disparas más firme en movimiento. Las Lynx Paws son las que más ayudan. Más alto: más ayuda, hasta que moverte ya no suma patada. 0: nada. 100: normal.");
  }
}
