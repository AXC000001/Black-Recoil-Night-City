// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - MENÚ: los tres presets, el del jugador ("Tu build") y apagado.
//
// El mod siempre lee de Valores, que se llena con las barras del preset elegido. Cada preset tiene las
// suyas en el menú; sus números de fábrica son los valores iniciales de Opciones (opciones.reds).
module BlackRecoilNC

enum PresetRecoil {
  Veterano = 0,
  Edgerunner = 1,
  Novato = 2,
  MiBuild = 3,
  Apagado = 4
}

public class Valores {
  public let version: Int32;     // sube con cada cambio; así cualquiera puede llamar a Cargar
  public let nombre: String;
  public let fuerza: Float;      // % de la patada
  public let crece: Float;       // % de lo que crece al sostener el gatillo
  public let cansancio: Float;   // % de lo que empeora sin stamina
  public let desvio: Float;      // % de lo que le falta a la mira por volver
  public let ladeo: Float;       // grados, fusil
  public let empuje: Float;      // % del FOV, fusil

  public func Cargar(o: ref<Opciones>) -> Void {
    switch o.preset {
      case PresetRecoil.Veterano: this.Pon("Merc Veterano", o.veteranoFuerza, o.veteranoCrece, o.veteranoCansancio, o.veteranoDesvio, o.veteranoLadeo, o.veteranoEmpuje); break;
      case PresetRecoil.Edgerunner: this.Pon("Edgerunner", o.edgerunnerFuerza, o.edgerunnerCrece, o.edgerunnerCansancio, o.edgerunnerDesvio, o.edgerunnerLadeo, o.edgerunnerEmpuje); break;
      case PresetRecoil.Novato: this.Pon("Merc Novato", o.novatoFuerza, o.novatoCrece, o.novatoCansancio, o.novatoDesvio, o.novatoLadeo, o.novatoEmpuje); break;
      case PresetRecoil.Apagado: this.Pon("Apagado", o.fuerza, o.crece, o.cansancio, o.desvio, o.ladeo, o.empuje); break;   // no se usan (ver Ajustes.Apagado)
      default: this.Pon("Tu build", o.fuerza, o.crece, o.cansancio, o.desvio, o.ladeo, o.empuje);
    };
  }

  private func Pon(nombre: String, fuerza: Float, crece: Float, cansancio: Float, desvio: Float, ladeo: Float, empuje: Float) -> Void {
    if this.fuerza == fuerza && this.crece == crece && this.cansancio == cansancio && this.desvio == desvio
        && this.ladeo == ladeo && this.empuje == empuje && Equals(this.nombre, nombre) {
      return;
    };
    this.version += 1;
    this.nombre = nombre;
    this.fuerza = fuerza;
    this.crece = crece;
    this.cansancio = cansancio;
    this.desvio = desvio;
    this.ladeo = ladeo;
    this.empuje = empuje;
  }
}
