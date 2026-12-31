// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: la ayuda del cromo de V, en veces lo normal. 1 es sin ayuda.
//
// La calcula el mod opcional (BlackRecoilNC_Cromo, en la carpeta cromo). Sin él todo se queda en 1. Los nombres que
// usa Leer son el trato entre los dos mods: si cambian en uno solo, a quien no actualice los dos no le compila nada.
module BlackRecoilNC

@if(ModuleExists("BlackRecoilNC.Cromo"))
import BlackRecoilNC.Cromo.Cromo

public class Ayuda {
  public let patada: Float = 1.0;   // qué tan lejos llega la mira
  public let camara: Float = 1.0;   // ladeo y empuje
  public let trepa: Float = 1.0;    // lo que crece al tirar seguido
  public let vuelta: Float = 1.0;   // lo que tarda la mira en volver
  public let mueve: Float = 1.0;    // el castigo por tirar en movimiento

  // queda: la patada que el juego le deja al arma, en veces la de serie
  @if(ModuleExists("BlackRecoilNC.Cromo"))
  public func Leer(jugador: ref<PlayerPuppet>, tipo: gamedataItemType, calibre: Float, queda: Float) -> Void {
    let cromo: ref<Cromo> = Cromo.Dame(jugador.GetGame());
    if !IsDefined(cromo) {
      return;
    };
    cromo.Calcular(jugador, tipo, calibre, queda);
    this.patada = cromo.patada;
    this.camara = cromo.camara;
    this.trepa = cromo.trepa;
    this.vuelta = cromo.vuelta;
    this.mueve = cromo.mueve;
  }
  @if(!ModuleExists("BlackRecoilNC.Cromo"))
  public func Leer(jugador: ref<PlayerPuppet>, tipo: gamedataItemType, calibre: Float, queda: Float) -> Void {}
}
