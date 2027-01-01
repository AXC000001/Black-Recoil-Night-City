// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - PRESETS: cuánto de lo que da cada pieza (piezas.reds) se usa.
//
// 100% es lo diseñado. Cada preset tiene sus cuatro barras en el menú, y todas se pueden editar y restaurar.
module BlackRecoilNC.Cromo

enum PresetCromo {
  Apagado = 0,
  Ligero = 1,
  Normal = 2,
  Fuerte = 3,
  Propio = 4
}

public abstract class Presets {
  public static func Aplicar(o: ref<OpcionesCromo>, piezas: ref<Piezas>) -> Void {
    switch o.presetCromo {
      case PresetCromo.Ligero: piezas.Ajustar(o.ligeroBrazos, o.ligeroHuesos, o.ligeroArticulaciones, o.ligeroPiernas); break;
      case PresetCromo.Normal: piezas.Ajustar(o.normalBrazos, o.normalHuesos, o.normalArticulaciones, o.normalPiernas); break;
      case PresetCromo.Fuerte: piezas.Ajustar(o.fuerteBrazos, o.fuerteHuesos, o.fuerteArticulaciones, o.fuertePiernas); break;
      case PresetCromo.Propio: piezas.Ajustar(o.propioBrazos, o.propioHuesos, o.propioArticulaciones, o.propioPiernas); break;
      default: piezas.Ajustar(0.0, 0.0, 0.0, 0.0);
    };
  }

  // Dónde están sus barras en el menú
  public static func Categoria(preset: PresetCromo) -> CName {
    switch preset {
      case PresetCromo.Ligero: return n"Chrome: Secondhand";
      case PresetCromo.Normal: return n"Chrome: Ripperdoc's Choice";
      case PresetCromo.Fuerte: return n"Chrome: Borderline Cyberpsycho";
      case PresetCromo.Propio: return n"Chrome: Your Chrome";
      default: return n"None";
    };
  }
}
