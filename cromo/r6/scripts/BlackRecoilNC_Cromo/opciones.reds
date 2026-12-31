// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - MENÚ: su única casilla. Sale en la página del mod principal, en su propia sección.
//
// Nunca en la sección "Preset": al restaurar, el principal apaga todas las casillas que haya ahí. Sin Mod Settings
// se queda prendida. El texto va en inglés; idioma.reds lo traduce.
module BlackRecoilNC.Cromo

public class OpcionesCromo {
  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "Your chrome takes the kick")
  @runtimeProperty("ModSettings.description", "ARMS: less kick, more so with heavy weapons; Gorilla Arms help the most. TITANIUM BONES: long bursts climb less. BIONIC JOINTS: your sights come back sooner. LEGS: steadier on the move; Lynx Paws help the most. If a netrunner shuts down your cyberware, all of this goes with it. Hand cyberware already works on its own. Needs Black Recoil Night City 0.2.0 or newer.")
  public let ayuda: Bool = true;
}
