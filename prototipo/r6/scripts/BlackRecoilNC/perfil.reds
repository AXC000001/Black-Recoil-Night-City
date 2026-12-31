// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: la tabla de cada clase de arma. Lo propio de cada una está en armas.reds.
//
// Son los números de RoN Black Recoil (config.lua, nivel 1), en grados. Edgerunner al 100% es ese nivel. La
// patada sigue saliendo de la del juego, con su cansancio, perks y accesorios: un arma que en el juego patea
// 'referencia' se comporta justo como en RoN, y las demás en proporción, sin pasar de 0.5 a 1.6 veces.
//
// Lo que no está en RoN: el PESO del tiro suelto. Las semiautomáticas y las de poca cadencia no tienen ráfaga que
// las haga crecer, así que cada tiro pega más mientras más lenta es el arma ('suelto'), y la cámara lo acompaña
// según su potencia. A las automáticas no les cambia nada. Ver pruebas/peso.py.
module BlackRecoilNC

public class Perfil {
  public let nombre: String;
  private let referencia: Float;        // patada en el juego del arma típica de su clase, en grados
  private let minimo: Float;            // distancia de la primera bala
  private let apuntar: Float;           // con el calor al máximo, apuntando
  private let cadera: Float;            // lo mismo desde la cadera
  private let calorMira: Float;         // lo que calienta cada bala apuntando
  private let calor: Float;             // desde la cadera
  public let enfria: Float;             // por segundo
  private let ladeoTipo: Float = 1.0;   // los de su clase, respecto al fusil
  private let empujeTipo: Float = 1.0;
  public let ladeo: Float = 1.0;        // con la potencia y la cadencia de esta arma
  public let empuje: Float = 1.0;
  private let potencia: Float = 1.0;    // respecto al arma típica de su clase, de 0.7 a 1.4
  private let trepa: Float = 1.0;       // cuánto crece al tirar seguido, respecto a su clase
  private let tipica: Float;            // la referencia antes de medir el arma
  private let serie: Float;             // la patada del arma de serie, si está en armas.reds
  private let calibre: Float = 1.0;     // y con cuánta fuerza pega, respecto a su clase
  private let tipo: gamedataItemType;
  public let ayuda: ref<Ayuda>;         // la del cromo de V
  private let arma: wref<WeaponObject>;
  private let suelto: Float;            // cuánto más pega un tiro suelto, en veces 'minimo'
  private let lento: Float;             // 0 en las automáticas, 1 con medio segundo entre tiros, 1.75 como mucho
  public let golpe: Float = 0.2;        // lo que dura la sacudida de cámara, en segundos
  public let pico: Float = 0.5;         // en qué parte de ese tiempo llega a lo más alto
  public let rectas: Bool;              // si se le puede quitar la dispersión
  public let pareja: Float = 1.0;       // cuánto le falta a la patada mínima para igualar a la máxima
  private let gatillo: gamedataTriggerMode;
  public let ciclo: Float;              // segundos entre balas
  public let subida: Float;             // lo que tarda la patada en llegar arriba
  public let vuelta: Float = 0.3;       // lo que tarda en volver, con el desvío a la mitad

  // null: arma que el mod no toca (cuerpo a cuerpo, ametralladora pesada, lanzagranadas, vehículos)
  // Sin su potencia, que la pone Medir
  public static func De(arma: ref<WeaponObject>, mano: ref<EnMano>) -> ref<Perfil> {
    let p: ref<Perfil> = new Perfil();
    p.ayuda = new Ayuda();
    p.tipo = WeaponObject.GetWeaponType(arma.GetItemID());
    //                              referencia minimo apuntar cadera     calor: mira cadera enfría      ladeo empuje  tiro suelto
    switch p.tipo {
      case gamedataItemType.Wea_Handgun:
        p.Curva("Pistola", 1.8, 0.90, 2.35, 3.80);              p.Calienta(0.24, 0.34, 0.42); p.Camara(1.4, 1.25); p.Suelto(1.1);
        break;
      case gamedataItemType.Wea_Revolver:
        p.Curva("Revolver", 3.3, 1.40, 2.60, 4.00);             p.Calienta(0.30, 0.40, 0.30); p.Camara(1.85, 1.4); p.Suelto(1.2);
        break;
      case gamedataItemType.Wea_SubmachineGun:
        p.Curva("Subfusil", 0.65, 0.65, 2.05, 4.10);            p.Calienta(0.12, 0.24, 0.37); p.Camara(0.7, 1.0);  p.Suelto(0.7);
        break;
      case gamedataItemType.Wea_AssaultRifle:
      case gamedataItemType.Wea_Rifle:
        p.Curva("Fusil", 0.9, 0.60, 2.00, 4.50);                p.Calienta(0.12, 0.25, 0.35); p.Camara(1.0, 1.0);  p.Suelto(1.2);
        break;
      case gamedataItemType.Wea_Shotgun:
      case gamedataItemType.Wea_ShotgunDual:
        p.Curva("Escopeta", 10.0, 1.60, 2.80, 4.50);            p.Calienta(0.30, 0.40, 0.20); p.Camara(2.1, 1.7);  p.Suelto(1.6);
        break;
      // Las tres siguientes no existen en RoN: siguen a la más parecida
      case gamedataItemType.Wea_LightMachineGun:                // fusil que tarda más en calentarse y enfriarse
        p.Curva("Ametralladora", 0.55, 0.65, 2.10, 4.60);       p.Calienta(0.09, 0.18, 0.25); p.Camara(0.85, 1.0); p.Suelto(0.7);
        break;
      case gamedataItemType.Wea_PrecisionRifle:                 // entre pistola y revólver
        p.Curva("Fusil de precision", 3.5, 1.20, 2.40, 3.90);   p.Calienta(0.24, 0.34, 0.35); p.Camara(1.5, 1.4);  p.Suelto(1.2);
        break;
      case gamedataItemType.Wea_SniperRifle:                    // como una escopeta, algo más
        p.Curva("Francotirador", 7.0, 1.80, 3.00, 4.60);        p.Calienta(0.30, 0.40, 0.20); p.Camara(1.8, 1.6);  p.Suelto(1.2);
        break;
      default:
        return null;
    };
    p.arma = arma;
    Armas.Afinar(arma, p);
    // Varios perdigones: la dispersión es su abanico. Inteligentes: es como salen sus balas guiadas
    p.rectas = mano.Stat(gamedataStatType.ProjectilesPerShot) < 1.5
      && NotEquals(RPGManager.GetWeaponEvolution(arma.GetItemID()), gamedataWeaponEvolution.Smart);
    // La Warden no patea nada en el juego, y aquí solo se multiplica: se le suma la de armas.reds
    if p.serie > 0.0 && mano.Stat(gamedataStatType.RecoilKickMax) <= 0.0 {
      mano.Poner(gamedataStatType.RecoilKickMin, gameStatModifierType.Additive, p.serie);
      mano.Poner(gamedataStatType.RecoilKickMax, gameStatModifierType.Additive, p.serie);
    };
    let menor: Float = mano.Stat(gamedataStatType.RecoilKickMin);
    if menor > 0.0 {
      p.pareja = ClampF(mano.Stat(gamedataStatType.RecoilKickMax) / menor, 1.0, 5.0);
    };
    p.tipica = p.referencia;
    p.Cadencia(mano);
    return p;
  }

  private func Curva(nombre: String, referencia: Float, minimo: Float, apuntar: Float, cadera: Float) -> Void {
    this.nombre = nombre;
    this.referencia = referencia;
    this.minimo = minimo;
    this.apuntar = apuntar;
    this.cadera = cadera;
  }

  // Lo llama armas.reds
  public func Propia(patada: Float, calibre: Float, vuelve: Float, trepa: Float) -> Void {
    this.serie = patada;
    this.calibre = calibre;
    this.referencia = patada / calibre;
    this.vuelta *= vuelve;
    this.trepa = trepa;
  }

  private func Calienta(mira: Float, cadera: Float, enfria: Float) -> Void {
    this.calorMira = mira;
    this.calor = cadera;
    this.enfria = enfria;
  }

  private func Camara(ladeo: Float, empuje: Float) -> Void {
    this.ladeoTipo = ladeo;
    this.empujeTipo = empuje;
  }

  private func Suelto(suelto: Float) -> Void {
    this.suelto = suelto;
  }

  // patada: la que el juego le da al arma, sin el cansancio; sacarla cansado no la hace más potente
  public func Medir(patada: Float) -> Void {
    if patada <= 0.0 {
      return;
    };
    let potencia: Float = patada / this.tipica;
    this.referencia = patada / ClampF(potencia, 0.5, 1.6);
    this.potencia = ClampF(potencia, 0.7, 1.4);
    this.Pesar();
  }

  // patada: la misma que en Medir, pero la de ahora
  public func Ayudar(jugador: ref<PlayerPuppet>, patada: Float) -> Void {
    this.ayuda.Leer(jugador, this.tipo, this.calibre, this.serie > 0.0 ? patada / this.serie : 1.0);
  }

  // Recalcula los tiempos si el juego cambió la cadencia o el modo de disparo, y dice si lo hizo: la Hercules tira más
  // lento apuntando, la Osprey pasa de tiro suelto a ráfaga, y algunos perks aceleran el arma un rato
  public func Cadencia(mano: ref<EnMano>) -> Bool {
    let modo: gamedataTriggerMode = this.gatillo;
    let otro: Bool = false;
    if IsDefined(this.arma) {
      let puesto: wref<TriggerMode_Record> = this.arma.GetCurrentTriggerMode();
      let primero: gamedataTriggerMode = this.arma.GetWeaponRecord().PrimaryTriggerMode().Type();
      modo = IsDefined(puesto) ? puesto.Type() : primero;
      otro = this.arma.HasSecondaryTriggerMode() && NotEquals(modo, primero);
    };
    // Igual que el juego: cada modo tiene su propia ráfaga
    let ahora: Float = MaxF(0.04, otro
      ? Perfil.Rafaga(mano, gamedataStatType.NumShotsInBurstSecondary, gamedataStatType.CycleTime_BurstSecondary)
      : Perfil.Rafaga(mano, gamedataStatType.NumShotsInBurst, gamedataStatType.CycleTime_Burst));
    if this.ciclo > 0.0 && AbsF(ahora - this.ciclo) < 0.001 && Equals(modo, this.gatillo) {
      return false;
    };
    this.ciclo = ahora;
    this.gatillo = modo;
    this.Tiempos();
    this.Pesar();
    return true;
  }

  // La cámara crece con la potencia del arma, como en RoN, y con lo lento que tira. En los tiros sueltos llega
  // arriba en 0.07 s y vuelve más despacio: un golpe se siente fuerte si llega rápido, no si dura más.
  private func Pesar() -> Void {
    this.ladeo = MinF(this.ladeoTipo * this.potencia * (1.0 + 0.2 * this.lento), 2.7);
    this.empuje = MinF(this.empujeTipo * this.potencia * (1.0 + 0.5 * this.lento), 3.0);
    this.pico = 0.5;
    if this.lento > 0.5 {
      this.golpe = 0.2 + 0.15 * MinF(this.lento / 1.4, 1.0);
      this.pico = 0.07 / this.golpe;
    };
  }

  // La mira sube en 0.05 s y vuelve en 0.3, como en RoN; armas.reds alarga o acorta la vuelta según el peso. En las muy rápidas tiene que
  // haber subido antes de la siguiente bala.
  private func Tiempos() -> Void {
    this.subida = MinF(0.05, this.ciclo * 0.6);
    // En automático, la cámara llega al centro justo cuando sale la siguiente bala
    this.golpe = ClampF(this.ciclo, 0.06, 0.2);
    // Tiro a tiro manda el dedo: medido, unos 0.35 s entre tiros aunque el arma permita más
    let ritmo: Float = this.ciclo;
    if ritmo > 0.15 && (Equals(this.gatillo, gamedataTriggerMode.SemiAuto) || Equals(this.gatillo, gamedataTriggerMode.Charge)) {
      ritmo = MaxF(ritmo, 0.33);
    };
    this.lento = MinF(SqrtF(MaxF(ritmo - 0.14, 0.0) / 0.36), 1.75);
  }

  // Segundos entre balas; en ráfaga, los de dentro de la ráfaga
  private static func Rafaga(mano: ref<EnMano>, balas: gamedataStatType, ciclo: gamedataStatType) -> Float {
    let entre: Float = mano.Stat(gamedataStatType.CycleTime);
    let t: Float = mano.Stat(ciclo);
    return mano.Stat(balas) > 1.5 && t > 0.0 ? MinF(entre, t) : entre;
  }

  // Las armas muy rápidas calientan menos por bala, como en RoN
  public func PorBala(apuntando: Bool) -> Float {
    return (apuntando ? this.calorMira : this.calor) * ClampF(this.ciclo / 0.085, 0.6, 1.0);
  }

  // A qué distancia del centro llega la mira, en veces la patada del arma. En RoN el resorte de la cámara
  // solo alcanza el 62.5% del radio antes de empezar a volver.
  public func Distancia(apuntando: Bool, calor: Float) -> Float {
    let tope: Float = apuntando ? this.apuntar : this.cadera;
    let crece: Float = (tope - this.minimo) * calor * this.trepa * this.ayuda.trepa;
    return 0.625 * (this.minimo * (1.0 + this.suelto * this.lento) + crece) * this.ayuda.patada / this.referencia;
  }

  // Lo menos que puede tocar por suerte. En RoN, el 40% de la distancia; un tiro suelto así de flojo se
  // siente como un fallo, y ahí es el 70%.
  public func Suerte() -> Float {
    return 0.4 + 0.3 * MinF(this.lento, 1.0);
  }

  // desvio (0 a 100): cuánto se alarga la vuelta; a la mitad, la de RoN
  public func Vuelta(desvio: Float) -> Float {
    return this.vuelta * (0.5 + desvio * 0.01) * this.ayuda.vuelta;
  }

  // Lo que no cambia de una bala a otra: el recoil del juego queda como un empujón simple que vuelve al
  // centro, sin dibujos propios.
  public func Fijar(mano: ref<EnMano>, desvio: Float) -> Void {
    // Casi a cero: el juego vuelve a mirar la dirección en cada bala
    mano.Llevar(gamedataStatType.LinearDirectionUpdateMin, 0.01, 0.002);
    mano.Llevar(gamedataStatType.LinearDirectionUpdateMax, 0.02, 0.002);
    mano.Llevar(gamedataStatType.RecoilHoldDuration, 0.0, 0.001);
    mano.Llevar(gamedataStatType.RecoilTime, this.subida, 0.002);
    mano.Llevar(gamedataStatType.RecoilRecoveryTime, this.Vuelta(desvio), 0.002);
    let apagar: array<gamedataStatType> = [
      // Muchas armas de tiro a tiro patean 0.03-0.1 s después de la bala. Para entonces aquí ya está
      // preparada la siguiente, y el golpe salía con la dirección y la fuerza de esa.
      gamedataStatType.RecoilDelay,
      gamedataStatType.RecoilAngle,                  // el ruido ya va en la dirección
      gamedataStatType.RecoilUseDifferentStatsInADS, // apuntando, los mismos stats: la curva ya distingue
      gamedataStatType.RecoilDirPlanSequence, gamedataStatType.RecoilDirPlanCycleRandDir,
      gamedataStatType.RecoilDirPlanCycleRandRangeDir,
      gamedataStatType.RecoilEnableCycleX, gamedataStatType.RecoilEnableCycleY,
      gamedataStatType.RecoilEnableScaleX, gamedataStatType.RecoilEnableScaleY,
      gamedataStatType.RecoilDriftRandomRangeMin, gamedataStatType.RecoilDriftRandomRangeMax
    ];
    for stat in apagar {
      mano.Llevar(stat, 0.0, 0.001);
    };
    mano.Llevar(gamedataStatType.RecoilEnableLinearX, 1.0, 0.001);
    mano.Llevar(gamedataStatType.RecoilEnableLinearY, 1.0, 0.001);
  }
}
