// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - prototipo A4: ladeo y empuje de FOV por disparo.
//
// Solo es visual: el ladeo gira sobre el eje de la vista y el empuje cierra un poco el FOV, así
// que la mira no sale del centro. Corre por cuadro únicamente mientras dura el golpe (~0.13 s).
module BlackRecoilNC

public class Sacudida extends DelayCallback {
  private let jugador: wref<PlayerPuppet>;
  private let activa: Bool;
  private let inicio: Float;
  private let duracion: Float;
  private let pico: Float = 0.5;    // en qué parte del golpe llega a lo más alto
  private let lado: Float;
  private let ladeo: Float;         // golpe en curso
  private let empuje: Float;
  private let ladeoPrevio: Float;   // lo que quedaba del golpe anterior al empezar este
  private let empujePrevio: Float;
  private let ladeoPuesto: Float;   // nuestra parte de lo que tiene la cámara
  private let empujePuesto: Float;
  private let giroEscrito: Quaternion;
  private let giroLeido: Quaternion;
  private let giroLimpio: Quaternion;     // la cámara sin lo nuestro
  private let fovBase: Float;       // el FOV del jugador: a este se vuelve siempre
  private let fovEscrito: Float;    // lo último que se le pidió al juego
  private let fovLeido: Float;
  private let fovReloj: Float;
  private let fovOpcion: Float;     // el FOV elegido en opciones la última vez que se miró
  private let fovUltimo: Float;     // cuándo se escribió por última vez
  private let fovListo: Bool;       // ya se comprobó la base en este golpe
  private let ultimo: Float;        // última vez que se pidió el siguiente cuadro

  public static func Disparo(jugador: ref<PlayerPuppet>, arma: ref<WeaponObject>) -> Void {
    if !IsDefined(jugador) || !IsDefined(arma) {
      return;
    };
    let game: GameInstance = jugador.GetGame();
    let ajustes: ref<Ajustes> = Ajustes.Dame(game);
    if !IsDefined(ajustes) || !ajustes.Lleva(arma) {
      return;
    };
    if !IsDefined(jugador.brncSacudida) {
      jugador.brncSacudida = new Sacudida();
      jugador.brncSacudida.jugador = jugador;
      jugador.brncSacudida.lado = 1.0;
    };
    ajustes.reticula.Disparo(jugador, ajustes.mano.Stat(gamedataStatType.RecoilKickMax));
    jugador.brncSacudida.Empezar(ajustes);
  }

  private func Empezar(ajustes: ref<Ajustes>) -> Void {
    this.lado = -this.lado;
    this.ladeo = ajustes.valores.ladeo * ajustes.perfil.ladeo * this.lado;
    this.empuje = ajustes.valores.empuje * ajustes.perfil.empuje;
    this.ladeoPrevio = this.ladeoPuesto;
    this.empujePrevio = this.empujePuesto;
    this.inicio = this.Ahora();
    // En automático, lo que tarda la siguiente bala: llega al centro justo cuando empieza la otra
    this.duracion = ClampF(ajustes.perfil.ciclo, 0.06, ajustes.perfil.golpe);
    this.pico = ajustes.perfil.pico;
    // Si el aviso se perdió (carga, viaje), se vuelve a pedir en el próximo disparo
    if !this.activa || this.Ahora() - this.ultimo > 0.5 {
      this.activa = true;
      this.Pedir();
    };
  }

  private func Ahora() -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(this.jugador.GetGame()));
  }

  // DelayCallbackNextFrame no responde en el juego; una espera mínima sí
  private func Pedir() -> Void {
    this.ultimo = this.Ahora();
    GameInstance.GetDelaySystem(this.jugador.GetGame()).DelayCallback(this, 0.001, false);
  }

  public func Call() -> Void {
    if !IsDefined(this.jugador) {
      return;
    };
    let p: Float = this.Avance();
    this.Poner(this.Mezcla(this.ladeoPrevio, this.ladeo, p),
               this.Mezcla(this.empujePrevio, this.empuje, p));
    if p < 1.0 || this.fovEscrito != this.fovBase {
      this.Pedir();
    } else {
      this.activa = false;
    };
  }

  // Qué parte del golpe ya pasó, de 0 a 1
  private func Avance() -> Float {
    return ClampF((this.Ahora() - this.inicio) / this.duracion, 0.0, 1.0);
  }

  // Lo que quedaba del golpe anterior se apaga mientras el nuevo sube
  // y vuelve. Con el pico a la mitad es una onda pareja; antes de la mitad, un golpe seco.
  private func Mezcla(previo: Float, golpe: Float, p: Float) -> Float {
    if p >= 1.0 {
      return 0.0;
    };
    let onda: Float = p < this.pico
      ? SinF(Pi() * 0.5 * p / this.pico)
      : CosF(Pi() * 0.5 * (p - this.pico) / (1.0 - this.pico));
    return previo * (1.0 - p) + golpe * onda;
  }

  // Con sus sacudidas prendidas, Shift reescribe la cámara entera en cada cuadro y borraba el
  // ladeo. El estado de stamina corre después de Shift y antes de dibujar (medido en el juego), así
  // que ahí se vuelve a poner. Repetir no acumula (ver PonerLadeo).
  public func Repasar() -> Void {
    if this.ladeoPuesto == 0.0 || !IsDefined(this.jugador) {
      return;
    };
    let camara: ref<FPPCameraComponent> = this.jugador.GetFPPCameraComponent();
    if IsDefined(camara) {
      this.PonerLadeo(camara, this.Mezcla(this.ladeoPrevio, this.ladeo, this.Avance()), 1);
    };
  }

  // Suma lo nuestro a la cámara limpia. Si sigue como la dejamos (o se lee lo mismo que la vez
  // pasada), la limpia es la que ya se sabía; si no, alguien (el juego, Shift) la reescribió y lo
  // leído ya viene limpio.
  private func PonerLadeo(camara: ref<FPPCameraComponent>, ladeo: Float, lugar: Int32) -> Void {
    let ajustes: ref<Ajustes> = Ajustes.Dame(this.jugador.GetGame());
    let giro: Quaternion = camara.GetLocalOrientation();
    if !Sacudida.Iguales(giro, this.giroEscrito) {
      if this.ladeoPuesto != 0.0 && IsDefined(ajustes) {
        ajustes.Reescrito(lugar);
      };
      if !Sacudida.Iguales(giro, this.giroLeido) {
        this.giroLimpio = giro;
      };
    };
    this.giroLeido = giro;
    this.giroEscrito = this.giroLimpio * Sacudida.Giro(ladeo);
    camara.SetLocalOrientation(this.giroEscrito);
    this.ladeoPuesto = ladeo;
    if IsDefined(ajustes) {
      ajustes.ladeoAhora = ladeo;
    };
  }

  private func Poner(ladeo: Float, empuje: Float) -> Void {
    let camara: ref<FPPCameraComponent> = this.jugador.GetFPPCameraComponent();
    if !IsDefined(camara) {
      return;
    };
    if ladeo != 0.0 || this.ladeoPuesto != 0.0 {
      this.PonerLadeo(camara, ladeo, 2);
    };
    this.PonerFov(camara, empuje);
    this.empujePuesto = empuje;
    let ajustes: ref<Ajustes> = Ajustes.Dame(this.jugador.GetGame());
    if IsDefined(ajustes) {
      ajustes.empujeAhora = this.empujePuesto;
    };
  }

  // El juego no aplica el FOV de golpe: en cada cuadro se acerca al valor pedido (medido: 2 por
  // segundo), y GetFOV da el valor a medio camino. Por eso:
  //   - la base se guarda aparte y nunca se toma de una lectura a medias (se acumularía);
  //   - para que el golpe se vea a tiempo se pide de más, lo justo para llegar en este cuadro.
  private func PonerFov(camara: ref<FPPCameraComponent>, empuje: Float) -> Void {
    if this.empuje == 0.0 && this.empujePrevio == 0.0 && this.fovEscrito == this.fovBase {
      return;
    };
    // Reloj real: con el tiempo ralentizado, uno más corto haría pedir demasiado
    let ahora: Float = EngineTime.ToFloat(GameInstance.GetEngineTime(this.jugador.GetGame()));
    let dt: Float = ahora - this.fovReloj;
    let actual: Float = camara.GetFOV();
    if actual <= 1.0 || dt <= 0.0 {
      return;
    };
    let antes: Float = this.fovLeido;
    this.fovLeido = actual;
    this.fovReloj = ahora;
    if dt > 0.25 {                  // primer cuadro del golpe, o vuelta de un menú: solo mirar
      this.fovListo = false;
      return;
    };
    let avance: Float = 2.0 * dt / (1.0 + dt);   // parte del camino que recorre en un cuadro
    if !this.fovListo {
      let quieta: Bool = AbsF(actual - antes) < 0.0002;
      let opcion: Float = this.OpcionFov();
      if opcion != this.fovOpcion {
        this.fovOpcion = opcion;    // el jugador cambió su FOV: olvidar la base y aprenderla otra vez
        this.fovBase = 0.0;
        this.fovEscrito = 0.0;
      };
      if this.fovBase <= 1.0 {
        if !quieta {
          return;                   // va camino al valor nuevo; no tocar
        };
        this.fovBase = actual;
        this.fovEscrito = actual;
      } else {
        // Otro mod puso un valor distinto y ahí se quedó. Los 3 s descartan nuestra propia vuelta.
        if quieta && ahora - this.fovUltimo > 3.0
            && AbsF(actual - this.fovBase) > 0.05 && AbsF(actual - this.fovEscrito) > 0.05 {
          this.fovBase = actual;
          this.fovEscrito = actual;
        };
      };
      this.fovListo = true;
    };
    if empuje == 0.0 {
      this.fovEscrito = this.fovBase;
      this.fovListo = false;
    } else {
      let margen: Float = this.pico < 0.5 ? 0.45 : 0.25;   // el golpe seco sube en pocos cuadros
      let deseado: Float = this.fovBase * (1.0 - empuje * 0.01);
      this.fovEscrito = ClampF(actual + 0.8 * (deseado - actual) / avance,
                               this.fovBase * (1.0 - margen), this.fovBase * (1.0 + margen));
    };
    camara.SetFOV(this.fovEscrito);
    this.fovUltimo = ahora;
  }

  private func OpcionFov() -> Float {
    let v: ref<ConfigVar> = GameInstance.GetSettingsSystem(this.jugador.GetGame())
      .GetVar(n"/graphics/basic", n"FieldOfView");
    let f: ref<ConfigVarFloat> = v as ConfigVarFloat;
    if IsDefined(f) {
      return f.GetValue();
    };
    let e: ref<ConfigVarInt> = v as ConfigVarInt;
    return IsDefined(e) ? Cast<Float>(e.GetValue()) : 0.0;
  }

  private static func Giro(grados: Float) -> Quaternion {
    let e: EulerAngles;
    e.Roll = grados;
    return EulerAngles.ToQuat(e);
  }

  private static func Iguales(a: Quaternion, b: Quaternion) -> Bool {
    return AbsF(a.i - b.i) + AbsF(a.j - b.j) + AbsF(a.k - b.k) + AbsF(a.r - b.r) < 0.0002;
  }
}

@addField(PlayerPuppet)
let brncSacudida: ref<Sacudida>;

// Corre en cada cuadro, con cualquier arma y postura. Reflex y Shift no lo tocan.
@wrapMethod(StaminaTransition)
protected func OnUpdate(timeDelta: Float, stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(timeDelta, stateContext, scriptInterface);
  let jugador: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if !IsDefined(jugador) {
    return;
  };
  if IsDefined(jugador.brncSacudida) {
    jugador.brncSacudida.Repasar();
  };
  let ajustes: ref<Ajustes> = Ajustes.Dame(jugador.GetGame());
  if IsDefined(ajustes) {
    ajustes.Atender();
    ajustes.calor.Vigilar();
  };
}
