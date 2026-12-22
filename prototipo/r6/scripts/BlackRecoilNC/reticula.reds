// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - la retícula se abre con el culatazo.
//
// El juego la abre según la dispersión, que con las balas rectas siempre es 0. Aquí se le pasa la
// patada de cada bala por la misma función. Es solo dibujo: las balas no leen nada de esto.
module BlackRecoilNC

public class Reticula extends DelayCallback {
  public let ajustes: wref<Ajustes>;
  public let control: wref<gameuiCrosshairBaseGameController>;   // la que está en pantalla
  private let jugador: wref<PlayerPuppet>;
  private let meta: Float;       // grados
  private let abierta: Float;
  private let activa: Bool;
  private let reloj: Float;
  private let cola: Float;

  // Se llama antes de preparar la siguiente bala: la patada del arma aún es la de esta
  public func Disparo(jugador: ref<PlayerPuppet>, patada: Float) -> Void {
    if this.ajustes.opciones.reticula <= 0.0 || !this.ajustes.Rectas() {
      return;                    // sin balas rectas, el juego ya la mueve
    };
    this.jugador = jugador;
    this.meta = ClampF(patada, this.meta, 6.0);
    this.cola = 0.0;
    let ahora: Float = this.Ahora();
    if !this.activa || ahora - this.reloj > 0.5 {   // si el aviso se perdió, se vuelve a pedir
      this.activa = true;
      this.reloj = ahora;
      this.Pedir();
    };
  }

  public func Call() -> Void {
    if !IsDefined(this.jugador) || !IsDefined(this.ajustes) {
      this.activa = false;
      return;
    };
    let ahora: Float = this.Ahora();
    let dt: Float = ClampF(ahora - this.reloj, 0.0, 0.1);
    this.reloj = ahora;
    // Abre en unos 0.05 s, como sube la patada, y cierra al ritmo de RoN (9 por segundo)
    this.abierta += (this.meta - this.abierta) * (1.0 - ExpF(-40.0 * dt));
    this.meta *= ExpF(-9.0 * dt);
    if this.abierta < 0.01 || !this.ajustes.Rectas() {
      this.abierta = 0.0;
      this.meta = 0.0;
      this.cola += dt;
    };
    this.Dibujar();
    // Medio segundo más en cero: al dejar de apuntar, el juego anima la retícula hacia el último
    // tamaño que vio y podría quedarse abierta
    if this.cola < 0.5 {
      this.Pedir();
    } else {
      this.activa = false;
    };
  }

  private func Dibujar() -> Void {
    let camara: ref<FPPCameraComponent> = this.jugador.GetFPPCameraComponent();
    if !IsDefined(this.control) || !IsDefined(camara) || !this.ajustes.Rectas() {
      return;
    };
    // De grados a unidades de la interfaz (2160 de alto): la línea queda donde llega la patada
    let medio: Float = TanF(Deg2Rad(MaxF(camara.GetFOV(), 10.0)) * 0.5);
    let lado: Float = 1080.0 * TanF(Deg2Rad(this.abierta)) / medio * this.ajustes.opciones.reticula * 0.01;
    this.control.BrncAbrir(new Vector2(lado, lado));
  }

  private func Pedir() -> Void {
    GameInstance.GetDelaySystem(this.jugador.GetGame()).DelayCallback(this, 0.001, false);
  }

  private func Ahora() -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(this.jugador.GetGame()));
  }
}

@addMethod(gameuiCrosshairBaseGameController)
public func BrncAbrir(apertura: Vector2) -> Void {
  this.OnBulletSpreadChanged(apertura);
}

@wrapMethod(gameuiCrosshairBaseGameController)
protected cb func OnPreIntro() -> Bool {
  wrappedMethod();
  let ajustes: ref<Ajustes> = Ajustes.Dame(this.GetGame());
  if IsDefined(ajustes) {
    ajustes.reticula.control = this;
  };
}

@wrapMethod(gameuiCrosshairBaseGameController)
protected cb func OnPreOutro() -> Bool {
  wrappedMethod();
  let ajustes: ref<Ajustes> = Ajustes.Dame(this.GetGame());
  // La siguiente arma puede haber entrado antes de que salga esta
  if IsDefined(ajustes) && ajustes.reticula.control == this {
    ajustes.reticula.control = null;
  };
}
