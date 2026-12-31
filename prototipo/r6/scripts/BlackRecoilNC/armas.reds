// Black Recoil - Night City. Copyright (C) 2026 AXC000001
// SPDX-License-Identifier: GPL-3.0-only

// Black Recoil Night City - CULATAZO: lo propio de cada arma, encima de la fila de su clase (perfil.reds).
//
//   patada    la del juego con el arma de serie, en grados. Solo sirve para comparar: una icónica, un perk o un
//             accesorio que la cambien se siguen notando en la misma proporción
//   calibre   con cuánta fuerza pega, en veces la típica de su clase: mira y cámara
//   vuelve    lo que tarda la mira en volver. Más de 1, arma pesada o mal agarrada
//   trepa     cuánto crece al tirar seguido. Menos de 1, se controla mejor
//
// La cadencia no va aquí: se lee del arma (Perfil.Cadencia). Calibre y manejo son criterio nuestro, a partir de la
// patada, el peso, el cargador y los perdigones que les da el juego; el juego no dice qué cartucho usa cada una.
// La familia se reconoce por su sonido, que las icónicas comparten. Un arma que no esté aquí (de otro mod) se queda
// con la fila de su clase. Ver pruebas/armas.py.
module BlackRecoilNC

public abstract class Armas {
  public static func Afinar(arma: ref<WeaponObject>, p: ref<Perfil>) -> Void {
    switch arma.GetWeaponRecord().AudioName() {
      //                                          patada calibre vuelve trepa
      // Pistolas
      case n"wea_set_liberty_dex":
      case n"wea_set_liberty":             p.Propia(1.800, 1.00, 1.00, 1.00); break;     // la pistola típica
      case n"wea_set_unity_dex":
      case n"wea_set_unity":               p.Propia(2.200, 1.20, 1.00, 1.00); break;
      case n"wea_set_nue":                 p.Propia(2.660, 1.45, 1.00, 1.00); break;
      case n"wea_set_silverhand":          p.Propia(1.900, 1.50, 1.15, 1.00); break;     // la de Johnny: el calibre más grande en una pistola
      case n"wea_set_omaha":               p.Propia(2.560, 1.40, 1.05, 1.00); break;     // Tech, varios perdigones
      case n"wea_set_lexington":           p.Propia(0.900, 0.70, 0.95, 1.00); break;     // calibre chico en automático
      case n"wea_set_toygun":              p.Propia(0.900, 0.50, 0.80, 0.80); break;     // de juguete
      case n"wea_set_kenshin_chaos":
      case n"wea_set_kenshin":             p.Propia(0.700, 0.80, 0.95, 0.95); break;     // Tech, ráfagas de 2
      case n"wea_set_ticon_reed":
      case n"wea_set_ticon":               p.Propia(1.100, 0.75, 0.90, 0.95); break;     // Tech, ráfagas de 3
      case n"wea_set_grit":                p.Propia(1.100, 0.75, 1.00, 0.95); break;     // Tech, cargador de 30
      case n"wea_set_yukimura_preset":
      case n"wea_set_yukimura":            p.Propia(0.700, 0.65, 0.90, 0.85); break;     // inteligente
      case n"wea_set_chao_voodoo":
      case n"wea_set_chao":                p.Propia(0.440, 0.60, 0.90, 0.85); break;     // inteligente, ráfagas de 3
      case n"wea_set_kappa":               p.Propia(0.240, 0.50, 0.85, 0.80); break;     // inteligente, la más chica
      case n"wea_set_slaught":             p.Propia(1.300, 0.60, 1.00, 1.30); break;     // de plástico: calibre chico y mal agarre
      // Revólveres
      case n"wea_set_nova_suppressor":
      case n"wea_set_nova":                p.Propia(3.200, 0.95, 1.00, 1.00); break;
      case n"wea_set_overture":            p.Propia(3.500, 1.10, 1.00, 1.00); break;
      case n"wea_set_metel":               p.Propia(3.875, 1.20, 1.10, 1.00); break;
      case n"wea_set_quasar":              p.Propia(1.500, 0.65, 0.95, 0.90); break;     // Tech, 16 tiros seguidos
      case n"wea_set_burya":               p.Propia(9.576, 1.60, 1.25, 1.00); break;     // Tech, un cañón de mano
      // Subfusiles
      case n"wea_set_saratoga":            p.Propia(0.500, 0.80, 0.95, 1.00); break;
      case n"wea_set_guillotine":          p.Propia(0.650, 1.00, 1.00, 1.00); break;     // el subfusil típico
      case n"wea_set_pulsar":              p.Propia(0.850, 1.25, 1.00, 1.05); break;
      case n"wea_set_senkoh_prototype":
      case n"wea_set_senkoh":              p.Propia(0.800, 1.15, 1.00, 1.00); break;     // Tech, ráfagas de 3
      case n"wea_set_dian":                p.Propia(0.240, 0.60, 0.90, 0.85); break;     // inteligente
      case n"wea_set_shingen":             p.Propia(0.280, 0.60, 0.90, 0.85); break;     // inteligente, ráfagas de 3
      case n"wea_set_warden_suppressor":
      case n"wea_set_warden":              p.Propia(0.500, 0.85, 1.05, 0.90); break;     // inteligente, 4 balas por tiro; en el juego casi todas patean 0
      case n"wea_set_borg4a":              p.Propia(1.862, 1.60, 1.25, 0.85); break;     // casi una escopeta: 6 perdigones, muy pesado
      // Fusiles
      case n"wea_set_ajax":                p.Propia(0.900, 1.00, 1.00, 1.00); break;     // el fusil típico
      case n"wea_set_copperhead":          p.Propia(0.900, 1.00, 1.00, 1.00); break;
      case n"wea_set_masamune":            p.Propia(0.850, 0.95, 0.95, 0.90); break;     // ráfagas de 3, bien balanceado
      case n"wea_set_umbra":               p.Propia(1.050, 1.10, 0.95, 1.10); break;     // ligero y rápido: trepa más
      case n"wea_set_kyubi":               p.Propia(1.400, 1.50, 1.10, 1.00); break;     // tiro a tiro, bala más grande
      case n"wea_set_sidewinder":          p.Propia(0.560, 0.70, 0.90, 0.85); break;     // inteligente
      case n"wea_set_hercules":            p.Propia(0.875, 1.00, 1.25, 0.80); break;     // pesado: vuelve lento pero trepa menos
      // Fusiles de precisión
      case n"wea_set_achilles":            p.Propia(2.000, 0.95, 0.95, 0.95); break;     // Tech, 5 proyectiles
      case n"wea_set_sor22":               p.Propia(4.375, 1.25, 1.00, 1.00); break;
      case n"wea_set_kolac":               p.Propia(5.054, 1.45, 1.25, 1.00); break;     // la más pesada y potente de las tres
      // Francotiradores
      case n"wea_set_grad_panam":
      case n"wea_set_grad":                p.Propia(6.400, 1.20, 1.30, 1.00); break;     // antimaterial, de cerrojo: el más potente
      case n"wea_set_rasetsu":             p.Propia(11.970, 1.15, 1.25, 1.00); break;    // Tech
      case n"wea_set_nekomata":            p.Propia(9.576, 1.30, 1.15, 1.00); break;     // Tech; tira el doble de rápido que los otros dos
      case n"wea_set_osprey":              p.Propia(2.660, 0.85, 1.20, 0.85); break;     // suelto desde la cadera, ráfagas de 3 apuntando
      case n"wea_set_ashura":              p.Propia(1.000, 0.75, 1.00, 1.00); break;     // inteligente, un tiro
      // Escopetas
      case n"wea_set_carnage":             p.Propia(10.500, 1.10, 1.30, 1.00); break;    // la más bestia
      case n"wea_set_tactician":           p.Propia(12.000, 1.15, 1.15, 1.00); break;
      case n"wea_set_testera":             p.Propia(13.832, 1.35, 1.15, 1.00); break;    // dos cañones
      case n"wea_set_satara":              p.Propia(12.768, 1.25, 1.20, 1.00); break;    // Tech, dos cañones
      case n"wea_set_igla":                p.Propia(10.000, 1.00, 1.00, 1.00); break;    // dos cañones cortos
      case n"wea_set_palica":              p.Propia(7.000, 0.90, 1.00, 1.00); break;     // inteligente, dos cañones
      case n"wea_set_pozhar":              p.Propia(5.400, 0.80, 1.05, 0.90); break;     // automática
      case n"wea_set_crusher":             p.Propia(5.600, 0.75, 0.95, 0.90); break;     // automática y compacta
      case n"wea_set_zhuo":                p.Propia(4.200, 0.75, 1.10, 0.90); break;     // inteligente, muy pesada
      // Ametralladoras
      case n"wea_set_defender":            p.Propia(0.599, 1.10, 1.25, 0.85); break;     // cadencia alta, muy pesada
      case n"wea_set_ma70":                p.Propia(0.798, 1.45, 1.30, 0.90); break;     // más lenta y de bala más grande
      default: break;
    };
  }
}
