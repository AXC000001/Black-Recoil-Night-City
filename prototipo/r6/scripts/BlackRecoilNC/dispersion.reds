// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: balas rectas: anula la dispersión del arma, así solo el culatazo desvía
// los tiros. Multiplica por cero, de modo que tampoco cuentan la de moverse ni la del cansancio.
// Las escopetas y las inteligentes se quedan con la suya (ver Perfil.rectas).
module BlackRecoilNC

public abstract class Dispersion {

  // Deja el arma como pide el menú. Barato si ya está así: se puede llamar en cada bala.
  public static func Aplicar(mano: ref<EnMano>, rectas: Bool) -> Void {
    let lista: array<gamedataStatType> = [
      gamedataStatType.SpreadDefaultX, gamedataStatType.SpreadDefaultY,
      gamedataStatType.SpreadMaxX, gamedataStatType.SpreadMaxY,
      gamedataStatType.SpreadAdsDefaultX, gamedataStatType.SpreadAdsDefaultY,
      gamedataStatType.SpreadAdsMaxX, gamedataStatType.SpreadAdsMaxY,
      gamedataStatType.SpreadChangePerShot, gamedataStatType.SpreadAdsChangePerShot,
      gamedataStatType.SpreadFastSpeedMinAdd, gamedataStatType.SpreadFastSpeedMaxAdd,
      gamedataStatType.SpreadAdsFastSpeedMinAdd, gamedataStatType.SpreadAdsFastSpeedMaxAdd
    ];
    for stat in lista {
      mano.Poner(stat, gameStatModifierType.Multiplier, rectas ? 0.0 : 1.0);
    };
  }
}
