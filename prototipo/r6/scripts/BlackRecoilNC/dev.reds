// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - PRUEBAS: lo que el panel de CET lee para medir. No va en la versión pública.
//
// publicar.py quita este archivo, las líneas que acaban en //dev y los tramos entre //dev{ y //dev}.
module BlackRecoilNC

public class Diagnostico {
  // Lo que el mod tiene puesto ahora, para compararlo con lo que se ve
  public let ladeoAhora: Float;
  public let empujeAhora: Float;
  public let calorAhora: Float;
  public let fuerzaAhora: Float;    // por cuánto se multiplica la patada del juego
  public let posturaAhora: Float;

  // Cuántas veces cada escritura del ladeo encontró la cámara reescrita por otro mod
  public let reescritoEstado: Int32;
  public let reescritoAviso: Int32;

  // Por qué se soltó el arma la última vez (1 el juego quitó esta, 2 quitó otra, 3 la stamina llegó con
  // otra, 4 se retomó mientras se guardaba) y cuántas veces hubo que retomarla
  public let motivo: Int32;
  public let retomadas: Int32;

  // La última bala, en grados: a dónde debía llegar la mira, y qué parte del pico anterior se descontó
  public let balas: Int32;
  public let metaArriba: Float;
  public let metaIzquierda: Float;
  public let resto: Float;

  // Las armas que presta el panel
  private let armero: ref<Armero>;

  public func Armero() -> ref<Armero> {
    if !IsDefined(this.armero) {
      this.armero = new Armero();
    };
    return this.armero;
  }

  public func Suelta(mano: ref<EnMano>, motivo: Int32) -> Void {
    if mano.Hay() {
      this.motivo = motivo;
    };
  }

  public func Reescrito(enEstado: Bool) -> Void {
    if enEstado {
      this.reescritoEstado += 1;
    } else {
      this.reescritoAviso += 1;
    };
  }
}
