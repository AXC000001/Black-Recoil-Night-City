// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: los modificadores que el mod tiene puestos en el arma en la mano.
//
// Viven con el jugador (Ajustes), no con el arma: al guardarla, el juego destruye su objeto pero el
// arma conserva los valores, y unos modificadores nuevos se sumarían a los de antes. Con un solo
// juego, que siempre se quita antes de ponerse, no puede haber dos.
module BlackRecoilNC

public class EnMano {
  private let stats: wref<StatsSystem>;
  private let entidad: EntityID;
  private let arma: StatsObjectID;
  private let hay: Bool;
  private let mods: array<ref<gameConstantStatModifierData>>;
  private let puestos: array<Bool>;

  // Pasa los modificadores a esta arma y dice si es otra. Barato si ya es la misma.
  public func Tomar(arma: ref<WeaponObject>) -> Bool {
    let entidad: EntityID = arma.GetEntityID();
    if this.hay && Equals(this.entidad, entidad) {
      return false;
    };
    this.Soltar();
    this.stats = GameInstance.GetStatsSystem(arma.GetGame());
    this.entidad = entidad;
    this.arma = Cast<StatsObjectID>(entidad);
    this.hay = true;
    for mod in this.mods {
      this.stats.RemoveModifier(this.arma, mod);   // por si quedó de la vez anterior
    };
    return true;
  }

  public func Soltar() -> Void {
    if !this.hay {
      return;
    };
    let i: Int32 = 0;
    while i < ArraySize(this.mods) {
      // Sin UncacheModifier: si aquí no se pudo quitar, Tomar tiene que poder reconocerlo después
      this.stats.RemoveModifier(this.arma, this.mods[i]);
      this.puestos[i] = false;
      i += 1;
    };
    this.hay = false;
  }

  public func Hay() -> Bool { return this.hay; }
  public func Entidad() -> EntityID { return this.entidad; }

  public func Stat(stat: gamedataStatType) -> Float {
    return this.stats.GetStatValue(this.arma, stat);
  }

  // Lo que suma o multiplica el nuestro ahora mismo
  public func Valor(stat: gamedataStatType, neutro: Float) -> Float {
    let i: Int32 = this.Buscar(stat);
    return i >= 0 && this.puestos[i] ? this.mods[i].value : neutro;
  }

  // Un solo modificador por stat. El neutro (sumar 0, multiplicar por 1) equivale a quitarlo.
  public func Poner(stat: gamedataStatType, tipo: gameStatModifierType, valor: Float) -> Void {
    if !this.hay {
      return;
    };
    let neutro: Float = Equals(tipo, gameStatModifierType.Multiplier) ? 1.0 : 0.0;
    let i: Int32 = this.Buscar(stat);
    if i < 0 {
      if valor == neutro {
        return;
      };
      i = ArraySize(this.mods);
      ArrayPush(this.mods, RPGManager.CreateStatModifier(stat, tipo, valor) as gameConstantStatModifierData);
      ArrayPush(this.puestos, false);
    };
    if this.puestos[i] ? this.mods[i].value == valor : valor == neutro {
      return;
    };
    this.stats.RemoveModifier(this.arma, this.mods[i]);
    this.stats.UncacheModifier(this.mods[i]);
    this.mods[i].value = valor;
    this.puestos[i] = valor != neutro;
    if this.puestos[i] {
      this.stats.AddModifier(this.arma, this.mods[i]);
    };
  }

  // Ajusta nuestro sumando hasta que el valor FINAL del stat sea el que queremos. Accesorios y
  // perks pueden multiplicarlo: el primer cambio dice por cuánto y el segundo lo corrige.
  public func Llevar(stat: gamedataStatType, objetivo: Float, margen: Float) -> Void {
    let factor: Float = 1.0;
    let actual: Float = this.Stat(stat);
    let i: Int32 = 0;
    while i < 3 && AbsF(objetivo - actual) > margen {
      let cambio: Float = (objetivo - actual) / factor;
      this.Poner(stat, gameStatModifierType.Additive, this.Valor(stat, 0.0) + cambio);
      let nuevo: Float = this.Stat(stat);
      if (nuevo - actual) / cambio > 0.05 {
        factor = (nuevo - actual) / cambio;
      };
      actual = nuevo;
      i += 1;
    };
  }

  private func Buscar(stat: gamedataStatType) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.mods) {
      if Equals(this.mods[i].statType, stat) {
        return i;
      };
      i += 1;
    };
    return -1;
  }
}
