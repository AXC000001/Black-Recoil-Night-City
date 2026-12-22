// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - cómo patea cada categoría de arma.
//
// Los números salen de la tabla de RoN. La patada sigue siendo la del juego (con su cansancio,
// perks y accesorios); 'escala' la acerca a la de RoN, tomando el Ajax como el fusil de referencia.
module BlackRecoilNC

public class Perfil {
  public let nombre: String;
  public let escala: Float = 1.0;       // multiplica la patada del juego desde la cadera
  public let escalaMira: Float = 1.0;   // lo mismo apuntando
  public let tope: Float = 2.0;         // cuánto crece con el calor al máximo, desde la cadera
  public let topeMira: Float = 1.3;
  public let calor: Float = 0.25;       // lo que calienta cada bala desde la cadera
  public let calorMira: Float = 0.12;
  public let enfria: Float = 0.35;      // por segundo
  public let ladeo: Float = 1.0;        // respecto al fusil
  public let empuje: Float = 1.0;
  public let golpe: Float = 0.2;        // lo más que dura la sacudida de cámara, en segundos
  public let pico: Float = 0.5;         // en qué parte de ese tiempo llega a lo más alto
  public let rectas: Bool = true;       // si se le puede quitar la dispersión
  public let ciclo: Float;              // segundos entre balas
  public let subida: Float;             // lo que tarda la patada en llegar arriba
  public let vuelta: Float;             // lo que tarda en volver

  // null: arma que el mod no toca (cuerpo a cuerpo, ametralladora pesada, lanzagranadas, vehículos)
  public static func De(arma: ref<WeaponObject>, mano: ref<EnMano>) -> ref<Perfil> {
    let p: ref<Perfil> = new Perfil();
    switch WeaponObject.GetWeaponType(arma.GetItemID()) {
      case gamedataItemType.Wea_Handgun:
        p.Patada("Pistola", 0.75, 0.75, 1.3, 1.1);
        p.Calienta(0.34, 0.24, 0.42);
        p.Camara(1.4, 1.25);
        break;
      case gamedataItemType.Wea_Revolver:
        p.Patada("Revolver", 0.65, 0.65, 1.2, 1.0);
        p.Calienta(0.40, 0.30, 0.30);
        p.Camara(1.85, 1.4);
        break;
      case gamedataItemType.Wea_SubmachineGun:
        p.Patada("Subfusil", 1.3, 1.3, 1.7, 1.25);
        p.Calienta(0.24, 0.12, 0.37);
        p.Camara(0.7, 1.0);
        break;
      case gamedataItemType.Wea_AssaultRifle:
      case gamedataItemType.Wea_Rifle:
        p.nombre = "Fusil";             // los valores de fábrica de esta clase
        break;
      case gamedataItemType.Wea_LightMachineGun:
        p.Patada("Ametralladora", 1.5, 1.5, 2.0, 1.4);
        p.Calienta(0.18, 0.09, 0.25);   // cargadores largos: tarda más en calentarse y en enfriarse
        p.Camara(0.85, 1.0);
        break;
      case gamedataItemType.Wea_PrecisionRifle:
        p.Patada("Fusil de precision", 0.7, 0.7, 1.4, 1.1);
        p.Calienta(0.34, 0.24, 0.35);
        p.Camara(1.3, 1.2);
        break;
      case gamedataItemType.Wea_SniperRifle:
        // En el juego, casi todos patean apuntando un 40% de lo que patean desde la cadera
        p.Patada("Francotirador", 0.6, 0.4, 1.15, 1.0);
        p.Calienta(0.40, 0.30, 0.20);
        p.Camara(1.7, 1.4);
        break;
      case gamedataItemType.Wea_Shotgun:
      case gamedataItemType.Wea_ShotgunDual:
        p.Patada("Escopeta", 0.35, 0.35, 1.15, 1.0);
        p.Calienta(0.40, 0.30, 0.20);
        p.Camara(2.0, 1.25);
        break;
      default:
        return null;
    };
    // Varios perdigones: la dispersión es su abanico. Inteligentes: es como salen sus balas guiadas
    p.rectas = mano.Stat(gamedataStatType.ProjectilesPerShot) < 1.5
      && NotEquals(RPGManager.GetWeaponEvolution(arma.GetItemID()), gamedataWeaponEvolution.Smart);
    p.Tiempos(mano);
    // Las escopetas pegan de golpe: arriba en 0.06 s y vuelven más despacio. Las lentas (Carnage,
    // Tactician) tienen tiempo de más. Alargarlas sin adelantar el pico las hacía sentir blandas.
    if Equals(p.nombre, "Escopeta") {
      p.pico = 0.3;
      if p.ciclo > 0.8 {
        p.Camara(2.6, 2.6);
        p.golpe = 0.35;
        p.pico = 0.2;
      };
    };
    return p;
  }

  private func Patada(nombre: String, escala: Float, escalaMira: Float, tope: Float, topeMira: Float) -> Void {
    this.nombre = nombre;
    this.escala = escala;
    this.escalaMira = escalaMira;
    this.tope = tope;
    this.topeMira = topeMira;
  }

  private func Calienta(calor: Float, calorMira: Float, enfria: Float) -> Void {
    this.calor = calor;
    this.calorMira = calorMira;
    this.enfria = enfria;
  }

  private func Camara(ladeo: Float, empuje: Float) -> Void {
    this.ladeo = ladeo;
    this.empuje = empuje;
  }

  // La patada sube y vuelve en proporción a la cadencia, como en el Ajax (0.05 s y 0.14 s con
  // 0.133 s entre balas). Con los tiempos del juego, en las rápidas los golpes se amontonarían.
  private func Tiempos(mano: ref<EnMano>) -> Void {
    this.ciclo = mano.Stat(gamedataStatType.CycleTime);
    this.Rafaga(mano, gamedataStatType.NumShotsInBurst, gamedataStatType.CycleTime_Burst);
    this.Rafaga(mano, gamedataStatType.NumShotsInBurstSecondary, gamedataStatType.CycleTime_BurstSecondary);
    this.ciclo = MaxF(this.ciclo, 0.04);
    this.subida = MinF(MaxF(mano.Stat(gamedataStatType.RecoilTime), 0.015), this.ciclo * 0.375);
    this.vuelta = ClampF(this.ciclo * 1.05, 0.07, 0.3);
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

  public func Escala(apuntando: Bool, calor: Float) -> Float {
    return apuntando
      ? this.escalaMira * (1.0 + (this.topeMira - 1.0) * calor)
      : this.escala * (1.0 + (this.tope - 1.0) * calor);
  }

  // Lo que no cambia de una bala a otra: el recoil del juego queda como un empujón simple que
  // vuelve al centro, sin dibujos propios. desvio = parte del camino de vuelta que se alarga.
  public func Base(mano: ref<EnMano>, desvio: Float) -> Void {
    // Casi a cero: el juego vuelve a mirar la dirección en cada bala
    mano.Llevar(gamedataStatType.LinearDirectionUpdateMin, 0.01, 0.002);
    mano.Llevar(gamedataStatType.LinearDirectionUpdateMax, 0.02, 0.002);
    mano.Llevar(gamedataStatType.RecoilHoldDuration, 0.0, 0.001);
    mano.Llevar(gamedataStatType.RecoilTime, this.subida, 0.002);
    mano.Llevar(gamedataStatType.RecoilRecoveryTime, this.vuelta * desvio, 0.002);
    let apagar: array<gamedataStatType> = [
      // Muchas armas de tiro a tiro patean 0.03-0.1 s después de la bala. Para entonces aquí ya está
      // sorteada la siguiente, y el golpe salía con la dirección y la fuerza de esa.
      gamedataStatType.RecoilDelay,
      gamedataStatType.RecoilAngle,                  // el ruido ya va en la dirección
      gamedataStatType.RecoilUseDifferentStatsInADS, // apuntando, los mismos stats: de eso va escalaMira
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
