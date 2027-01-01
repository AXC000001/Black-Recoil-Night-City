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
  @runtimeProperty("ModSettings.displayName", "How good is your chrome?")
  @runtimeProperty("ModSettings.description", "How much your cyberware helps you hold a gun. Only what V has installed counts. ARMS: less kick, more so with heavy weapons; Gorilla Arms help the most. TITANIUM BONES: long bursts climb less. BIONIC JOINTS: your sights come back sooner. LEGS: steadier on the move; Lynx Paws help the most. If a netrunner shuts down your cyberware, all of this goes with it. Hand cyberware already works on its own. After you apply, the sliders of your choice show up below. Needs Black Recoil Night City 0.2.0 or newer.")
  @runtimeProperty("ModSettings.displayValues.Apagado", "Off")
  @runtimeProperty("ModSettings.displayValues.Ligero", "Secondhand (light)")
  @runtimeProperty("ModSettings.displayValues.Normal", "Ripperdoc's Choice (normal)")
  @runtimeProperty("ModSettings.displayValues.Fuerte", "Borderline Cyberpsycho (strong)")
  @runtimeProperty("ModSettings.displayValues.Propio", "Your Chrome")
  public let presetCromo: PresetCromo = PresetCromo.Normal;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "Restore this chrome preset")
  @runtimeProperty("ModSettings.description", "Turn it on and apply: the chosen chrome preset's sliders go back to their defaults. The others are left alone. It turns itself off once you are back in the game with a gun in hand.")
  public let restaurarCromo: Bool = false;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Secondhand")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "How much your arm cyberware takes off the kick and the camera. 0: nothing. 100: as designed. Light weapons always keep most of their kick.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroBrazos: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Secondhand")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "How much less long bursts climb. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroHuesos: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Secondhand")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "How much sooner your sights come back. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroArticulaciones: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Secondhand")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Ligero")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "How much steadier you fire on the move. 0: no help. 100: as designed. At best, moving adds no kick at all.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let ligeroPiernas: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Ripperdoc's Choice")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "How much your arm cyberware takes off the kick and the camera. 0: nothing. 100: as designed. Light weapons always keep most of their kick.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalBrazos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Ripperdoc's Choice")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "How much less long bursts climb. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalHuesos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Ripperdoc's Choice")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "How much sooner your sights come back. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalArticulaciones: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Ripperdoc's Choice")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Normal")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "How much steadier you fire on the move. 0: no help. 100: as designed. At best, moving adds no kick at all.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let normalPiernas: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Borderline Cyberpsycho")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "How much your arm cyberware takes off the kick and the camera. 0: nothing. 100: as designed. Light weapons always keep most of their kick.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuerteBrazos: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Borderline Cyberpsycho")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "How much less long bursts climb. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuerteHuesos: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Borderline Cyberpsycho")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "How much sooner your sights come back. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuerteArticulaciones: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Borderline Cyberpsycho")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Fuerte")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "How much steadier you fire on the move. 0: no help. 100: as designed. At best, moving adds no kick at all.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let fuertePiernas: Float = 150.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Arms (%)")
  @runtimeProperty("ModSettings.description", "How much your arm cyberware takes off the kick and the camera. 0: nothing. 100: as designed. Light weapons always keep most of their kick.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioBrazos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Titanium Bones (%)")
  @runtimeProperty("ModSettings.description", "How much less long bursts climb. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioHuesos: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Bionic Joints (%)")
  @runtimeProperty("ModSettings.description", "How much sooner your sights come back. 0: no help. 100: as designed.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioArticulaciones: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Chrome: Your Chrome")
  @runtimeProperty("ModSettings.category.order", "5")
  @runtimeProperty("ModSettings.dependency", "presetCromo=Propio")
  @runtimeProperty("ModSettings.displayName", "Legs (%)")
  @runtimeProperty("ModSettings.description", "How much steadier you fire on the move. 0: no help. 100: as designed. At best, moving adds no kick at all.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let propioPiernas: Float = 100.0;
}
