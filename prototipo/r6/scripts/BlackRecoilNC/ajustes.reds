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
  @runtimeProperty("ModSettings.displayName", "¿Quién jala el gatillo?")
  @runtimeProperty("ModSettings.description", "MERC NOVATO: primer día en Night City. Cuida tu puntería y cada disparo. EDGERUNNER: cuídate más del enemigo que de tu arma. MERC VETERANO: que se cuiden de ti y de tu arma. TU BUILD: a tu modo, tu cromo. Al aplicar, abajo salen las barras del que elegiste.")
  @runtimeProperty("ModSettings.displayValues.Veterano", "Merc Veterano (suave)")
  @runtimeProperty("ModSettings.displayValues.Edgerunner", "Edgerunner (normal)")
  @runtimeProperty("ModSettings.displayValues.Novato", "Merc Novato (brutal)")
  @runtimeProperty("ModSettings.displayValues.MiBuild", "Tu build")
  public let preset: PresetRecoil = PresetRecoil.Edgerunner;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Preset")
  @runtimeProperty("ModSettings.category.order", "1")
  @runtimeProperty("ModSettings.displayName", "Restaurar este preset")
  @runtimeProperty("ModSettings.description", "Ponlo en Sí y aplica: las barras del preset elegido regresan a sus valores de fábrica. Los demás presets no se tocan. Al volver al juego se apaga solo.")
  public let deFabrica: Bool = false;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (con cualquier preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Balas rectas")
  @runtimeProperty("ModSettings.description", "La bala sale justo a donde apunta la mira. Solo el culatazo la desvía. Las escopetas conservan su abanico y las inteligentes su forma de disparar.")
  public let balasRectas: Bool = true;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (con cualquier preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "La postura cuenta")
  @runtimeProperty("ModSettings.description", "Agachado el arma patea menos; en movimiento, más.")
  public let postura: Bool = true;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "General (con cualquier preset)")
  @runtimeProperty("ModSettings.category.order", "3")
  @runtimeProperty("ModSettings.displayName", "Apertura de la retícula (%)")
  @runtimeProperty("ModSettings.description", "Cuánto se abre la retícula con cada culatazo. Solo es visual y solo con balas rectas. 0 la deja quieta.")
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
  @runtimeProperty("ModSettings.category", "Ajustes: Tu build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Fuerza del culatazo (%)")
  @runtimeProperty("ModSettings.description", "Potencia de cada golpe. De fábrica: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let fuerza: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Tu build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Cuánto crece al sostener (%)")
  @runtimeProperty("ModSettings.description", "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let crece: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Tu build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Efecto del cansancio (%)")
  @runtimeProperty("ModSettings.description", "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let cansancio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Tu build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Desvío en ráfaga (%)")
  @runtimeProperty("ModSettings.description", "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let desvio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Tu build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Ladeo por disparo (grados)")
  @runtimeProperty("ModSettings.description", "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 3.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let ladeo: Float = 3.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Tu build")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=MiBuild")
  @runtimeProperty("ModSettings.displayName", "Empuje por disparo (% del FOV)")
  @runtimeProperty("ModSettings.description", "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 1.7.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let empuje: Float = 1.7;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Novato")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Fuerza del culatazo (%)")
  @runtimeProperty("ModSettings.description", "Potencia de cada golpe. De fábrica: 140.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let novatoFuerza: Float = 140.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Novato")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Cuánto crece al sostener (%)")
  @runtimeProperty("ModSettings.description", "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 130.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let novatoCrece: Float = 130.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Novato")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Efecto del cansancio (%)")
  @runtimeProperty("ModSettings.description", "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let novatoCansancio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Novato")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Desvío en ráfaga (%)")
  @runtimeProperty("ModSettings.description", "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 70.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let novatoDesvio: Float = 70.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Novato")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Ladeo por disparo (grados)")
  @runtimeProperty("ModSettings.description", "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let novatoLadeo: Float = 5.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Novato")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Novato")
  @runtimeProperty("ModSettings.displayName", "Empuje por disparo (% del FOV)")
  @runtimeProperty("ModSettings.description", "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 2.5.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let novatoEmpuje: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Fuerza del culatazo (%)")
  @runtimeProperty("ModSettings.description", "Potencia de cada golpe. De fábrica: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let edgerunnerFuerza: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Cuánto crece al sostener (%)")
  @runtimeProperty("ModSettings.description", "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 100.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let edgerunnerCrece: Float = 100.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Efecto del cansancio (%)")
  @runtimeProperty("ModSettings.description", "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let edgerunnerCansancio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Desvío en ráfaga (%)")
  @runtimeProperty("ModSettings.description", "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 50.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let edgerunnerDesvio: Float = 50.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Ladeo por disparo (grados)")
  @runtimeProperty("ModSettings.description", "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 3.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let edgerunnerLadeo: Float = 3.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Edgerunner")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Edgerunner")
  @runtimeProperty("ModSettings.displayName", "Empuje por disparo (% del FOV)")
  @runtimeProperty("ModSettings.description", "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 1.7.")
  @runtimeProperty("ModSettings.step", "0.1")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "8.0")
  public let edgerunnerEmpuje: Float = 1.7;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Veterano")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Fuerza del culatazo (%)")
  @runtimeProperty("ModSettings.description", "Potencia de cada golpe. De fábrica: 75.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "25.0")
  @runtimeProperty("ModSettings.max", "300.0")
  public let veteranoFuerza: Float = 75.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Veterano")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Cuánto crece al sostener (%)")
  @runtimeProperty("ModSettings.description", "Cuánto se calienta la patada en ráfagas largas. 0: todas las balas patean igual. De fábrica: 60.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "200.0")
  public let veteranoCrece: Float = 60.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Veterano")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Efecto del cansancio (%)")
  @runtimeProperty("ModSettings.description", "Cuánto empeora el arma cuando V se queda sin stamina. 0: nada. 100: como el juego original. No cambia cuánta stamina gastas. De fábrica: 10.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "150.0")
  public let veteranoCansancio: Float = 10.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Veterano")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Desvío en ráfaga (%)")
  @runtimeProperty("ModSettings.description", "Cuánto le falta a la mira por volver cuando sale la siguiente bala. Menos es más control; 0: las balas caen juntas. De fábrica: 30.")
  @runtimeProperty("ModSettings.step", "5.0")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "100.0")
  public let veteranoDesvio: Float = 30.0;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Veterano")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Ladeo por disparo (grados)")
  @runtimeProperty("ModSettings.description", "Cuánto se inclina la vista con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 2.5.")
  @runtimeProperty("ModSettings.step", "0.5")
  @runtimeProperty("ModSettings.min", "0.0")
  @runtimeProperty("ModSettings.max", "10.0")
  public let veteranoLadeo: Float = 2.5;

  @runtimeProperty("ModSettings.mod", "Black Recoil Night City")
  @runtimeProperty("ModSettings.category", "Ajustes: Merc Veterano")
  @runtimeProperty("ModSettings.category.order", "2")
  @runtimeProperty("ModSettings.dependency", "preset=Veterano")
  @runtimeProperty("ModSettings.displayName", "Empuje por disparo (% del FOV)")
  @runtimeProperty("ModSettings.description", "Golpe de zoom con cada bala de fusil; las demás armas, en proporción. 0 lo apaga. De fábrica: 1.2.")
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
      case PresetRecoil.Veterano: return n"Ajustes: Merc Veterano";
      case PresetRecoil.Edgerunner: return n"Ajustes: Edgerunner";
      case PresetRecoil.Novato: return n"Ajustes: Merc Novato";
      default: return n"Ajustes: Tu build";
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
