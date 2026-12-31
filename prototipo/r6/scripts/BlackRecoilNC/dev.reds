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

// Presta cualquier arma para probarla: la da, la equipa en el hueco del arma en la mano y le pone munición.
// Devolver las quita todas y regresa las que había. Usa los pedidos del propio juego (GameplayEquipRequest).
public class Armero extends DelayCallback {
  private let jugador: wref<PlayerPuppet>;
  private let prestadas: array<ItemID>;
  private let devolviendo: Bool;
  private let antes: array<ItemID>;      // lo que había en los tres huecos antes de la primera

  // Dice qué pasó, para el panel
  public func Dar(jugador: ref<PlayerPuppet>, nombre: String) -> String {
    if !IsDefined(jugador) {
      return "Entra a una partida";
    };
    if this.devolviendo {
      return "Espera, se estan devolviendo las otras";
    };
    let id: TweakDBID = TDBID.Create(nombre);
    if !IsDefined(TweakDBInterface.GetWeaponItemRecord(id)) {
      return "No existe esa arma: " + nombre;
    };
    this.jugador = jugador;
    let datos: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(jugador);
    let bolsa: ref<TransactionSystem> = GameInstance.GetTransactionSystem(jugador.GetGame());
    if ArraySize(this.prestadas) == 0 {
      ArrayClear(this.antes);
      let i: Int32 = 0;
      while i < 3 {
        ArrayPush(this.antes, datos.GetItemInEquipSlot(gamedataEquipmentArea.Weapon, i));
        i += 1;
      };
    };
    let arma: ItemID;
    for prestada in this.prestadas {
      if ItemID.GetTDBID(prestada) == id && bolsa.HasItem(jugador, prestada) {
        arma = prestada;
      };
    };
    if !ItemID.IsValid(arma) {
      arma = ItemID.FromTDBID(id);
      if !bolsa.GiveItem(jugador, arma, 1) {
        return "El juego no dio el arma";
      };
      ArrayPush(this.prestadas, arma);
    };
    let municion: ItemID = WeaponObject.GetAmmoType(arma);
    let falta: Int32 = 200 - bolsa.GetItemQuantity(jugador, municion);
    if ItemID.IsValid(municion) && falta > 0 {
      bolsa.GiveItem(jugador, municion, falta);
    };
    let enMano: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(jugador);
    if IsDefined(enMano) && Equals(enMano.GetItemID(), arma) {
      return "Municion lista";
    };
    let hueco: Int32 = datos.GetSlotIndex(arma);
    if hueco < 0 && IsDefined(enMano) {
      hueco = datos.GetSlotIndex(enMano.GetItemID());
    };
    this.Equipar(arma, hueco >= 0 && hueco < 3 ? hueco : 0, true);
    return "Pedida: " + nombre;
  }

  public func Prestadas() -> Int32 {
    return ArraySize(this.prestadas);
  }

  public func Devolver() -> Void {
    if !IsDefined(this.jugador) || this.devolviendo || ArraySize(this.prestadas) == 0 {
      return;
    };
    let datos: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(this.jugador);
    let bolsa: ref<TransactionSystem> = GameInstance.GetTransactionSystem(this.jugador.GetGame());
    let enMano: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(this.jugador);
    let i: Int32 = 0;
    while i < ArraySize(this.antes) {
      let puesta: ItemID = datos.GetItemInEquipSlot(gamedataEquipmentArea.Weapon, i);
      if ArrayContains(this.prestadas, puesta) {
        if ItemID.IsValid(this.antes[i]) && bolsa.HasItem(this.jugador, this.antes[i]) {
          this.Equipar(this.antes[i], i, IsDefined(enMano) && Equals(enMano.GetItemID(), puesta));
        } else {
          let quitar: ref<UnequipRequest> = new UnequipRequest();
          quitar.owner = this.jugador;
          quitar.areaType = gamedataEquipmentArea.Weapon;
          quitar.slotIndex = i;
          EquipmentSystem.GetInstance(this.jugador).QueueRequest(quitar);
        };
      };
      i += 1;
    };
    this.devolviendo = true;
    // Hasta que la suya esté en la mano; quitarle al juego un arma en uso no es buena idea
    GameInstance.GetDelaySystem(this.jugador.GetGame()).DelayCallback(this, 1.5, false);
  }

  public func Call() -> Void {
    this.devolviendo = false;
    if !IsDefined(this.jugador) {
      return;
    };
    let bolsa: ref<TransactionSystem> = GameInstance.GetTransactionSystem(this.jugador.GetGame());
    for prestada in this.prestadas {
      if bolsa.HasItem(this.jugador, prestada) {
        bolsa.RemoveItem(this.jugador, prestada, 1);
      };
    };
    ArrayClear(this.prestadas);
  }

  private func Equipar(arma: ItemID, hueco: Int32, sacar: Bool) -> Void {
    let pedido: ref<GameplayEquipRequest> = new GameplayEquipRequest();
    pedido.owner = this.jugador;
    pedido.itemID = arma;
    pedido.slotIndex = hueco;
    pedido.forceEquipWeapon = sacar;
    EquipmentSystem.GetInstance(this.jugador).QueueRequest(pedido);
  }
}
