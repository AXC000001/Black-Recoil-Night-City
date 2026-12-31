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
    this.Text("Your chrome takes the kick",
      "Tu cromo aguanta la patada");
    this.Text("ARMS: less kick, more so with heavy weapons; Gorilla Arms help the most. TITANIUM BONES: long bursts climb less. BIONIC JOINTS: your sights come back sooner. LEGS: steadier on the move; Lynx Paws help the most. If a netrunner shuts down your cyberware, all of this goes with it. Hand cyberware already works on its own. Needs Black Recoil Night City 0.2.0 or newer.",
      "BRAZOS: menos patada, sobre todo con armas pesadas; los de gorila son los que más ayudan. HUESOS DE TITANIO: las ráfagas largas trepan menos. ARTICULACIONES BIÓNICAS: la mira vuelve antes. PIERNAS: más firme en movimiento; las Lynx Paws son las que más ayudan. Si un netrunner te apaga el cromo, todo esto se va con él. El cromo de manos ya funciona por su cuenta. Necesita Black Recoil Night City 0.2.0 o más nuevo.");
  }
}
