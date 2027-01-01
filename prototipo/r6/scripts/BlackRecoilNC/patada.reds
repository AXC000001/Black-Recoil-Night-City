// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: la fuerza va DENTRO del multiplicador del cansancio.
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

// Iguala la patada mínima a la máxima: la suerte ya va en la fuerza (ver Golpe.Sortear)
@addField(PlayerWeaponHandlingModifiers)
private let brncPareja: Float;

// Qué parte del castigo por cansancio se deja pasar: 1 como el juego, 0 nada
@addField(PlayerWeaponHandlingModifiers)
private let brncParte: Float;

// Lo último que pidió el cansancio, sin lo nuestro. Sin aviso de stamina todavía, 1
@addField(PlayerWeaponHandlingModifiers)
private let brncCansancio: Float;

@addMethod(PlayerWeaponHandlingModifiers)
public func BrncPatada(arma: EntityID, fuerza: Float, pareja: Float, parte: Float) -> Void {
  if !this.brncHay || NotEquals(this.brncArma, arma) {
    this.BrncLimpiar();
    if this.brncCansancio <= 0.0 {
      this.brncCansancio = 1.0;
    };
    this.brncArma = arma;
    this.brncHay = true;
  } else {
    if this.brncFuerza == fuerza && this.brncPareja == pareja && this.brncParte == parte {
      return;
    };
  };
  this.brncFuerza = fuerza;
  this.brncPareja = pareja;
  this.brncParte = parte;
  let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(this.m_player.GetGame());
  let nadie: EntityID;
  for mod in this.recoilGroup {
    if PlayerWeaponHandlingModifiers.BrncEsPatada(mod.statType) {
      this.UpdateModifier(stats, this.brncCansancio, arma, nadie, mod);
    };
  };
}

// La patada que el juego le da al arma, a partir de la que tiene ahora: sin lo nuestro ni el cansancio
@addMethod(PlayerWeaponHandlingModifiers)
public func BrncDelJuego(arma: EntityID, patada: Float) -> Float {
  let puesto: Float = this.brncHay && Equals(this.brncArma, arma)
    ? this.BrncCansado(this.brncCansancio) * this.brncFuerza
    : this.brncCansancio;
  return puesto > 0.0 ? patada / puesto : patada;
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

// Mod apagado con el arma en la mano: le deja solo el cansancio del juego, sin recortarlo. No se usa BrncSoltar
// porque también quitaría el del juego, que no lo vuelve a poner hasta que cambie la stamina
@addMethod(PlayerWeaponHandlingModifiers)
public func BrncDejar() -> Void {
  if this.brncHay {
    this.BrncPatada(this.brncArma, 1.0, 1.0, 1.0);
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

// El valor que lleva este modificador en el arma del mod, a partir del que pide el juego por el cansancio
@addMethod(PlayerWeaponHandlingModifiers)
private func BrncValor(stat: gamedataStatType, pedido: Float) -> Float {
  if Equals(stat, gamedataStatType.RecoilKickMax) {
    return this.BrncCansado(pedido) * this.brncFuerza;
  };
  if Equals(stat, gamedataStatType.RecoilKickMin) {
    return this.BrncCansado(pedido) * this.brncFuerza * this.brncPareja;
  };
  return PlayerWeaponHandlingModifiers.BrncEsAbanico(stat) ? this.BrncCansado(pedido) : pedido;
}
