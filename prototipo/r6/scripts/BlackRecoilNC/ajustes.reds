// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CENTRO: guarda el estado del mod y reparte el trabajo entre los demás archivos.
//
//   Entradas   ganchos.reds      todo lo que el mod engancha del juego
//   Menú       opciones.reds     las opciones        presets.reds     el preset en uso
//              idioma.reds       textos en español
//   Culatazo   perfil.reds       tabla por clase     direcciones.reds el golpe de cada bala (curva de RoN)
//              armas.reds        lo propio de cada arma: calibre y manejo
//              calor.reds        calor y postura     patada.reds      escribe la fuerza en el arma
//              enmano.reds       lo puesto en el arma   dispersion.reds  balas rectas
//              enchufe.reds      la ayuda del cromo, si está el mod opcional (carpeta cromo)
//   Visual     camara.reds       ladeo y empuje      reticula.reds    apertura de la retícula
//   Pruebas    dev.reds          mediciones          armero.reds     presta armas (no van en la versión pública)
//
// No cambiar de nombre ni borrar archivos ya publicados: quien actualice copiando encima se quedaría con el
// viejo, y dos clases iguales impiden que compilen todos los mods.
module BlackRecoilNC

@if(ModuleExists("ModSettingsModule"))
import ModSettingsModule.*

public class Ajustes extends ScriptableSystem {
  public let opciones: ref<Opciones>;   // lo del menú
  public let valores: ref<Valores>;     // lo que se usa: el preset elegido o las barras
  public let mano: ref<EnMano>;
  public let perfil: ref<Perfil>;   // el del arma en la mano; null si el mod no la toca
  public let calor: ref<Calor>;
  public let reticula: ref<Reticula>;
  private let restaurado: Bool;    // ya se atendió este pedido de restaurar
  private let apagado: Bool;       // ya se intentó regresar el botón a No

  public let dev: ref<Diagnostico>;   //dev

  //dev{
  // Prueba un preset sin tocar lo guardado en el menú
  public func ProbarPreset(cual: Int32) -> Void {
    this.opciones.preset = IntEnum<PresetRecoil>(cual);
    this.valores.Cargar(this.opciones);
  }

  // Mover una barra pasa a Tu build partiendo de lo que se estaba usando
  public func ProbarBarras() -> Void {
    if Equals(this.opciones.preset, PresetRecoil.MiBuild) {
      return;
    };
    this.opciones.fuerza = this.valores.fuerza;
    this.opciones.crece = this.valores.crece;
    this.opciones.cansancio = this.valores.cansancio;
    this.opciones.desvio = this.valores.desvio;
    this.opciones.ladeo = this.valores.ladeo;
    this.opciones.empuje = this.valores.empuje;
    this.ProbarPreset(3);
  }
  //dev}

  // Mod Settings avisa aquí al aplicar, aun con el juego en pausa. Restaurar en este momento deja que
  // el menú enseñe las barras ya restauradas. El botón se queda en Sí mientras tanto: si cambiara
  // solo, el MCM diría que el cambio no se guardó.
  public func OnModSettingsChange() -> Void {
    if !this.opciones.deFabrica {
      this.restaurado = false;
      this.apagado = false;
    } else {
      if !this.restaurado {
        this.restaurado = true;     // antes de restaurar: aceptar los cambios vuelve a llamar aquí
        Ajustes.DeFabrica(Ajustes.Categoria(this.opciones.preset));
      };
    };
    this.calor.Actualizar(false);
  }

  // Ya fuera del menú: regresa el botón a No. Un solo intento, por si el menú no deja escribir
  public func Atender() -> Void {
    if !this.opciones.deFabrica || this.apagado {
      return;
    };
    this.apagado = true;
    Ajustes.ApagarBoton();
  }

  private static func Categoria(preset: PresetRecoil) -> CName {
    switch preset {
      case PresetRecoil.Veterano: return n"Sliders in use: Veteran Merc";
      case PresetRecoil.Edgerunner: return n"Sliders in use: Edgerunner";
      case PresetRecoil.Novato: return n"Sliders in use: Rookie Merc";
      case PresetRecoil.Apagado: return n"None";
      default: return n"Sliders in use: Your Build";
    };
  }

  // Elegido en el menú: el arma se queda como la tiene el juego y el mod no hace nada hasta que se elija otro preset
  public func Apagado() -> Bool {
    return Equals(this.opciones.preset, PresetRecoil.Apagado);
  }

  // Arma lista o recién disparada: la toma si es otra y deja preparada la siguiente bala
  public func Preparar(arma: ref<WeaponObject>, jugador: ref<PlayerPuppet>) -> Void {
    if !IsDefined(arma) || !IsDefined(jugador) {
      return;
    };
    let retomada: Bool = this.calor.Lista(arma, jugador);
    if this.Apagado() {
      this.calor.Quitar();
      return;
    };
    let nueva: Bool = this.mano.Tomar(arma);
    if nueva {
      this.perfil = Perfil.De(arma, this.mano);
    };
    this.calor.Actualizar(nueva || retomada);
  }

  // ¿El mod tiene puesta esta arma?
  public func Lleva(arma: ref<WeaponObject>) -> Bool {
    return IsDefined(this.perfil) && this.mano.Hay() && Equals(this.mano.Entidad(), arma.GetEntityID());
  }

  public func Rectas() -> Bool {
    return this.opciones.balasRectas && !this.Apagado() && (!IsDefined(this.perfil) || this.perfil.rectas);
  }

  private func OnAttach() -> Void {
    this.opciones = new Opciones();
    this.valores = new Valores();
    this.dev = new Diagnostico();   //dev
    this.mano = new EnMano();
    this.calor = new Calor();
    this.calor.ajustes = this;
    this.reticula = new Reticula();
    this.reticula.ajustes = this;
    Ajustes.Conectar(this, this.opciones);
    this.restaurado = this.opciones.deFabrica;   // si se cerró el juego sin salir del menú, ya se restauró
    this.valores.Cargar(this.opciones);
  }

  private func OnDetach() -> Void {
    Ajustes.Desconectar(this, this.opciones);
  }

  public static func Dame(game: GameInstance) -> ref<Ajustes> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"BlackRecoilNC.Ajustes") as Ajustes;
  }

  // El reloj del juego, en segundos: se detiene en pausa y va más lento con el tiempo ralentizado
  public static func Ahora(jugador: wref<PlayerPuppet>) -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(jugador.GetGame()));
  }

  @if(ModuleExists("ModSettingsModule"))
  private static func Conectar(a: ref<Ajustes>, o: ref<Opciones>) -> Void {
    ModSettings.RegisterListenerToClass(o);
    ModSettings.RegisterListenerToModifications(a);
  }
  @if(ModuleExists("ModSettingsModule"))
  private static func Desconectar(a: ref<Ajustes>, o: ref<Opciones>) -> Void {
    ModSettings.UnregisterListenerToModifications(a);
    ModSettings.UnregisterListenerToClass(o);
  }
  @if(!ModuleExists("ModSettingsModule"))
  private static func Conectar(a: ref<Ajustes>, o: ref<Opciones>) -> Void {}
  @if(!ModuleExists("ModSettingsModule"))
  private static func Desconectar(a: ref<Ajustes>, o: ref<Opciones>) -> Void {}

  // Igual que hace el MCM: cambiar cada valor y aceptar todo junto. Se guarda como si fuera a mano.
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
    for v in ModSettings.GetVars(n"Black Recoil Night City", n"Preset") {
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
