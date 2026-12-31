// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - lo que el jugador puede cambiar (menú Mod Settings) y su acceso.
// Sin Mod Settings instalado, el mod funciona igual con estos valores.
module BlackRecoilNC

@if(ModuleExists("ModSettingsModule"))
import ModSettingsModule.*

public class Opciones {
  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Preset")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Who's pulling the trigger?")
  @runtimeProperty("ModSettings.description", "ROOKIE MERC: First day in Night City. Watch your aim and every shot. EDGERUNNER: Watch out for the enemy, not your weapon. VETERAN MERC: Let them watch out for you and your weapon. YOUR BUILD: Your way, your chrome. After you apply, the sliders of your choice show up below.")
  @runtimeProperty("ModSettings.displayValues.Veterano", "Veteran Merc (smooth)")
  @runtimeProperty("ModSettings.displayValues.Edgerunner", "Edgerunner (normal)")
  @runtimeProperty("ModSettings.displayValues.Novato", "Rookie Merc (brutal)")
  @runtimeProperty("ModSettings.displayValues.MiBuild", "Your Build")
  public let preset: PresetRecoil = PresetRecoil.Edgerunner;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Preset")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Restore this preset")
  @runtimeProperty("ModSettings.description", "Turn it on and apply: the chosen preset's sliders go back to their defaults. The other presets are left alone. It turns itself off once you are back in the game.")
  public let deFabrica: Bool = false;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (any preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Straight bullets")
  @runtimeProperty("ModSettings.description", "Bullets go exactly where your sights point. Only the kick throws them off. Shotguns keep their spread and smart weapons keep the way they fire.")
  public let balasRectas: Bool = true;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (any preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Stance matters")
  @runtimeProperty("ModSettings.description", "Your weapon kicks less while crouching and more on the move.")
  public let postura: Bool = true;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (any preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Crosshair bloom (%)")
  @runtimeProperty("ModSettings.description", "How far the crosshair opens with each kick. Visual only, and only with straight bullets. 0 keeps it still.")
  @runtimeProperty("ModSettings.step", "10.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let reticula: Float = 100.0;

  // Solo en la versión de pruebas: publicar.py quita esta casilla
  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Pruebas")
  @runtimeProperty("ModSettings.category.order", "4")
  @runtimeProperty("ModSettings.displayName", "Modo dev")
  @runtimeProperty("ModSettings.description", "Muestra el panel de pruebas y graba cada disparo. Se queda como lo dejes, también al reiniciar.")
  public let modoDev: Bool = false;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "Power of each kick. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let fuerza: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Growth on sustained fire (%)")
  @runtimeProperty("ModSettings.description", "How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let crece: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let cansancio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let desvio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Tilt per shot (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 3.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let ladeo: Float = 3.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Your Build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Push per shot (% of FOV)")
  @runtimeProperty("ModSettings.description", "Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 1.7.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let empuje: Float = 1.7;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "Power of each kick. Default: 140.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let novatoFuerza: Float = 140.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Growth on sustained fire (%)")
  @runtimeProperty("ModSettings.description", "How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 130.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let novatoCrece: Float = 130.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let novatoCansancio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 70.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let novatoDesvio: Float = 70.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Tilt per shot (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let novatoLadeo: Float = 5.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Rookie Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Push per shot (% of FOV)")
  @runtimeProperty("ModSettings.description", "Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 2.5.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let novatoEmpuje: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "Power of each kick. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let edgerunnerFuerza: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Growth on sustained fire (%)")
  @runtimeProperty("ModSettings.description", "How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let edgerunnerCrece: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let edgerunnerCansancio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let edgerunnerDesvio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Tilt per shot (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 3.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let edgerunnerLadeo: Float = 3.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Push per shot (% of FOV)")
  @runtimeProperty("ModSettings.description", "Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 1.7.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let edgerunnerEmpuje: Float = 1.7;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Kick strength (%)")
  @runtimeProperty("ModSettings.description", "Power of each kick. Default: 75.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let veteranoFuerza: Float = 75.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Growth on sustained fire (%)")
  @runtimeProperty("ModSettings.description", "How much the kick heats up in long bursts. 0: every shot kicks the same. Default: 60.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let veteranoCrece: Float = 60.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Fatigue effect (%)")
  @runtimeProperty("ModSettings.description", "How much worse the weapon gets when V runs out of stamina. 0: not at all. 100: like the original game. Stamina cost is not changed. Default: 10.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let veteranoCansancio: Float = 10.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Burst drift (%)")
  @runtimeProperty("ModSettings.description", "How far the sights still are from centre when the next shot goes off. Lower means more control; 0: shots land together. Default: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let veteranoDesvio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Tilt per shot (degrees)")
  @runtimeProperty("ModSettings.description", "How far the view tilts with each rifle shot; other weapons scale from it. 0 turns it off. Default: 2.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let veteranoLadeo: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Settings: Veteran Merc")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Push per shot (% of FOV)")
  @runtimeProperty("ModSettings.description", "Zoom punch with each rifle shot; other weapons scale from it. 0 turns it off. Default: 1.2.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let veteranoEmpuje: Float = 1.2;
}

public class Ajustes extends ScriptableSystem {
  public let opciones: ref<Opciones>;   // lo del menú
  public let valores: ref<Valores>;     // lo que se usa: el preset elegido o las barras
  public let mano: ref<EnMano>;
  private let restaurado: Bool;    // ya se atendió este pedido de restaurar
  private let apagado: Bool;       // ya se intentó regresar el botón a No
  public let perfil: ref<Perfil>;   // el del arma en la mano; null si el mod no la toca
  public let calor: ref<Calor>;
  public let reticula: ref<Reticula>;

  // Lo que está puesto ahora mismo, para que el modo dev lo compare con lo que se ve
  public let ladeoAhora: Float;
  public let empujeAhora: Float;
  public let calorAhora: Float;
  public let fuerzaAhora: Float;    // por cuánto se multiplica la patada del juego
  public let posturaAhora: Float;

  // Para el modo dev: por qué se soltó el arma la última vez (1 el juego quitó esta, 2 quitó otra, 3 la
  // stamina llegó con otra, 4 se retomó mientras se guardaba) y cuántas veces hubo que retomarla
  public let motivo: Int32;
  public let retomadas: Int32;

  public func Soltar(motivo: Int32) -> Void {
    if this.mano.Hay() {
      this.motivo = motivo;
    };
    this.mano.Soltar();
  }

  // Cuántas veces cada escritura del ladeo encontró la cámara reescrita por otro mod
  public let reescritoEstado: Int32;
  public let reescritoAviso: Int32;

  public func Reescrito(lugar: Int32) -> Void {
    if lugar == 1 {
      this.reescritoEstado += 1;
    } else {
      this.reescritoAviso += 1;
    };
  }

  // Modo dev: prueba un preset sin tocar lo guardado en el menú
  public func ProbarPreset(cual: Int32) -> Void {
    this.opciones.preset = IntEnum<PresetRecoil>(cual);
    this.valores.Cargar(this.opciones);
  }

  // Modo dev: mover una barra pasa a Tu build partiendo de lo que se estaba usando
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
    this.calor.Vigilar();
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
      case PresetRecoil.Veterano: return n"Settings: Veteran Merc";
      case PresetRecoil.Edgerunner: return n"Settings: Edgerunner";
      case PresetRecoil.Novato: return n"Settings: Rookie Merc";
      default: return n"Settings: Your Build";
    };
  }

  public func Lleva(arma: ref<WeaponObject>) -> Bool {
    return IsDefined(this.perfil) && this.mano.Hay() && Equals(this.mano.Entidad(), arma.GetEntityID());
  }

  public func Rectas() -> Bool {
    return this.opciones.balasRectas && (!IsDefined(this.perfil) || this.perfil.rectas);
  }

  private func OnAttach() -> Void {
    this.opciones = new Opciones();
    this.valores = new Valores();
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
