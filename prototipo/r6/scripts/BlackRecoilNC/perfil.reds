// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: la tabla de cada tipo de arma.
//
// Son los números de RoN Black Recoil (config.lua, nivel 1), en grados. Edgerunner al 100% es ese nivel. La
// patada sigue saliendo de la del juego, con su cansancio, perks y accesorios: un arma que en el juego patea
// 'referencia' se comporta justo como en RoN, y las demás en proporción, sin pasar de 0.6 a 1.6 veces.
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
  private let potencia: Float = 1.0;    // respecto al arma típica de su clase, de 0.8 a 1.25
  private let suelto: Float;            // cuánto más pega un tiro suelto, en veces 'minimo'
  private let lento: Float;             // 0 en las automáticas, 1 con medio segundo entre tiros, 1.75 como mucho
  public let golpe: Float = 0.2;        // lo que dura la sacudida de cámara, en segundos
  public let pico: Float = 0.5;         // en qué parte de ese tiempo llega a lo más alto
  public let rectas: Bool;              // si se le puede quitar la dispersión
  public let pareja: Float = 1.0;       // cuánto le falta a la patada mínima para igualar a la máxima
  private let gatillo: gamedataTriggerMode;
  private let cadencia: Float;          // el CycleTime del juego con el que se calcularon los tiempos
  public let ciclo: Float;              // segundos entre balas
  public let subida: Float;             // lo que tarda la patada en llegar arriba
  public let vuelta: Float = 0.3;       // lo que tarda en volver, con el desvío a la mitad

  // null: arma que el mod no toca (cuerpo a cuerpo, ametralladora pesada, lanzagranadas, vehículos)
  // cansancio: por cuánto tiene multiplicada la patada ahora; sacar un arma cansado no la hace más potente
  public static func De(arma: ref<WeaponObject>, mano: ref<EnMano>, cansancio: Float) -> ref<Perfil> {
    let p: ref<Perfil> = new Perfil();
    //                              referencia minimo apuntar cadera     calor: mira cadera enfría      ladeo empuje  tiro suelto
    switch WeaponObject.GetWeaponType(arma.GetItemID()) {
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
    p.gatillo = arma.GetWeaponRecord().PrimaryTriggerMode().Type();
    // Varios perdigones: la dispersión es su abanico. Inteligentes: es como salen sus balas guiadas
    p.rectas = mano.Stat(gamedataStatType.ProjectilesPerShot) < 1.5
      && NotEquals(RPGManager.GetWeaponEvolution(arma.GetItemID()), gamedataWeaponEvolution.Smart);
    let menor: Float = mano.Stat(gamedataStatType.RecoilKickMin);
    if menor > 0.0 {
      let mayor: Float = mano.Stat(gamedataStatType.RecoilKickMax);
      p.pareja = ClampF(mayor / menor, 1.0, 5.0);
      mayor = mayor / (cansancio > 0.0 ? cansancio : 1.0);
      let potencia: Float = mayor / p.referencia;
      p.referencia = mayor / ClampF(potencia, 0.6, 1.6);
      p.potencia = ClampF(potencia, 0.8, 1.25);
    };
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

  // Recalcula los tiempos si el juego cambió la cadencia, y dice si lo hizo: la Hercules tira más lento apuntando,
  // y algunos perks aceleran el arma un rato
  public func Cadencia(mano: ref<EnMano>) -> Bool {
    let ahora: Float = mano.Stat(gamedataStatType.CycleTime);
    if this.ciclo > 0.0 && AbsF(ahora - this.cadencia) < 0.001 {
      return false;
    };
    this.cadencia = ahora;
    this.Tiempos(mano);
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

  // La mira sube en 0.05 s y vuelve en 0.3 en todas las armas, como en RoN. En las muy rápidas tiene que
  // haber subido antes de la siguiente bala.
  private func Tiempos(mano: ref<EnMano>) -> Void {
    this.ciclo = this.cadencia;
    this.Rafaga(mano, gamedataStatType.NumShotsInBurst, gamedataStatType.CycleTime_Burst);
    this.Rafaga(mano, gamedataStatType.NumShotsInBurstSecondary, gamedataStatType.CycleTime_BurstSecondary);
    this.ciclo = MaxF(this.ciclo, 0.04);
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

  private func Rafaga(mano: ref<EnMano>, balas: gamedataStatType, ciclo: gamedataStatType) -> Void {
    let t: Float = mano.Stat(ciclo);
    if mano.Stat(balas) > 1.5 && t > 0.0 {
      this.ciclo = MinF(this.ciclo, t);
    };
  }

  // Las armas muy rápidas calientan menos por bala, como en RoN
  public func PorBala(apuntando: Bool) -> Float {
    return (apuntando ? this.calorMira : this.calor) * ClampF(this.ciclo / 0.085, 0.6, 1.0);
  }

  // A qué distancia del centro llega la mira, en veces la patada del arma. En RoN el resorte de la cámara
  // solo alcanza el 62.5% del radio antes de empezar a volver.
  public func Distancia(apuntando: Bool, calor: Float) -> Float {
    let tope: Float = apuntando ? this.apuntar : this.cadera;
    return 0.625 * (this.minimo * (1.0 + this.suelto * this.lento) + (tope - this.minimo) * calor) / this.referencia;
  }

  // Lo menos que puede tocar por suerte. En RoN, el 40% de la distancia; un tiro suelto así de flojo se
  // siente como un fallo, y ahí es el 70%.
  public func Suerte() -> Float {
    return 0.4 + 0.3 * MinF(this.lento, 1.0);
  }

  // desvio (0 a 100): cuánto se alarga la vuelta; a la mitad, la de RoN
  public func Vuelta(desvio: Float) -> Float {
    return this.vuelta * (0.5 + desvio * 0.01);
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
