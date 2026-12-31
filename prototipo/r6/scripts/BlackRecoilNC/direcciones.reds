// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - prototipo A1: ocho direcciones.
//
// Tras cada bala sortea hacia dónde irá la siguiente (cruz o diagonal, con un poco de ruido) y
// lo deja escrito en los stats nativos del arma. El culatazo y la vuelta los mueve el juego:
// aquí no hay nada por cuadro ni se toca la cámara (eso va en camara.reds).
module BlackRecoilNC

public abstract class Direcciones {

  // Grados a cada lado de la dirección elegida (en RoN, 0.15 radianes)
  public static func Ruido() -> Float = 8.6

  // Deja puestas la dirección, la fuerza y las balas rectas para la siguiente bala
  public static func Preparar(arma: ref<WeaponObject>, jugador: ref<PlayerPuppet>, disparo: Bool) -> Void {
    if !IsDefined(arma) || !IsDefined(jugador) {
      return;
    };
    let game: GameInstance = arma.GetGame();
    let ajustes: ref<Ajustes> = Ajustes.Dame(game);
    if !IsDefined(ajustes) {
      return;
    };
    ajustes.calor.Lista(arma);
    if ajustes.mano.Tomar(arma) {
      ajustes.perfil = Perfil.De(arma, ajustes.mano);
    };
    let perfil: ref<Perfil> = ajustes.perfil;
    if !IsDefined(perfil) {
      return;
    };
    // -135, -90 ... 180. En el juego arriba es 0 y los positivos van a la IZQUIERDA
    let grados: Float = Cast<Float>(RandRange(0, 8) - 3) * 45.0
      + RandRangeF(-Direcciones.Ruido(), Direcciones.Ruido());
    ajustes.mano.Llevar(gamedataStatType.RecoilDir, grados, 0.5);
    // 0 = vuelve casi del todo antes de la siguiente bala, 100 = le falta más. Con las balas
    // rectas, lo que falta por volver es lo único que abre los tiros en ráfaga.
    perfil.Base(ajustes.mano, 0.5 + ajustes.valores.desvio * 0.01);
    Dispersion.Aplicar(ajustes.mano, ajustes.Rectas());
    ajustes.calor.jugador = jugador;
    ajustes.calor.Actualizar(disparo);
  }
}

// Arma lista: deja sorteada la primera bala
@wrapMethod(ReadyEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  Direcciones.Preparar(scriptInterface.owner as WeaponObject, scriptInterface.executionOwner as PlayerPuppet, false);
}

// Bala disparada: sacude la cámara y sortea la siguiente
@wrapMethod(CycleRoundEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  Sacudida.Disparo(scriptInterface.executionOwner as PlayerPuppet, scriptInterface.owner as WeaponObject);
  Direcciones.Preparar(scriptInterface.owner as WeaponObject, scriptInterface.executionOwner as PlayerPuppet, true);
}

// La stamina multiplica también la DIRECCIÓN del recoil (cansado, 90 grados pasarían a 180).
// Se saca solo la dirección de ese grupo; la fuerza sigue empeorando con el cansancio.
@wrapMethod(PlayerWeaponHandlingModifiers)
public func OnAttach() -> Void {
  wrappedMethod();
  let i: Int32 = ArraySize(this.recoilGroup) - 1;
  while i >= 0 {
    if Equals(this.recoilGroup[i].statType, gamedataStatType.RecoilDir) {
      ArrayErase(this.recoilGroup, i);
    };
    i -= 1;
  };
}

@wrapMethod(PlayerWeaponHandlingModifiers)
public func RemoveHandlingModifiersFromWeapon(equippedRightHandWeapon: wref<WeaponObject>) -> Void {
  wrappedMethod(equippedRightHandWeapon);
  this.BrncSoltar();
  // Se suelta aunque sea por otra arma: si la nuestra sigue en la mano, Calor.Revisar la retoma
  let ajustes: ref<Ajustes> = Ajustes.Dame(this.m_player.GetGame());
  if IsDefined(ajustes) {
    ajustes.Soltar(IsDefined(equippedRightHandWeapon) && Equals(equippedRightHandWeapon.GetEntityID(), ajustes.mano.Entidad()) ? 1 : 2);
  };
}
