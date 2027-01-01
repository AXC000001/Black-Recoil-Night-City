// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - MENÚ: el preset de cromo y las barras de cada uno. Sale en la página del mod principal.
//
// Ninguna opción va en la sección "Preset": al restaurar, el principal apaga todas las casillas que haya ahí. En "Chrome",
// por lo mismo, la única casilla es la de restaurar. Los nombres de los campos no se repiten con los del principal.
// Los textos van en inglés; idioma.reds los traduce. Sin Mod Settings se usan estos valores.
module BlackRecoilNC.Cromo

public class OpcionesCromo {
  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "How hard is your chrome?")
  @runtimeProperty("ModSettings.description", "How much the cyberware V has installed helps you hold a gun. SOFT: half the help. HARD: the normal help. FULL METAL: one and a half times. YOUR CHROME: your way. Apply to switch: its sliders show up below. If a netrunner shuts down your cyberware, the help stops too. Needs Black Recoil Night City 0.2.0 or newer.")
  @runtimeProperty("ModSettings.displayValues.Apagado", "Off")
  @runtimeProperty("ModSettings.displayValues.Ligero", "Soft (all meat)")
  @runtimeProperty("ModSettings.displayValues.Normal", "Hard (meat and metal)")
  @runtimeProperty("ModSettings.displayValues.Fuerte", "Full Metal (all chrome)")
  @runtimeProperty("ModSettings.displayValues.Propio", "Your Chrome")
  public let presetCromo: PresetCromo = PresetCromo.Normal;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "Restore the chrome in use")
  @runtimeProperty("ModSettings.description", "Turn it on and apply: its sliders go back to their defaults. The others are left alone. It turns itself off when you return to the game.")
  public let restaurarCromo: Bool = false;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Soft")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "Less kick and camera movement, above all with heavy weapons. Gorilla Arms help the most. Hand cyberware is not counted: the game already gives it its own bonus. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroBrazos: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Soft")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "The kick grows less in long bursts. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroHuesos: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Soft")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "Your sights come back sooner. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroArticulaciones: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Soft")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "Steadier shots on the move. Lynx Paws help the most. Higher: more help, until moving adds no kick at all. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroPiernas: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Hard")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "Less kick and camera movement, above all with heavy weapons. Gorilla Arms help the most. Hand cyberware is not counted: the game already gives it its own bonus. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalBrazos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Hard")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "The kick grows less in long bursts. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalHuesos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Hard")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "Your sights come back sooner. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalArticulaciones: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Hard")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "Steadier shots on the move. Lynx Paws help the most. Higher: more help, until moving adds no kick at all. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalPiernas: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Full Metal")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "Less kick and camera movement, above all with heavy weapons. Gorilla Arms help the most. Hand cyberware is not counted: the game already gives it its own bonus. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuerteBrazos: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Full Metal")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "The kick grows less in long bursts. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuerteHuesos: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Full Metal")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "Your sights come back sooner. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuerteArticulaciones: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Full Metal")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "Steadier shots on the move. Lynx Paws help the most. Higher: more help, until moving adds no kick at all. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuertePiernas: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "Less kick and camera movement, above all with heavy weapons. Gorilla Arms help the most. Hand cyberware is not counted: the game already gives it its own bonus. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioBrazos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "The kick grows less in long bursts. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioHuesos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "Your sights come back sooner. Higher: more help. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioArticulaciones: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome in use: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "Steadier shots on the move. Lynx Paws help the most. Higher: more help, until moving adds no kick at all. 0: none. 100: normal.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioPiernas: Float = 100.0;
}
