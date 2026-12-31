// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: el golpe de cada bala, con la curva de RoN Black Recoil.
//
// En RoN cada bala lleva la mira a un punto nuevo alrededor de donde apuntas: ocho direcciones, con un poco
// de ruido, a una distancia que crece con el calor. Aquí el culatazo lo mueve el juego, que SUMA cada patada
// a lo que la mira aún no ha vuelto (medido). Por eso se le pide solo la diferencia: del punto donde estará
// la mira al punto nuevo. Sin eso, en ráfaga la mira se iba de paseo en vez de brincar alrededor del centro.
//
// Las distancias van en veces la patada propia del arma. Ver pruebas/curva.py.
module BlackRecoilNC

public class Golpe {
  public let fuerza: Float;          // lo que hay que pedirle al juego: por cuánto multiplicar la patada
  public let grados: Float;          // y hacia dónde. 0 es arriba y los positivos van a la IZQUIERDA

  private let dadoArriba: Float;     // la siguiente bala: dirección por suerte
  private let dadoIzquierda: Float;
  private let suerte: Float;         // y qué tan lejos, de 0 a 1
  public let picoArriba: Float;      // hasta dónde llegó la mira con la última
  public let picoIzquierda: Float;
  private let tiro: Float;           // cuándo salió
  private let ciclo: Float;
  private let subida: Float;
  private let vuelta: Float = 1.0;
  public let contado: Float;         // la parte de ese pico que se descontó en la siguiente

  // Arma nueva: la mira está en su sitio
  public func Vaciar() -> Void {
    this.picoArriba = 0.0;
    this.picoIzquierda = 0.0;
    this.contado = 0.0;
    this.tiro = -99.0;
    this.Sortear();
  }

  // Ocho direcciones con 8.6 grados de ruido
  private func Sortear() -> Void {
    let angulo: Float = Deg2Rad(Cast<Float>(RandRange(0, 8)) * 45.0 + RandRangeF(-8.6, 8.6));
    this.suerte = RandF();
    this.dadoArriba = CosF(angulo);
    this.dadoIzquierda = SinF(angulo);
  }

  // Salió la bala preparada
  public func Disparo(perfil: ref<Perfil>, desvio: Float, ahora: Float) -> Void {
    let queda: Float = this.Queda(ahora);
    let angulo: Float = Deg2Rad(this.grados);
    this.picoArriba = this.picoArriba * queda + CosF(angulo) * this.fuerza;
    this.picoIzquierda = this.picoIzquierda * queda + SinF(angulo) * this.fuerza;
    this.tiro = ahora;
    this.ciclo = perfil.ciclo;
    this.subida = perfil.subida;
    this.vuelta = perfil.Vuelta(desvio);
    this.Sortear();
  }

  // Deja en fuerza y grados lo que lleva la mira al punto sorteado. Con la peor suerte llega a esa parte de
  // la distancia; con la mejor, a toda
  public func Preparar(tope: Float, peor: Float, ahora: Float) -> Void {
    let distancia: Float = tope * (peor + (1.0 - peor) * this.suerte);
    this.contado = this.Queda(this.Proxima(ahora));
    let arriba: Float = this.dadoArriba * distancia - this.picoArriba * this.contado;
    let izquierda: Float = this.dadoIzquierda * distancia - this.picoIzquierda * this.contado;
    this.fuerza = MaxF(SqrtF(arriba * arriba + izquierda * izquierda), 0.01);
    this.grados = Rad2Deg(AtanF(izquierda, arriba));
  }

  // Lo antes que puede salir la siguiente bala
  public func Proxima(ahora: Float) -> Float {
    return MaxF(ahora, this.tiro + this.ciclo);
  }

  // Si no se siguió tirando, la mira ya volvió más de lo que se descontó
  public func Vencido(ahora: Float) -> Bool {
    if this.contado <= 0.0 {
      return false;
    };
    let queda: Float = this.Queda(this.Proxima(ahora));
    return queda <= 0.0 || this.contado - queda > 0.12;
  }

  // A qué distancia del centro quedó la mira con la última bala, en veces la patada del arma
  public func Lejos() -> Float {
    return SqrtF(this.picoArriba * this.picoArriba + this.picoIzquierda * this.picoIzquierda);
  }

  // Qué parte del último pico falta por volver. La curva está sacada de las grabaciones: casi recta al
  // principio y suave al llegar. Con cada bala la vuelta empieza otra vez desde donde esté la mira.
  private func Queda(cuando: Float) -> Float {
    let x: Float = (cuando - this.tiro - this.subida) / this.vuelta;
    if x <= 0.0 {
      return 1.0;
    };
    return x >= 0.95 ? 0.0 : (1.0 - x) * (1.0 - 1.1 * x * x);
  }
}
