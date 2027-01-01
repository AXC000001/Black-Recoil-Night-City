// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City: Cromo - PIEZAS: qué cromo trae V y cuánto da cada pieza.
//
// Se reconocen por su familia (cyberwareType), que comparten todas las calidades y las icónicas; así lo hace también
// el juego. La calidad no cuenta. Los números son criterio nuestro: el juego no les da nada de esto.
module BlackRecoilNC.Cromo

public class Piezas {
  public let brazos: Float;           // qué parte de la patada quitan
  public let huesos: Float;           // de lo que trepa al tirar seguido
  public let articulaciones: Float;   // de lo que tarda la mira en volver
  public let piernas: Float;          // del castigo por tirar en movimiento, que corriendo es +30%

  // De cada parte cuenta la mejor; no se suman
  public static func De(puestas: array<CName>) -> ref<Piezas> {
    let p: ref<Piezas> = new Piezas();
    for pieza in puestas {
      switch pieza {
        case n"StrongArms": p.brazos = MaxF(p.brazos, 0.25); break;                 // gorila
        case n"MantisBlades": p.brazos = MaxF(p.brazos, 0.15); break;
        case n"ProjectileLauncher": p.brazos = MaxF(p.brazos, 0.15); break;
        case n"Johnny": p.brazos = MaxF(p.brazos, 0.15); break;
        case n"NanoWires": p.brazos = MaxF(p.brazos, 0.10); break;                  // monocable
        case n"TitaniumInfusedBones": p.huesos = 0.10; break;
        case n"BionicJoints": p.articulaciones = 0.10; break;
        case n"CatPaws": p.piernas = MaxF(p.piernas, 0.67); break;                  // Lynx Paws: corriendo, +10%
        case n"JenkinsTendons": p.piernas = MaxF(p.piernas, 0.50); break;           // +15%
        case n"IconicJenkinsTendons": p.piernas = MaxF(p.piernas, 0.50); break;     // Leeroy
        case n"BoostedTendons": p.piernas = MaxF(p.piernas, 0.33); break;           // los dos de salto, +20%
        case n"ReinforcedMuscles": p.piernas = MaxF(p.piernas, 0.33); break;
        default: break;
      };
    };
    return p;
  }

  // Lo que dicen las barras del menú, en %. Las piernas como mucho quitan todo el castigo
  public func Ajustar(brazos: Float, huesos: Float, articulaciones: Float, piernas: Float) -> Void {
    this.brazos *= brazos * 0.01;
    this.huesos *= huesos * 0.01;
    this.articulaciones *= articulaciones * 0.01;
    this.piernas = MinF(1.0, this.piernas * piernas * 0.01);
  }

  // Las familias de lo que V trae puesto. Johnny no usa el equipo de V: cuenta su brazo de plata
  public static func Puestas(jugador: ref<PlayerPuppet>) -> array<CName> {
    let puestas: array<CName>;
    if jugador.IsJohnnyReplacer() {
      ArrayPush(puestas, n"Johnny");
      return puestas;
    };
    let datos: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(jugador);
    if !IsDefined(datos) {
      return puestas;
    };
    let partes: array<gamedataEquipmentArea> = [
      gamedataEquipmentArea.ArmsCW, gamedataEquipmentArea.MusculoskeletalSystemCW, gamedataEquipmentArea.LegsCW
    ];
    for parte in partes {
      let i: Int32 = datos.GetNumberOfSlots(parte) - 1;
      while i >= 0 {
        let pieza: ItemID = datos.GetItemInEquipSlot(parte, i);
        if ItemID.IsValid(pieza) {
          ArrayPush(puestas, TweakDBInterface.GetCName(ItemID.GetTDBID(pieza) + t".cyberwareType", n"None"));
        };
        i -= 1;
      };
    };
    return puestas;
  }
}
