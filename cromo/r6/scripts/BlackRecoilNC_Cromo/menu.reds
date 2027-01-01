// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - MENÚ: guarda las opciones y atiende el botón de restaurar.
//
// Funciona igual que el del mod principal (ajustes.reds). No se comparte el código porque cada mod tiene que compilar solo.
module BlackRecoilNC.Cromo

@if(ModuleExists("ModSettingsModule"))
import ModSettingsModule.*

public class MenuCromo extends DelayCallback {
  public let opciones: ref<OpcionesCromo>;
  private let sistema: wref<Cromo>;
  private let restaurado: Bool;   // ya se atendió este pedido

  public static func Nuevo(sistema: ref<Cromo>) -> ref<MenuCromo> {
    let m: ref<MenuCromo> = new MenuCromo();
    m.sistema = sistema;
    m.opciones = new OpcionesCromo();
    m.Conectar();
    m.restaurado = m.opciones.restaurarCromo;   // si se cerró el juego sin salir del menú, ya se restauró
    return m;
  }

  // Mod Settings avisa aquí al aplicar
  public func OnModSettingsChange() -> Void {
    if !this.opciones.restaurarCromo {
      this.restaurado = false;
    } else {
      if !this.restaurado {
        this.restaurado = true;   // antes de restaurar: aceptar los cambios vuelve a llamar aquí
        MenuCromo.DeFabrica(Presets.Categoria(this.opciones.presetCromo));
        this.ApagarLuego();
      };
    };
  }

  // Regresa el botón a No al volver al juego: en el menú, el MCM diría que el cambio no se guardó. Va con el reloj del
  // juego, que en pausa no avanza
  public func ApagarLuego() -> Void {
    if this.opciones.restaurarCromo {
      GameInstance.GetDelaySystem(this.sistema.GetGameInstance()).DelayCallback(this, 0.5, true);
    };
  }

  public func Call() -> Void {
    if this.opciones.restaurarCromo {
      MenuCromo.ApagarBoton();
    };
  }

  @if(ModuleExists("ModSettingsModule"))
  private func Conectar() -> Void {
    ModSettings.RegisterListenerToClass(this.opciones);
    ModSettings.RegisterListenerToModifications(this);
  }
  @if(ModuleExists("ModSettingsModule"))
  public func Desconectar() -> Void {
    ModSettings.UnregisterListenerToModifications(this);
    ModSettings.UnregisterListenerToClass(this.opciones);
  }
  @if(!ModuleExists("ModSettingsModule"))
  private func Conectar() -> Void {}
  @if(!ModuleExists("ModSettingsModule"))
  public func Desconectar() -> Void {}

  @if(ModuleExists("ModSettingsModule"))
  private static func DeFabrica(categoria: CName) -> Void {
    for v in ModSettings.GetVars(n"Black Recoil Night City", categoria) {
      let barra: ref<ModConfigVarFloat> = v as ModConfigVarFloat;
      if IsDefined(barra) {
        barra.SetValue(barra.GetDefaultValue());
      };
    };
    ModSettings.AcceptChanges();
  }
  @if(ModuleExists("ModSettingsModule"))
  private static func ApagarBoton() -> Void {
    for v in ModSettings.GetVars(n"Black Recoil Night City", n"Chrome") {
      let boton: ref<ModConfigVarBool> = v as ModConfigVarBool;
      if IsDefined(boton) {
        boton.SetValue(false);
      };
    };
    ModSettings.AcceptChanges();
  }
  @if(!ModuleExists("ModSettingsModule"))
  private static func DeFabrica(categoria: CName) -> Void {}
  @if(!ModuleExists("ModSettingsModule"))
  private static func ApagarBoton() -> Void {}
}
