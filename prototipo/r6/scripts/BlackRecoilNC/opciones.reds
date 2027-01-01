// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - MENÚ: cada campo es una opción de Mod Settings, con su valor de fábrica.
//
// Es largo y repetido porque Mod Settings pide todas las etiquetas en cada campo. Sin él instalado, el
// mod usa estos valores. Los textos van en inglés; idioma.reds los traduce.
module BlackRecoilNC

public class Opciones {
  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Preset")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Who's pulling the trigger?")
  @runtimeProperty("ModSettings.description", "ROOKIE MERC: First day in Night City. Watch your aim and every shot. EDGERUNNER: Watch out for the enemy, not your weapon. VETERAN MERC: Let them watch out for you and your weapon. YOUR BUILD: Your way, your chrome. OFF: the game's own recoil, without anything from this mod. Apply to switch: its sliders show up below.")
  @runtimeProperty("ModSettings.displayValues.Veterano", "Veteran Merc (smooth)")
  @runtimeProperty("ModSettings.displayValues.Edgerunner", "Edgerunner (normal)")
  @runtimeProperty("ModSettings.displayValues.Novato", "Rookie Merc (brutal)")
  @runtimeProperty("ModSettings.displayValues.MiBuild", "Your Build")
  @runtimeProperty("ModSettings.displayValues.Apagado", "Off (original recoil)")
  public let preset: PresetRecoil = PresetRecoil.Edgerunner;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Preset")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Restore the preset in use")
  @runtimeProperty("ModSettings.description", "Turn it on and apply: its sliders go back to their defaults. The other presets are left alone. It turns itself off when you return to the game.")
  public let deFabrica: Bool = false;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (any preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Straight bullets")
  @runtimeProperty("ModSettings.description", "Bullets go exactly where your sights point. Only the kick throws them off. Shotguns keep their spread and smart weapons keep the way they fire.")
  public let balasRectas: Bool = true;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (any preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Stance matters")
  @runtimeProperty("ModSettings.description", "Your weapon kicks less while crouching and more on the move.")
  public let postura: Bool = true;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (any preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Crosshair bloom (%)")
  @runtimeProperty("ModSettings.description", "How far the crosshair opens with each kick. Visual only, and only with straight bullets. 0 keeps it still.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let reticula: Float = 100.0;

  //dev{ la casilla solo está en la versión de pruebas
  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Pruebas")
  @runtimeProperty("ModSettings.category.order", "6")
  @runtimeProperty("ModSettings.displayName", "Modo dev")
  @runtimeProperty("ModSettings.description", "Muestra el panel de pruebas y graba cada disparo. Se queda como lo dejes, también al reiniciar.")
  public let modoDev: Bool = false;
  //dev}

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "How hard each shot kicks. Higher: harder. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let fuerza: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Kick growth in bursts (%)")
  @runtimeProperty("ModSettings.description", "How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let crece: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let cansancio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let desvio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Camera tilt (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 3.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let ladeo: Float = 3.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Camera punch (% zoom)")
  @runtimeProperty("ModSettings.description", "Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 1.7.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let empuje: Float = 1.7;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "How hard each shot kicks. Higher: harder. Default: 140.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let novatoFuerza: Float = 140.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Kick growth in bursts (%)")
  @runtimeProperty("ModSettings.description", "How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 130.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let novatoCrece: Float = 130.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let novatoCansancio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 70.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let novatoDesvio: Float = 70.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Camera tilt (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let novatoLadeo: Float = 5.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Camera punch (% zoom)")
  @runtimeProperty("ModSettings.description", "Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 2.5.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let novatoEmpuje: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "How hard each shot kicks. Higher: harder. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let edgerunnerFuerza: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Kick growth in bursts (%)")
  @runtimeProperty("ModSettings.description", "How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let edgerunnerCrece: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let edgerunnerCansancio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let edgerunnerDesvio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Camera tilt (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 3.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let edgerunnerLadeo: Float = 3.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Camera punch (% zoom)")
  @runtimeProperty("ModSettings.description", "Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 1.7.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let edgerunnerEmpuje: Float = 1.7;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "How hard each shot kicks. Higher: harder. Default: 75.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let veteranoFuerza: Float = 75.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Kick growth in bursts (%)")
  @runtimeProperty("ModSettings.description", "How much the kick grows while you hold the trigger. Higher: harder to control. 0: every shot kicks the same. Default: 60.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let veteranoCrece: Float = 60.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the kick gets as V runs out of stamina. Higher: worse. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 10.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let veteranoCansancio: Float = 10.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far off target your sights still are when the next shot goes off. Higher: bursts spread out more. 0: shots land together. Default: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let veteranoDesvio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Camera tilt (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 2.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let veteranoLadeo: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Sliders in use: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Camera punch (% zoom)")
  @runtimeProperty("ModSettings.description", "Quick zoom with each shot. Visual only. 0: off. The number is for rifles; other weapons scale from it. Default: 1.2.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let veteranoEmpuje: Float = 1.2;
}
