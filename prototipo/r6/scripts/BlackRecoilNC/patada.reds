// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - la fuerza del culatazo va DENTRO del multiplicador del cansancio.
//
// El juego guarda los modificadores por stat, tipo y valor, y dos iguales comparten ficha. Con uno
// nuestro aparte, al valer los dos 2.0 (cadera caliente y sin stamina) uno borraba la ficha del otro,
// que ya no se podía quitar: la patada se duplicaba para siempre. Ver pruebas/duplicado.py.
module BlackRecoilNC

@addField(PlayerWeaponHandlingModifiers)
private let brncArma: EntityID;

@addField(PlayerWeaponHandlingModifiers)
private let brncHay: Bool;

@addField(PlayerWeaponHandlingModifiers)
private let brncFuerza: Float;

// Qué parte del castigo por cansancio se deja pasar: 1 como el juego, 0 nada
@addField(PlayerWeaponHandlingModifiers)
private let brncParte: Float;

// Lo último que pidió el cansancio, sin lo nuestro. Sin aviso de stamina todavía, 1
@addField(PlayerWeaponHandlingModifiers)
private let brncCansancio: Float;

@addMethod(PlayerWeaponHandlingModifiers)
public func BrncPatada(arma: EntityID, fuerza: Float, parte: Float) -> Void {
  if !this.brncHay || NotEquals(this.brncArma, arma) {
    this.BrncLimpiar();
    if this.brncCansancio <= 0.0 {
      this.brncCansancio = 1.0;
    };
    this.brncArma = arma;
    this.brncHay = true;
  } else {
    if this.brncFuerza == fuerza && this.brncParte == parte {
      return;
    };
  };
  this.brncFuerza = fuerza;
  this.brncParte = parte;
  let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(this.m_player.GetGame());
  let nadie: EntityID;
  for mod in this.recoilGroup {
    if PlayerWeaponHandlingModifiers.BrncEsPatada(mod.statType) {
      this.UpdateModifier(stats, this.brncCansancio, arma, nadie, mod);
    };
  };
}

// Quita lo nuestro del arma en la que se puso. El juego los quita del arma que CREE tener en la mano;
// si en un cambio ya es la nueva (o ninguna), se quedaban en la vieja y ya no se podían quitar: una
// Carnage se quedó pateando 0.29 de lo suyo (2026-12-22). Hay que llamarlo antes de cambiarles el valor.
@addMethod(PlayerWeaponHandlingModifiers)
private func BrncLimpiar() -> Void {
  if !this.brncHay {
    return;
  };
  let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(this.m_player.GetGame());
  let vieja: StatsObjectID = Cast<StatsObjectID>(this.brncArma);
  for mod in this.recoilGroup {
    stats.RemoveModifier(vieja, mod);
  };
  for mod in this.spreadGroup {
    stats.RemoveModifier(vieja, mod);
  };
}

// Al guardar el arma, después de que el juego quite los suyos
@addMethod(PlayerWeaponHandlingModifiers)
public func BrncSoltar() -> Void {
  this.BrncLimpiar();
  this.brncHay = false;
  this.brncCansancio = 1.0;
}

@addMethod(PlayerWeaponHandlingModifiers)
private static func BrncEsPatada(stat: gamedataStatType) -> Bool {
  return Equals(stat, gamedataStatType.RecoilKickMin) || Equals(stat, gamedataStatType.RecoilKickMax);
}

// En las balas rectas da igual; cuenta en las armas que conservan su dispersión
@addMethod(PlayerWeaponHandlingModifiers)
private static func BrncEsAbanico(stat: gamedataStatType) -> Bool {
  return Equals(stat, gamedataStatType.SpreadDefaultX) || Equals(stat, gamedataStatType.SpreadDefaultY)
    || Equals(stat, gamedataStatType.SpreadAdsDefaultX) || Equals(stat, gamedataStatType.SpreadAdsDefaultY);
}

// Solo se recorta el castigo (más de 1): hay perks que hacen que cansado se tire mejor
@addMethod(PlayerWeaponHandlingModifiers)
private func BrncCansado(valor: Float) -> Float {
  return valor > 1.0 ? 1.0 + (valor - 1.0) * this.brncParte : valor;
}

@wrapMethod(PlayerWeaponHandlingModifiers)
private func UpdateModifier(statsSystem: ref<StatsSystem>, newValue: Float, rightWeaponId: EntityID, leftWeaponId: EntityID, modifier: wref<gameConstantStatModifierData>) -> Void {
  let valor: Float = newValue;
  let nuestra: Bool = this.brncHay && Equals(rightWeaponId, this.brncArma);
  if this.brncHay && !nuestra {
    // Ya es otra arma: limpiar la vieja antes de perderle la pista. También se suelta EnMano, o el
    // repaso de 5 por segundo volvería a poner la patada en la vieja y dejaría pegada la de la nueva
    this.BrncSoltar();
    let ajustes: ref<Ajustes> = Ajustes.Dame(this.m_player.GetGame());
    if IsDefined(ajustes) {
      ajustes.mano.Soltar();
    };
  };
  if PlayerWeaponHandlingModifiers.BrncEsPatada(modifier.statType) {
    this.brncCansancio = newValue;
    if nuestra {
      valor = this.BrncCansado(newValue) * this.brncFuerza;
    };
  } else {
    if nuestra && PlayerWeaponHandlingModifiers.BrncEsAbanico(modifier.statType) {
      valor = this.BrncCansado(newValue);
    };
  };
  wrappedMethod(statsSystem, valor, rightWeaponId, leftWeaponId, modifier);
}
