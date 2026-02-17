class BalanceTankResult {
  final double suAkisi; // kg/s
  final double kollektorCapiMm;
  final double dengeKabiCapiMm;
  final double sekonderAksCm;
  final double primerAksCm;
  final double dengeKabiBoyuCm;

  BalanceTankResult({
    required this.suAkisi,
    required this.kollektorCapiMm,
    required this.dengeKabiCapiMm,
    required this.sekonderAksCm,
    required this.primerAksCm,
    required this.dengeKabiBoyuCm,
  });
}

class ExpansionPumpResult {
  final double pompaDebisiM3h;
  final double pompaBasmaYuksekligiMss;
  final double tesisatSuHacmiLt;
  final double genlesenSuLt;
  final double sogukSuLt;
  final double pAcmaBar;
  final double pEmniyetBar;
  final double pStatikBar;
  final double tankHacmiLt;

  ExpansionPumpResult({
    required this.pompaDebisiM3h,
    required this.pompaBasmaYuksekligiMss,
    required this.tesisatSuHacmiLt,
    required this.genlesenSuLt,
    required this.sogukSuLt,
    required this.pAcmaBar,
    required this.pEmniyetBar,
    required this.pStatikBar,
    required this.tankHacmiLt,
  });
}

class PipeDiameterResult {
  final double debiLtH;
  final double debiM3H;
  final double kapasiteKW;
  final double boruIcCapMm;

  PipeDiameterResult({
    required this.debiLtH,
    required this.debiM3H,
    required this.kapasiteKW,
    required this.boruIcCapMm,
  });
}

class ChimneyDiameterResult {
  final double bacaKesitAlaniCm2;
  final double bacaCapiHesaplananCm;
  final int bacaCapiYuvarlanmisCm;

  ChimneyDiameterResult({
    required this.bacaKesitAlaniCm2,
    required this.bacaCapiHesaplananCm,
    required this.bacaCapiYuvarlanmisCm,
  });
}

class ExpansionTankSelectionResult {
  final int tankHacmiLt;
  final String emniyetVentiliInch;

  ExpansionTankSelectionResult({
    required this.tankHacmiLt,
    required this.emniyetVentiliInch,
  });
}

class ModulationResult {
  final List<ModulationZoneResult> zones;
  final double toplamMetraj;
  final double toplamQKcal;
  final double toplamQKw;
  final double toplamVSu;

  ModulationResult({
    required this.zones,
    required this.toplamMetraj,
    required this.toplamQKcal,
    required this.toplamQKw,
    required this.toplamVSu,
  });
}

class ModulationZoneResult {
  final double alan;
  final double metraj;
  final double qKcal;
  final double qKw;
  final double vSu;
  final bool hasWarning;

  ModulationZoneResult({
    required this.alan,
    required this.metraj,
    required this.qKcal,
    required this.qKw,
    required this.vSu,
    required this.hasWarning,
  });
}

class CKollektorResult {
  final double suDebisiM3s;
  final double boruCapiMm;
  final double kollektorCapiMm;
  final double aksOlcusuA1Cm;
  final double aksOlcusuA2Cm;
  final double aksOlcusuA3Cm;

  CKollektorResult({
    required this.suDebisiM3s,
    required this.boruCapiMm,
    required this.kollektorCapiMm,
    required this.aksOlcusuA1Cm,
    required this.aksOlcusuA2Cm,
    required this.aksOlcusuA3Cm,
  });
}

class ColebrookChannelResult {
  final double dh; // Hydralic diameter (mm)
  final double vD; // Velocity in circular duct (m/s)
  final double vR; // Velocity in rectangular duct (m/s)
  final double re; // Reynolds number
  final double lambda; // Friction factor
  final double r; // Pressure loss per meter (Pa/m)
  final double dpd; // Straight duct pressure loss (Pa)
  final double sz; // Sum of fitting coefficients (zeta)
  final double pv; // Velocity pressure (Pa)
  final double dpf; // Fitting pressure loss (Pa)
  final double dpTot; // Total pressure loss (Pa)

  ColebrookChannelResult({
    required this.dh,
    required this.vD,
    required this.vR,
    required this.re,
    required this.lambda,
    required this.r,
    required this.dpd,
    required this.sz,
    required this.pv,
    required this.dpf,
    required this.dpTot,
  });
}

class ColebrookResult {
  final List<ColebrookChannelResult> segments;
  final double totalPressureLossPa;
  final double grillePressureLossPa;
  final double designPressureLossPa;

  ColebrookResult({
    required this.segments,
    required this.totalPressureLossPa,
    required this.grillePressureLossPa,
    required this.designPressureLossPa,
  });
}

class WcFanResult {
  final double dpDuzPa;
  final double dpFittingPa;
  final double dpTotalPa;

  WcFanResult({
    required this.dpDuzPa,
    required this.dpFittingPa,
    required this.dpTotalPa,
  });
}

class RehauMaterialResult {
  final double boruMetraj; // m
  final double sabitlemeAdet; // adet
  final double peFolyoM2; // m2
  final double straforM2; // m2
  final double noppenplatteM2; // m2
  final double kenarBantM; // m
  final double aluBantM; // m
  final double sapKatkiLt; // lt
  final double sapBidonAdet; // adet

  RehauMaterialResult({
    required this.boruMetraj,
    required this.sabitlemeAdet,
    required this.peFolyoM2,
    required this.straforM2,
    required this.noppenplatteM2,
    required this.kenarBantM,
    required this.aluBantM,
    required this.sapKatkiLt,
    required this.sapBidonAdet,
  });
}
