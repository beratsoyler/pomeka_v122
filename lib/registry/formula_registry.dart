import 'package:flutter/material.dart';

import '../models/category_meta.dart';
import '../models/formula_meta.dart';
import '../screens/calculators.dart';
import '../screens/formula_screen.dart';
import '../screens/unit_converter_screen.dart';
import '../screens/boyler_hesabi_tab.dart';
import '../theme/app_theme.dart';
import '../screens/modular_water_tank_tab.dart';
import '../screens/radiator_calculator.dart';
import '../screens/boiler_pipe_calculator.dart';
import '../screens/floor_heating_extended_tab.dart';
import '../screens/clean_water_expansion_tab.dart';
import '../screens/ventilation/davlumbaz_tab.dart';
import '../screens/ventilation/duct_section_tab.dart';
import '../screens/ventilation/heat_recovery_tab.dart';
import '../screens/heating/denge_kabi_screen.dart';
import '../screens/heating/genlesme_pompa_screen.dart';
import '../screens/heating/boru_capi_screen.dart';
import '../screens/heating/baca_capi_screen.dart';
import '../screens/heating/genlesme_secim_screen.dart';
import '../screens/heating/modulasyon_yerden_screen.dart';
import '../screens/heating/c_kollektor_screen.dart';
import '../screens/heating/rehau_malzeme_screen.dart';
import '../screens/ventilation/kanal_basinc_kaybi_screen.dart';
import '../screens/ventilation/wc_fan_screen.dart';
import '../screens/water/boyler_screen.dart';
import '../screens/water/hidrofor_screen.dart';
import '../screens/heating/fan_coil_screen.dart'; // NEW

class FormulaRegistry {
  static const String categoryWater = 'water_systems';
  static const String categoryHeating = 'heating';
  static const String categoryVentilation = 'ventilation';
  static const String categoryPumps = 'pump_calculations';
  static const String categoryUtilities = 'utilities';

  static const List<CategoryMeta> categories = [
    CategoryMeta(
      id: categoryWater,
      titleKey: 'cat_water_systems',
      icon: Icons.water_drop,
      sortOrder: 1,
    ),
    CategoryMeta(
      id: categoryHeating,
      titleKey: 'cat_heating',
      icon: Icons.thermostat,
      sortOrder: 2,
    ),
    CategoryMeta(
      id: categoryVentilation,
      titleKey: 'cat_ventilation',
      icon: Icons.air,
      sortOrder: 3,
    ),
    CategoryMeta(
      id: categoryPumps,
      titleKey: 'cat_pump_calculations',
      icon: Icons.water_drop_outlined,
      sortOrder: 11,
    ),
    CategoryMeta(
      id: categoryUtilities,
      titleKey: 'cat_utilities',
      icon: Icons.change_circle,
      sortOrder: 13,
    ),
  ];

  static final List<FormulaMeta> formulas = [
    // ===================================
    // HAVALANDIRMA (VENTILATION)
    // ===================================
    FormulaMeta(
      id: 'davlumbaz',
      titleKey: 'davlumbaz_hesabi',
      categoryId: categoryVentilation,
      icon: Icons.kitchen,
      descriptionKey: 'davlumbaz_desc',
      inputOutputSummary: 'io_davlumbaz',
      tags: const ['davlumbaz', 'hood', 'ventilation', 'kitchen'],
      builder: (context) => const FormulaScreen(
        formulaId: 'davlumbaz',
        titleKey: 'davlumbaz_hesabi',
        child: DavlumbazTab(),
      ),
    ),
    FormulaMeta(
      id: 'denge_kabi',
      titleKey: 'denge_kabi',
      categoryId: categoryHeating,
      icon: Icons.propane_tank,
      descriptionKey: 'denge_kabi_desc',
      inputOutputSummary: 'io_denge_kabi',
      tags: const ['kazan', 'denge', 'hidrolik', 'separatör'],
      builder: (context) => const DengeKabiScreen(),
    ),
    FormulaMeta(
      id: 'genlesme_pompa',
      titleKey: 'genlesme_pompa',
      categoryId: categoryHeating,
      icon: Icons.compare_arrows,
      descriptionKey: 'genlesme_pompa_desc',
      inputOutputSummary: 'io_genlesme_pompa',
      tags: const ['genleşme', 'tank', 'pompa', 'sirkülasyon'],
      builder: (context) => const GenlesmePompaScreen(),
    ),
    FormulaMeta(
      id: 'fan_coil',
      titleKey: 'fan_coil',
      categoryId: categoryHeating,
      icon: Icons.wind_power,
      descriptionKey: 'fan_coil_desc',
      inputOutputSummary: 'io_fan_coil',
      tags: const ['fan', 'coil', 'heating', 'cooling', 'hvac'],
      builder: (context) => const FanCoilHesabiScreen(),
    ),
    FormulaMeta(
      id: 'boru_capi',
      titleKey: 'boru_capi',
      categoryId: categoryHeating,
      icon: Icons.line_weight,
      descriptionKey: 'boru_capi_desc',
      inputOutputSummary: 'io_boru_capi',
      tags: const ['boru', 'çap', 'hız', 'debi'],
      // enableScroll: false, // Because it uses ListView
      builder: (context) => const BoruCapiScreen(),
    ),
    FormulaMeta(
      id: 'baca_capi',
      titleKey: 'baca_capi',
      categoryId: categoryHeating,
      icon: Icons.filter_hdr_outlined,
      descriptionKey: 'baca_capi_desc',
      inputOutputSummary: 'io_baca_capi',
      tags: const ['baca', 'çap', 'kazan', 'duman'],
      builder: (context) => const BacaCapiScreen(),
    ),
    FormulaMeta(
      id: 'genlesme_secim',
      titleKey: 'genlesme_secim',
      categoryId: categoryHeating,
      icon: Icons.propane_tank_outlined,
      descriptionKey: 'genlesme_secim_desc',
      inputOutputSummary: 'io_genlesme_secim',
      tags: const ['genleşme', 'tank', 'seçim', 'ısıtma'],
      builder: (context) => const GenlesmeSecimScreen(),
    ),
    FormulaMeta(
      id: 'modulasyon_yerden',
      titleKey: 'modulasyon_yerden',
      categoryId: categoryHeating,
      icon: Icons.grid_on,
      descriptionKey: 'modulasyon_yerden_desc',
      inputOutputSummary: 'io_modulasyon_yerden',
      tags: const ['yerden', 'ısıtma', 'modülasyon', 'boru'],
      builder: (context) => const ModulasyonYerdenScreen(),
    ),
    FormulaMeta(
      id: 'rehau_malzeme',
      titleKey: 'rehau_malzeme',
      categoryId: categoryHeating,
      icon: Icons.list_alt,
      descriptionKey: 'rehau_desc',
      inputOutputSummary: 'io_rehau',
      tags: const ['rehau', 'malzeme', 'yerden', 'ısıtma', 'liste'],
      builder: (context) => const RehauMalzemeScreen(),
    ),
    FormulaMeta(
      id: 'c_kollektor',
      titleKey: 'c_kollektor',
      categoryId: categoryHeating,
      icon: Icons.hub, // Looks like a collector/manifold
      descriptionKey: 'desc_c_kollektor',
      inputOutputSummary: 'io_c_kollektor',
      tags: const ['kollektör', 'c-kollektör', 'ısıtma', 'kazan'],
      builder: (context) => const CKollektorHesabiScreen(),
    ),
    FormulaMeta(
      id: 'duct_section',
      titleKey: 'duct_section',
      categoryId: categoryVentilation,
      icon: Icons.crop_square,
      descriptionKey: 'duct_desc',
      inputOutputSummary: 'io_duct',
      tags: const ['duct', 'channel', 'section', 'hvac'],
      builder: (context) => const FormulaScreen(
        formulaId: 'duct_section',
        titleKey: 'duct_section',
        enableScroll: false,
        child: DuctSectionTab(),
      ),
    ),
    FormulaMeta(
      id: 'heat_recovery',
      titleKey: 'heat_recovery',
      categoryId: categoryVentilation,
      icon: Icons.change_circle_outlined,
      descriptionKey: 'hr_desc',
      inputOutputSummary: 'io_hr',
      tags: const ['heat', 'recovery', 'ventilation', 'energy'],
      builder: (context) => const FormulaScreen(
        formulaId: 'heat_recovery',
        titleKey: 'heat_recovery',
        enableScroll: false,
        child: HeatRecoveryTab(),
      ),
    ),
    FormulaMeta(
      id: 'kanal_basinc',
      titleKey: 'kanal_basinc',
      categoryId: categoryVentilation,
      icon: Icons.air,
      descriptionKey: 'desc_kanal_basinc',
      inputOutputSummary: 'io_kanal_basinc',
      tags: const ['kanal', 'basınç', 'kayıp', 'colebrook', 'havalandırma'],
      builder: (context) => const FormulaScreen(
        formulaId: 'kanal_basinc',
        titleKey: 'kanal_basinc',
        enableScroll: true,
        child: KanalBasincKaybiScreen(),
      ),
    ),
    FormulaMeta(
      id: 'wc_fan',
      titleKey: 'wc_fan',
      categoryId: categoryVentilation,
      icon: Icons.wind_power,
      descriptionKey: 'desc_wc_fan',
      inputOutputSummary: 'io_wc_fan',
      tags: const ['wc', 'fan', 'basınç', 'havalandırma'],
      builder: (context) => const FormulaScreen(
        formulaId: 'wc_fan',
        titleKey: 'wc_fan',
        enableScroll: true,
        child: WcFanBasincKaybiScreen(),
      ),
    ),

    FormulaMeta(
      id: 'hydrofor',
      titleKey: 'hydrofor',
      categoryId: categoryWater,
      icon: Icons.water_drop,
      descriptionKey: 'desc_hydrofor',
      inputOutputSummary: 'io_hydrofor',
      tags: const ['pump', 'booster', 'flow', 'pressure'],
      builder: (context) => const HidroforTesisatiScreen(),
    ),
    FormulaMeta(
      id: 'boyler_hesabi',
      titleKey: 'boyler_hesabi',
      categoryId: categoryWater,
      icon: Icons.hot_tub,
      descriptionKey: 'desc_boyler',
      inputOutputSummary: 'io_boyler',
      tags: const ['water', 'heater', 'boiler', 'hot water'],
      builder: (context) => const BoylerHesabiScreen(),
    ),
    FormulaMeta(
      id: 'modular_tank',
      titleKey: 'modular_tank',
      categoryId: categoryWater,
      icon: Icons.grid_view,
      descriptionKey:
          'desc_pipe_diameter', // Using pipe diameter desc for now as placeholder or specific if exists
      inputOutputSummary: 'io_pipe_diameter',
      tags: const ['tank', 'water', 'modular', 'panel'],
      builder: (context) => const FormulaScreen(
        formulaId: 'modular_tank',
        titleKey: 'modular_tank',
        child: ModularWaterTankTab(),
      ),
    ),
    FormulaMeta(
      id: 'pipe_diameter',
      titleKey: 'pipe_diameter',
      categoryId: categoryWater,
      icon: Icons.straighten,
      descriptionKey: 'desc_pipe_diameter',
      inputOutputSummary: 'io_pipe_diameter',
      tags: const ['pipe', 'diameter', 'flow', 'capacity', 'water'],
      builder: (context) => const FormulaScreen(
        formulaId: 'pipe_diameter',
        titleKey: 'pipe_diameter',
        child: PipeDiameterTab(),
      ),
    ),
    FormulaMeta(
      id: 'clean_water_expansion',
      titleKey: 'clean_water_expansion',
      categoryId: categoryWater,
      icon: Icons.water,
      descriptionKey: 'desc_clean_water_expansion',
      inputOutputSummary: 'io_clean_water_expansion',
      tags: const ['clean', 'water', 'expansion', 'tank', 'boiler', 'genleşme'],
      builder: (context) => const FormulaScreen(
        formulaId: 'clean_water_expansion',
        titleKey: 'clean_water_expansion',
        enableScroll: false,
        child: CleanWaterExpansionTab(),
      ),
    ),
    FormulaMeta(
      id: 'boyler_hesabi',
      titleKey: 'boyler_hesabi',
      categoryId: categoryWater,
      icon: Icons.hot_tub,
      descriptionKey: 'desc_boyler_hesabi',
      inputOutputSummary: 'io_boyler_hesabi',
      tags: const ['boyler', 'boiler', 'calculation', 'hot', 'water', 'pump'],
      builder: (context) => const FormulaScreen(
        formulaId: 'boyler_hesabi',
        titleKey: 'boyler_hesabi',
        enableScroll: true,
        child: BoylerHesabiTab(),
      ),
    ),

    FormulaMeta(
      id: 'boiler_installation',
      titleKey: 'boiler',
      categoryId: categoryHeating,
      icon: Icons.thermostat,
      descriptionKey: 'desc_boiler',
      inputOutputSummary: 'io_boiler',
      tags: const ['boiler', 'heating', 'load'],
      builder: (context) => const FormulaScreen(
        formulaId: 'boiler_installation',
        titleKey: 'boiler',
        child: BoilerInstallationTab(),
      ),
    ),

    FormulaMeta(
      id: 'practical_floor_heating_simple',
      titleKey: 'practical_floor_heating_simple',
      categoryId: categoryHeating,
      icon: Icons.hot_tub,
      descriptionKey: 'desc_practical_floor_heating_simple',
      inputOutputSummary: 'io_practical_floor_heating_simple',
      tags: const ['floor', 'heating', 'underfloor', 'pipe', 'collector'],
      hasEngineerMode: true,
      builder: (context) => Theme(
        data: AppTheme.premiumLightTheme,
        child: FormulaScreen(
          formulaId: 'practical_floor_heating_simple',
          titleKey: 'practical_floor_heating_simple',
          hasEngineerMode: true,
          builder: (context, level, onLevelChanged) =>
              PracticalFloorHeatingSimpleTab(
            detailLevel: level,
            onDetailLevelChanged: onLevelChanged,
          ),
        ),
      ),
    ),
    FormulaMeta(
      id: 'floor_heating_extended',
      titleKey: 'floor_heating_extended',
      categoryId: categoryHeating,
      icon: Icons.hot_tub,
      descriptionKey: 'desc_floor_heating_extended',
      inputOutputSummary: 'io_floor_heating_extended',
      tags: const ['floor', 'heating', 'underfloor', 'extended'],
      hasEngineerMode: true,
      builder: (context) => FormulaScreen(
        formulaId: 'floor_heating_extended',
        titleKey: 'floor_heating_extended',
        hasEngineerMode: true,
        enableScroll: false,
        builder: (context, level, onLevelChanged) => FloorHeatingExtendedTab(
          detailLevel: level,
          onDetailLevelChanged: onLevelChanged,
        ),
      ),
    ),
    FormulaMeta(
      id: 'tank',
      titleKey: 'tank',
      categoryId: categoryHeating,
      icon: Icons.storage,
      descriptionKey: 'desc_expansion_tank',
      inputOutputSummary: 'io_expansion_tank',
      tags: const ['expansion', 'pressure', 'tank'],
      builder: (context) => const FormulaScreen(
        formulaId: 'tank',
        titleKey: 'tank',
        child: TankTab(),
      ),
    ),
    FormulaMeta(
      id: 'boiler_expansion_tank',
      titleKey: 'boiler_expansion_tank',
      categoryId: categoryHeating,
      icon: Icons.storage,
      descriptionKey: 'desc_expansion_tank', // Reusing similar description
      inputOutputSummary: 'io_expansion_tank',
      tags: const ['boiler', 'expansion', 'tank', 'pressure'],
      builder: (context) => const FormulaScreen(
        formulaId: 'boiler_expansion_tank',
        titleKey: 'boiler_expansion_tank',
        child: BoilerExpansionTankTab(),
      ),
    ),
    FormulaMeta(
      id: 'radiator_calc',
      titleKey: 'radiator_calc',
      categoryId: categoryHeating,
      icon: Icons.grid_4x4, // Radiator look-alike
      descriptionKey: 'desc_radiator_calc',
      inputOutputSummary: 'io_radiator_calc',
      tags: const ['radiator', 'heating', 'panel', 'heat'],
      builder: (context) => const RadiatorCalculator(),
    ),
    FormulaMeta(
      id: 'boiler_pipe_calc',
      titleKey: 'boiler_pipe_calc',
      categoryId: categoryHeating,
      icon: Icons.circle_outlined, // Pipe look-alike
      descriptionKey:
          'desc_pipe_diameter', // Reusing pipe diameter as it is similar
      inputOutputSummary: 'io_pipe_diameter',
      tags: const ['boiler', 'pipe', 'diameter', 'heating'],
      builder: (context) => const BoilerPipeCalculator(),
    ),
    FormulaMeta(
      id: 'unit_converter',
      titleKey: 'converter',
      categoryId: categoryUtilities,
      icon: Icons.change_circle,
      descriptionKey: 'desc_converter',
      inputOutputSummary: 'io_converter',
      tags: const ['units', 'converter', 'birim', 'dönüştürücü'],
      builder: (context) => const FormulaScreen(
        formulaId: 'unit_converter',
        titleKey: 'converter',
        enableScroll: false,
        child: UnitConverterScreen(),
      ),
    ),
  ];

  static List<FormulaMeta> enabledFormulas() {
    return formulas.where((f) => f.enabled).toList();
  }

  static FormulaMeta? findById(String id) {
    try {
      return formulas.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<FormulaMeta> formulasForCategory(String categoryId) {
    return formulas
        .where((f) => f.categoryId == categoryId && f.enabled)
        .toList();
  }

  static int countForCategory(String categoryId) {
    return formulas
        .where((f) => f.categoryId == categoryId && f.enabled)
        .length;
  }
}
