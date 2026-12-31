// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - CENTRO: mod opcional. El cromo de V ayuda a aguantar el arma.
//
//   cromo.reds      este: junta todo y deja la ayuda lista para el mod principal
//   piezas.reds     qué cromo trae V y cuánto da cada pieza
//   opciones.reds   la casilla del menú       idioma.reds   textos en español
//
// No toca el arma ni el juego. El mod principal (0.2.0 o más nuevo) pide la ayuda en su enchufe.reds; sin él, esto no
// hace nada. El nombre del módulo, Dame, Calcular y los cinco números de abajo son el trato entre los dos: no cambiarlos.
// Lo que el juego ya rebaja (cromo de manos, habilidades, Berserk) no se repite aquí. Ver pruebas/cromo.py.
module BlackRecoilNC.Cromo

@if(ModuleExists("ModSettingsModule"))
import ModSettingsModule.*

public class Cromo extends ScriptableSystem {
  // La ayuda, en veces lo normal
  public let patada: Float = 1.0;
  public let camara: Float = 1.0;
  public let trepa: Float = 1.0;
  public let vuelta: Float = 1.0;
  public let mueve: Float = 1.0;

  private let opciones: ref<OpcionesCromo>;

  //dev{ el panel puede fingir piezas, sin tocar las de V
  public let puestas: array<CName>;
  public let fingir: Bool;
  private let fingidas: array<CName>;

  // Pone o quita una. La primera empieza sin nada puesto
  public func Fingir(pieza: String) -> Void {
    let nombre: CName = StringToName(pieza);
    if !this.fingir {
      ArrayClear(this.fingidas);
      this.fingir = true;
    };
    if !ArrayRemove(this.fingidas, nombre) {
      ArrayPush(this.fingidas, nombre);
    };
  }

  public func Hackear(jugador: ref<PlayerPuppet>) -> Void {
    StatusEffectHelper.ApplyStatusEffect(jugador, t"AIQuickHackStatusEffect.HackCyberware");
  }

  public func Lista() -> String {
    let texto: String = "";
    for pieza in this.puestas {
      texto += (StrLen(texto) > 0 ? " " : "") + NameToString(pieza);
    };
    return texto;
  }
  //dev}

  public static func Dame(game: GameInstance) -> ref<Cromo> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"BlackRecoilNC.Cromo.Cromo") as Cromo;
  }

  // calibre: con cuánta fuerza pega el arma, en veces la típica de su clase
  // queda: la patada que el juego le deja, con todo lo que ya la rebaja, en veces la de serie
  public func Calcular(jugador: ref<PlayerPuppet>, tipo: gamedataItemType, calibre: Float, queda: Float) -> Void {
    let puestas: array<CName>;
    if this.opciones.ayuda && !Cromo.Hackeado(jugador) {
      puestas = Piezas.Puestas(jugador);
      //dev{
      if this.fingir {
        puestas = this.fingidas;
      };
      //dev}
    };
    this.puestas = puestas;   //dev
    let piezas: ref<Piezas> = Piezas.De(puestas);
    let aprovecha: Float = Cromo.Aprovecha(tipo, calibre);
    // Entre el juego y los brazos, nunca menos del 40% de la patada de serie
    this.patada = ClampF(1.0 - piezas.brazos * aprovecha, MinF(1.0, 0.4 / MaxF(queda, 0.01)), 1.0);
    this.camara = 0.5 + 0.5 * this.patada;   // la mitad: el tiro se aguanta mejor, pero se sigue sintiendo
    this.trepa = 1.0 - piezas.huesos * aprovecha;
    this.vuelta = 1.0 - piezas.articulaciones;
    this.mueve = 1.0 - piezas.piernas;
  }

  // Un netrunner le apagó el cromo a V: 12 segundos
  private static func Hackeado(jugador: ref<PlayerPuppet>) -> Bool {
    return StatusEffectSystem.ObjectHasStatusEffect(jugador, t"AIQuickHackStatusEffect.HackCyberware");
  }

  // Qué parte de la fuerza de V se aprovecha: toda en las armas pesadas. Las ligeras ya patean poco y con toda se
  // quedarían sin nada
  private static func Aprovecha(tipo: gamedataItemType, calibre: Float) -> Float {
    let parte: Float;
    switch tipo {
      case gamedataItemType.Wea_Handgun: parte = 0.40; break;
      case gamedataItemType.Wea_SubmachineGun: parte = 0.50; break;
      case gamedataItemType.Wea_Revolver: parte = 0.60; break;
      case gamedataItemType.Wea_AssaultRifle:
      case gamedataItemType.Wea_Rifle: parte = 0.75; break;
      case gamedataItemType.Wea_PrecisionRifle: parte = 0.85; break;
      default: parte = 1.0;   // ametralladoras, escopetas y francotiradores
    };
    return MinF(1.0, parte * ClampF(calibre, 0.7, 1.3));
  }

  private func OnAttach() -> Void {
    this.opciones = new OpcionesCromo();
    Cromo.Conectar(this.opciones);
  }

  private func OnDetach() -> Void {
    Cromo.Desconectar(this.opciones);
  }

  @if(ModuleExists("ModSettingsModule"))
  private static func Conectar(o: ref<OpcionesCromo>) -> Void {
    ModSettings.RegisterListenerToClass(o);
  }
  @if(ModuleExists("ModSettingsModule"))
  private static func Desconectar(o: ref<OpcionesCromo>) -> Void {
    ModSettings.UnregisterListenerToClass(o);
  }
  @if(!ModuleExists("ModSettingsModule"))
  private static func Conectar(o: ref<OpcionesCromo>) -> Void {}
  @if(!ModuleExists("ModSettingsModule"))
  private static func Desconectar(o: ref<OpcionesCromo>) -> Void {}
}
