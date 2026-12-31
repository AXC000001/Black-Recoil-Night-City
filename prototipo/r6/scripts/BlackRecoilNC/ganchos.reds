// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - ENTRADAS: todo lo que el mod engancha del juego, en un solo lugar.
//
// Solo @wrapMethod, nunca @replaceMethod: siempre corre también lo del juego y lo de otros mods. Shift y Reflex
// Engine no tocan ninguno de estos.
module BlackRecoilNC

// ---------- Arma ----------

// Lista para tirar: prepara la primera bala
@wrapMethod(ReadyEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let jugador: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if IsDefined(jugador) && IsDefined(jugador.BrncAjustes()) {
    jugador.BrncAjustes().Preparar(scriptInterface.owner as WeaponObject, jugador);
  };
}

// Bala disparada: mueve la cámara y la retícula, y prepara la siguiente
@wrapMethod(CycleRoundEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let jugador: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  let arma: ref<WeaponObject> = scriptInterface.owner as WeaponObject;
  if !IsDefined(jugador) || !IsDefined(arma) || !IsDefined(jugador.BrncAjustes()) {
    return;
  };
  let ajustes: ref<Ajustes> = jugador.BrncAjustes();
  if ajustes.Lleva(arma) {
    ajustes.reticula.Disparo(jugador, ajustes.calor.Disparo());
    Sacudida.Disparo(jugador, ajustes);
  };
  ajustes.Preparar(arma, jugador);
}

// ---------- Cada cuadro ----------

// El estado de stamina corre siempre, con cualquier arma y postura
@wrapMethod(StaminaTransition)
protected func OnUpdate(timeDelta: Float, stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(timeDelta, stateContext, scriptInterface);
  let jugador: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if !IsDefined(jugador) {
    return;
  };
  if IsDefined(jugador.brncSacudida) {
    jugador.brncSacudida.Repasar();
  };
  let ajustes: ref<Ajustes> = jugador.BrncAjustes();
  if IsDefined(ajustes) {
    ajustes.Atender();
    ajustes.calor.Vigilar();
  };
}

// Se guarda en el jugador para no buscarlo por su nombre en cada cuadro
@addField(PlayerPuppet)
private let brncAjustes: wref<Ajustes>;

@addMethod(PlayerPuppet)
public func BrncAjustes() -> ref<Ajustes> {
  if !IsDefined(this.brncAjustes) {
    this.brncAjustes = Ajustes.Dame(this.GetGame());
  };
  return this.brncAjustes;
}

// ---------- Cansancio ----------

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

// El juego guarda un arma. Se suelta la nuestra aunque sea otra: si sigue en la mano, Calor.Revisar la retoma
@wrapMethod(PlayerWeaponHandlingModifiers)
public func RemoveHandlingModifiersFromWeapon(equippedRightHandWeapon: wref<WeaponObject>) -> Void {
  wrappedMethod(equippedRightHandWeapon);
  this.BrncSoltar();
  let ajustes: ref<Ajustes> = this.m_player.BrncAjustes();
  if IsDefined(ajustes) {
    ajustes.dev.Suelta(ajustes.mano, IsDefined(equippedRightHandWeapon) && Equals(equippedRightHandWeapon.GetEntityID(), ajustes.mano.Entidad()) ? 1 : 2);   //dev
    ajustes.mano.Soltar();
  };
}

// El juego cambia un modificador por el cansancio: en el arma del mod lleva también lo nuestro
@wrapMethod(PlayerWeaponHandlingModifiers)
private func UpdateModifier(statsSystem: ref<StatsSystem>, newValue: Float, rightWeaponId: EntityID, leftWeaponId: EntityID, modifier: wref<gameConstantStatModifierData>) -> Void {
  let nuestra: Bool = this.brncHay && Equals(rightWeaponId, this.brncArma);
  if this.brncHay && !nuestra {
    // Ya es otra arma: limpiar la vieja antes de perderle la pista. También se suelta EnMano, o el
    // repaso de 5 por segundo volvería a poner la patada en la vieja y dejaría pegada la de la nueva
    this.BrncSoltar();
    let ajustes: ref<Ajustes> = this.m_player.BrncAjustes();
    if IsDefined(ajustes) {
      ajustes.dev.Suelta(ajustes.mano, 3);   //dev
      ajustes.mano.Soltar();
    };
  };
  if PlayerWeaponHandlingModifiers.BrncEsPatada(modifier.statType) {
    this.brncCansancio = newValue;
  };
  wrappedMethod(statsSystem, nuestra ? this.BrncValor(modifier.statType, newValue) : newValue, rightWeaponId, leftWeaponId, modifier);
}

// ---------- Retícula ----------

@wrapMethod(gameuiCrosshairBaseGameController)
protected cb func OnPreIntro() -> Bool {
  wrappedMethod();
  let ajustes: ref<Ajustes> = Ajustes.Dame(this.GetGame());
  if IsDefined(ajustes) {
    ajustes.reticula.control = this;
  };
}

@wrapMethod(gameuiCrosshairBaseGameController)
protected cb func OnPreOutro() -> Bool {
  wrappedMethod();
  let ajustes: ref<Ajustes> = Ajustes.Dame(this.GetGame());
  // La siguiente arma puede haber entrado antes de que salga esta
  if IsDefined(ajustes) && ajustes.reticula.control == this {
    ajustes.reticula.control = null;
  };
}
