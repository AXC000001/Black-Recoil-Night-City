// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - PRUEBAS: presta cualquier arma para probarla. No va en la versión pública.
//
// La da, la equipa en el hueco del arma en la mano y le pone munición.
// Devolver las quita todas y regresa las que había. Usa los pedidos del propio juego (GameplayEquipRequest).
module BlackRecoilNC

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
