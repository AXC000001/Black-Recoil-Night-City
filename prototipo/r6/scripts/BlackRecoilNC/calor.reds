// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - la fuerza de la siguiente patada: categoría, calor, postura y preset.
//
// Cada bala calienta y la patada crece; al dejar de tirar, se enfría. Parte de la patada del juego
// (con su cansancio, perks y accesorios) y aquí solo se multiplica.
module BlackRecoilNC

public class Calor extends DelayCallback {
  public let ajustes: wref<Ajustes>;
  public let jugador: wref<PlayerPuppet>;
  private let calor: Float;
  private let reloj: Float;
  private let vigila: Bool;
  private let pedido: Float;
  private let apuntaba: Bool;
  private let postura: Float = 1.0;
  private let version: Int32;    // la de Valores con la que se calculó la última fuerza

  // Arma nueva en la mano: empieza fría
  public func Vaciar() -> Void {
    this.calor = 0.0;
  }

  // Bala disparada (disparo = true) o cambio de algo: deja puesta la fuerza de la siguiente
  public func Actualizar(disparo: Bool) -> Void {
    let perfil: ref<Perfil> = this.ajustes.perfil;
    let manejo: ref<PlayerWeaponHandlingModifiers> = this.jugador.GetPlayerWeaponHandler();
    let mano: ref<EnMano> = this.ajustes.mano;
    if !IsDefined(perfil) || !IsDefined(manejo) || !mano.Hay() {
      return;
    };
    let ahora: Float = this.Ahora();
    let valores: ref<Valores> = this.ajustes.valores;
    valores.Cargar(this.ajustes.opciones);
    this.version = valores.version;
    this.apuntaba = this.Apunta();
    this.postura = this.Postura();
    this.calor = MaxF(0.0, this.calor - perfil.enfria * MaxF(0.0, ahora - this.reloj));
    this.reloj = ahora;
    if disparo {
      this.calor = MinF(1.0, this.calor + perfil.PorBala(this.apuntaba));
    };
    let fuerza: Float = valores.fuerza * 0.01 * this.postura
      * perfil.Escala(this.apuntaba, this.calor * valores.crece * 0.01);
    manejo.BrncPatada(mano.Entidad(), fuerza, valores.cansancio * 0.01);
    this.ajustes.calorAhora = this.calor;
    this.ajustes.fuerzaAhora = fuerza;
    this.ajustes.posturaAhora = this.postura;
    // Con el arma en la mano se revisa 5 veces por segundo: Vigilar no siempre corre antes de la primera
    // bala (medido el 2026-12-21). Si el aviso se perdió, se vuelve a pedir
    if !this.vigila || ahora - this.pedido > 1.0 {
      this.Pedir();
    };
  }

  // En cada cuadro con un arma del mod: solo hace algo al apuntar, agacharse o cambiar de paso
  public func Vigilar() -> Void {
    if !IsDefined(this.ajustes.perfil) || !this.ajustes.mano.Hay() || !IsDefined(this.jugador) {
      return;
    };
    this.ajustes.valores.Cargar(this.ajustes.opciones);   // por si cambió el menú
    if this.ajustes.valores.version != this.version || NotEquals(this.Apunta(), this.apuntaba) || this.Postura() != this.postura {
      this.Actualizar(false);
    };
  }

  public func Call() -> Void {
    this.vigila = false;
    if IsDefined(this.ajustes) && IsDefined(this.jugador) {
      this.ajustes.Atender();
      this.Actualizar(false);
    };
  }

  private func Pedir() -> Void {
    this.vigila = true;
    this.pedido = this.Ahora();
    GameInstance.GetDelaySystem(this.jugador.GetGame()).DelayCallback(this, 0.2, true);
  }

  private func Ahora() -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(this.jugador.GetGame()));
  }

  private func Apunta() -> Bool {
    let bb: ref<IBlackboard> = this.jugador.GetPlayerStateMachineBlackboard();
    return IsDefined(bb)
      && bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.UpperBody) == EnumInt(gamePSMUpperBodyStates.Aim);
  }

  // Los de RoN: agachado x0.8 y en movimiento hasta x1.3 (a 2.5 m/s). Por escalones, para no
  // cambiar los stats del arma en cada cuadro.
  private func Postura() -> Float {
    let bb: ref<IBlackboard> = this.jugador.GetPlayerStateMachineBlackboard();
    if !this.ajustes.opciones.postura || !IsDefined(bb)
        || bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Vehicle) != 0 {
      return 1.0;                // en un vehículo, la velocidad es la del vehículo
    };
    let estado: Int32 = bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Locomotion);
    let agachado: Bool = estado == EnumInt(gamePSMLocomotionStates.Crouch)
      || estado == EnumInt(gamePSMLocomotionStates.CrouchSprint)
      || estado == EnumInt(gamePSMLocomotionStates.CrouchDodge);
    let paso: Float = Vector4.Length2D(this.jugador.GetVelocity());
    let mueve: Float = paso < 0.6 ? 1.0 : (paso < 2.0 ? 1.15 : 1.3);
    return agachado ? 0.8 * mueve : mueve;
  }
}
