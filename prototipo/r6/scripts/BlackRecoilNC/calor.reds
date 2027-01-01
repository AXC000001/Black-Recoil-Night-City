// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: el calor, la postura y el repaso del arma en la mano.
//
// Cada bala calienta y la mira llega más lejos; al dejar de tirar, se enfría. Este archivo decide CUÁNDO
// recalcular la siguiente bala; el golpe lo calcula direcciones.reds y lo escribe patada.reds.
module BlackRecoilNC

public class Calor extends DelayCallback {
  public let ajustes: wref<Ajustes>;
  public let calor: Float;                // de 0 a 1
  private let golpe: ref<Golpe>;
  private let jugador: wref<PlayerPuppet>;
  private let arma: wref<WeaponObject>;   // la última lista para tirar; el juego la destruye al guardarla
  private let retomada: Bool;             // se la volvió a poner Revisar y aún no ha vuelto a tirar
  private let reloj: Float;               // cuándo se enfrió por última vez
  private let vigila: Bool;               // hay un repaso pedido, y cuándo se pidió
  private let pedido: Float;
  // Con qué se calculó la siguiente bala
  private let apuntaba: Bool;
  private let postura: Float = 1.0;
  private let version: Int32;
  private let fijado: Float;              // cuándo se repasó por última vez lo que no cambia
  private let rectas: Bool;

  // Arma lista o recién disparada. Una nueva empieza fría; retomar la misma no la enfría. Dice si se había retomado:
  // pudo ser mientras se guardaba, con la patada a medias, y hay que volver a medirla (2026-12-31)
  public func Lista(arma: ref<WeaponObject>, jugador: ref<PlayerPuppet>) -> Bool {
    let retomada: Bool = this.retomada;
    if !IsDefined(this.golpe) {
      this.golpe = new Golpe();
    };
    if !IsDefined(this.arma) || NotEquals(this.arma.GetEntityID(), arma.GetEntityID()) {
      this.calor = 0.0;
      this.golpe.Vaciar();
    };
    this.arma = arma;
    this.jugador = jugador;
    this.retomada = false;
    return retomada;
  }

  // Salió la bala que estaba preparada. Dice a cuántos grados del centro llega la mira
  public func Disparo() -> Float {
    let ahora: Float = Ajustes.Ahora(this.jugador);
    this.Enfriar(ahora);
    this.calor = MinF(1.0, this.calor + this.ajustes.perfil.PorBala(this.apuntaba));
    this.golpe.Disparo(this.ajustes.perfil, this.ajustes.valores.desvio, ahora);
    // Aún no se prepara la siguiente: el arma sigue teniendo la patada de esta, con todo lo del juego
    let escala: Float = this.ajustes.mano.Stat(gamedataStatType.RecoilKickMax) / this.golpe.fuerza;
    //dev{
    this.ajustes.dev.balas += 1;
    this.ajustes.dev.metaArriba = this.golpe.picoArriba * escala;
    this.ajustes.dev.metaIzquierda = this.golpe.picoIzquierda * escala;
    this.ajustes.dev.resto = this.golpe.contado;
    //dev}
    return this.golpe.Lejos() * escala;
  }

  // Deja puesta la siguiente bala. Lo que no cambia de una a otra se repasa con arma nueva, al mover el menú,
  // si cambia la cadencia o el modo de disparo y una vez por segundo, por si lo movió un perk, un accesorio o el cromo
  public func Actualizar(medir: Bool) -> Void {
    if this.ajustes.Apagado() {
      this.Quitar();
      return;
    };
    let perfil: ref<Perfil> = this.ajustes.perfil;
    let mano: ref<EnMano> = this.ajustes.mano;
    if !IsDefined(perfil) || !mano.Hay() || !IsDefined(this.jugador) {
      return;
    };
    let manejo: ref<PlayerWeaponHandlingModifiers> = this.jugador.GetPlayerWeaponHandler();
    if !IsDefined(manejo) {
      return;
    };
    let ahora: Float = Ajustes.Ahora(this.jugador);
    let valores: ref<Valores> = this.ajustes.valores;
    valores.Cargar(this.ajustes.opciones);
    let rectas: Bool = this.ajustes.Rectas();
    if perfil.Cadencia(mano) || medir || ahora - this.fijado > 1.0 || valores.version != this.version || NotEquals(rectas, this.rectas) {
      this.version = valores.version;
      this.rectas = rectas;
      this.fijado = ahora;
      let patada: Float = manejo.BrncDelJuego(mano.Entidad(), mano.Stat(gamedataStatType.RecoilKickMax));
      if medir {
        perfil.Medir(patada);
      };
      perfil.Ayudar(this.jugador, patada);
      perfil.Fijar(mano, valores.desvio);
      Dispersion.Aplicar(mano, rectas);
    };
    let estado: ref<IBlackboard> = this.jugador.GetPlayerStateMachineBlackboard();
    this.apuntaba = this.Apunta(estado);
    this.postura = this.Postura(estado);
    this.Enfriar(ahora);
    // El calor que habrá cuando salga la bala
    let calor: Float = MaxF(0.0, this.calor - perfil.enfria * (this.golpe.Proxima(ahora) - ahora));
    this.golpe.Preparar(valores.fuerza * 0.01 * this.postura
      * perfil.Distancia(this.apuntaba, calor * valores.crece * 0.01), perfil.Suerte(), ahora);
    mano.Llevar(gamedataStatType.RecoilDir, this.golpe.grados, 0.5);
    manejo.BrncPatada(mano.Entidad(), this.golpe.fuerza, perfil.pareja, valores.cansancio * 0.01);
    this.ajustes.dev.calorAhora = this.calor;            //dev
    this.ajustes.dev.fuerzaAhora = this.golpe.fuerza;    //dev
    this.ajustes.dev.posturaAhora = this.postura;        //dev
    // Con el arma en la mano se revisa 5 veces por segundo: Vigilar no siempre corre antes de la primera
    // bala (medido el 2026-12-21). Si el aviso se perdió, se vuelve a pedir
    if !this.vigila || ahora - this.pedido > 1.0 {
      this.Pedir();
    };
  }

  // Mod apagado: le quita al arma en la mano todo lo nuestro. Al prenderlo, Vigilar la vuelve a tomar
  public func Quitar() -> Void {
    if !this.ajustes.mano.Hay() || !IsDefined(this.jugador) {
      return;
    };
    let manejo: ref<PlayerWeaponHandlingModifiers> = this.jugador.GetPlayerWeaponHandler();
    if IsDefined(manejo) {
      manejo.BrncDejar();
    };
    this.ajustes.mano.Soltar();
  }

  // En cada cuadro: solo recalcula al apuntar, cambiar de postura o si la mira volvió sin otra bala
  public func Vigilar() -> Void {
    if !IsDefined(this.jugador) {
      return;
    };
    if this.ajustes.Apagado() {
      this.Quitar();
      return;
    };
    if !this.ajustes.mano.Hay() || this.retomada {
      this.Revisar();
    };
    if !IsDefined(this.ajustes.perfil) || !this.ajustes.mano.Hay() {
      return;
    };
    let estado: ref<IBlackboard> = this.jugador.GetPlayerStateMachineBlackboard();
    if this.golpe.Vencido(Ajustes.Ahora(this.jugador)) || NotEquals(this.Apunta(estado), this.apuntaba) || this.Postura(estado) != this.postura {
      this.Actualizar(false);
    };
  }

  // El repaso de 5 veces por segundo
  public func Call() -> Void {
    this.vigila = false;
    if IsDefined(this.ajustes) && IsDefined(this.jugador) && !this.ajustes.Apagado() {
      this.Revisar();
      this.Actualizar(false);
      // Sin nada puesto Actualizar no lo pide: hay que seguir mirando mientras exista el arma
      if !this.vigila && IsDefined(this.arma) {
        this.Pedir();
      };
    };
  }

  // El juego manda soltar los modificadores también al vaciar la mano izquierda, al guardar el arma
  // anterior con la nueva ya lista, o con un aviso de stamina a destiempo. Si el arma sigue en la mano se
  // vuelve a tomar; sin esto la siguiente bala salía sin nada del mod (2026-12-22, ver pruebas/soltar.py).
  private func Revisar() -> Void {
    let tiene: Bool = this.EnLaMano();
    if this.ajustes.mano.Hay() {
      // Se retomó justo mientras se guardaba: el juego ya no va a avisar otra vez
      if this.retomada && !tiene {
        this.retomada = false;
        this.jugador.GetPlayerWeaponHandler().BrncSoltar();
        this.ajustes.dev.Suelta(this.ajustes.mano, 4);   //dev
        this.ajustes.mano.Soltar();
      };
      return;
    };
    this.retomada = false;
    if tiene {
      this.ajustes.Preparar(this.arma, this.jugador);
      this.retomada = true;
      this.ajustes.dev.retomadas += 1;   //dev
    };
  }

  private func EnLaMano() -> Bool {
    if !IsDefined(this.arma) {
      return false;
    };
    let ranuras: ref<TransactionSystem> = GameInstance.GetTransactionSystem(this.jugador.GetGame());
    let id: EntityID = this.arma.GetEntityID();
    let derecha: ref<ItemObject> = ranuras.GetItemInSlot(this.jugador, t"AttachmentSlots.WeaponRight");
    if IsDefined(derecha) && Equals(derecha.GetEntityID(), id) {
      return true;
    };
    let izquierda: ref<ItemObject> = ranuras.GetItemInSlot(this.jugador, t"AttachmentSlots.WeaponLeft");
    return IsDefined(izquierda) && Equals(izquierda.GetEntityID(), id);
  }

  private func Enfriar(ahora: Float) -> Void {
    this.calor = MaxF(0.0, this.calor - this.ajustes.perfil.enfria * MaxF(0.0, ahora - this.reloj));
    this.reloj = ahora;
  }

  private func Pedir() -> Void {
    this.vigila = true;
    this.pedido = Ajustes.Ahora(this.jugador);
    GameInstance.GetDelaySystem(this.jugador.GetGame()).DelayCallback(this, 0.2, true);
  }

  private func Apunta(bb: ref<IBlackboard>) -> Bool {
    return IsDefined(bb)
      && bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.UpperBody) == EnumInt(gamePSMUpperBodyStates.Aim);
  }

  // Los de RoN: agachado x0.8 y en movimiento hasta x1.3 (a 2.5 m/s). Por escalones, para no
  // cambiar los stats del arma en cada cuadro.
  private func Postura(bb: ref<IBlackboard>) -> Float {
    if !this.ajustes.opciones.postura || !IsDefined(bb)
        || bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Vehicle) != 0 {
      return 1.0;                // en un vehículo, la velocidad es la del vehículo
    };
    let estado: Int32 = bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Locomotion);
    let agachado: Bool = estado == EnumInt(gamePSMLocomotionStates.Crouch)
      || estado == EnumInt(gamePSMLocomotionStates.CrouchSprint)
      || estado == EnumInt(gamePSMLocomotionStates.CrouchDodge);
    let paso: Float = Vector4.Length2D(this.jugador.GetVelocity());
    let castigo: Float = paso < 0.6 ? 0.0 : (paso < 2.0 ? 0.15 : 0.3);
    return (agachado ? 0.8 : 1.0) * (1.0 + castigo * this.ajustes.perfil.ayuda.mueve);
  }
}
