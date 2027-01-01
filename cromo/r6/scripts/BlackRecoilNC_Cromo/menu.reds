// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - MENÚ: guarda las opciones y atiende el botón de restaurar.
//
// Funciona igual que el del mod principal (ajustes.reds). No se comparte el código porque cada mod tiene que compilar solo.
module BlackRecoilNC.Cromo

@if(ModuleExists("ModSettingsModule"))
import ModSettingsModule.*

public class MenuCromo {
  public let opciones: ref<OpcionesCromo>;
  private let restaurado: Bool;   // ya se atendió este pedido
  private let apagado: Bool;      // ya se intentó regresar el botón a No
  private let visto: Bool;        // ya se vio prendido, y a qué hora del juego
  private let hora: Float;

  public static func Nuevo() -> ref<MenuCromo> {
    let m: ref<MenuCromo> = new MenuCromo();
    m.opciones = new OpcionesCromo();
    m.Conectar();
    m.restaurado = m.opciones.restaurarCromo;   // si se cerró el juego sin salir del menú, ya se restauró
    return m;
  }

  // Mod Settings avisa aquí al aplicar
  public func OnModSettingsChange() -> Void {
    if !this.opciones.restaurarCromo {
      this.restaurado = false;
      this.apagado = false;
      this.visto = false;
      return;
    };
    if !this.restaurado {
      this.restaurado = true;   // antes de restaurar: aceptar los cambios vuelve a llamar aquí
      MenuCromo.DeFabrica(Presets.Categoria(this.opciones.presetCromo));
    };
  }

  // Regresa el botón a No fuera del menú: dentro, el MCM diría que el cambio no se guardó. En el menú la hora del juego
  // no avanza. Un solo intento, por si el menú no deja escribir
  public func Atender(ahora: Float) -> Void {
    if !this.opciones.restaurarCromo || this.apagado {
      return;
    };
    if !this.visto {
      this.visto = true;
      this.hora = ahora;
      return;
    };
    if ahora - this.hora > 0.5 {
      this.apagado = true;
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
