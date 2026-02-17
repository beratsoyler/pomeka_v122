import 'dart:math';

enum BinaTipi { konut, ofis, otel, hastane }

/// Sonuç modeli - A1. Hidrofor Hesabı
class HidroforResult {
  final double eszamanlilikFaktoru;
  final double debiLs;
  final double debiM3h;
  final double geometrikYukseklik; // m
  final double surtunmeKaybi; // m
  final double ucBasincMss; // mSS
  final double toplamBasmaYuksekligiMss; // mSS
  final double pompaGucuKw; // kW
  final double tankHacmiL; // Litre
  final double acmaBasinciBar;
  final double kapamaBasinciBar;

  HidroforResult({
    required this.eszamanlilikFaktoru,
    required this.debiLs,
    required this.debiM3h,
    required this.geometrikYukseklik,
    required this.surtunmeKaybi,
    required this.ucBasincMss,
    required this.toplamBasmaYuksekligiMss,
    required this.pompaGucuKw,
    required this.tankHacmiL,
    required this.acmaBasinciBar,
    required this.kapamaBasinciBar,
  });
}

/// Sonuç modeli - A5. Boyler Hesabı
class BoylerResult {
  final int toplamKisi;
  final double gunlukIhtiyacL;
  final double eszamanlilikFaktoru;
  final double pikSaatDebisiLh;
  final double boylerGucuKw;
  final double depoHacmiL;
  final double isitmaSuresiSaat;
  final double sirkulasyonDebisiLh;
  final double sirkulasyonGucuKw;

  BoylerResult({
    required this.toplamKisi,
    required this.gunlukIhtiyacL,
    required this.eszamanlilikFaktoru,
    required this.pikSaatDebisiLh,
    required this.boylerGucuKw,
    required this.depoHacmiL,
    required this.isitmaSuresiSaat,
    required this.sirkulasyonDebisiLh,
    required this.sirkulasyonGucuKw,
  });
}

class WaterCalculator {
  /// A1. Hidrofor Tesisatı Hesabı
  static HidroforResult calculateHidrofor({
    required int daireSayisi,
    required int katSayisi,
    required double katYuksekligi,
    required double sebekeBasinciBar,
    required double daireBasiDebiLs,
    required BinaTipi binaTipi,
    required double minUcBasincBar,
  }) {
    // 1. Eşzamanlılık faktörü
    double fEz = 1.0;

    if (binaTipi == BinaTipi.konut) {
      if (daireSayisi <= 1) {
        fEz = 1.0;
      } else {
        fEz = 1.0 / sqrt(daireSayisi - 1);
      }
    } else if (binaTipi == BinaTipi.ofis) {
      if (daireSayisi <= 1) {
        fEz = 1.0;
      } else {
        fEz = (1.0 / sqrt(daireSayisi - 1)) * 0.8;
      }
    } else if (binaTipi == BinaTipi.otel) {
      if (daireSayisi <= 1) {
        fEz = 1.0;
      } else {
        fEz = (1.0 / sqrt(daireSayisi - 1)) * 0.9;
      }
    } else if (binaTipi == BinaTipi.hastane) {
      if (daireSayisi <= 1) {
        fEz = 1.0;
      } else {
        fEz = (1.0 / sqrt(daireSayisi - 1)) * 1.0;
      }
    }

    // 2. Toplam debi
    double qTopLs = daireSayisi * daireBasiDebiLs * fEz;
    double qM3h = qTopLs * 3.6;

    // 3. Geometrik yükseklik
    double hGeo = katSayisi * katYuksekligi;

    // 4. Sürtünme kaybı (%30)
    double hSurt = hGeo * 0.30;

    // 5. Uç basınç (mSS)
    double hUc = minUcBasincBar * 10.2;
    double hSebeke = sebekeBasinciBar * 10.2;

    // 6. Toplam basma yüksekliği
    double hTopMss = hGeo + hSurt + hUc - hSebeke;
    if (hTopMss < 0) hTopMss = 0;

    // 7. Pompa gücü (eta = 0.65)
    double pPompa = (qTopLs * hTopMss) / (102 * 0.65);

    // 8. Tank hacmi
    // Min tank: Konut 300L, Ofis/Otel 500L, Hastane 1000L
    double minTank = 300;
    if (binaTipi == BinaTipi.ofis || binaTipi == BinaTipi.otel) minTank = 500;
    if (binaTipi == BinaTipi.hastane) minTank = 1000;

    double vTank = qM3h * 1000 * 0.20;
    if (vTank < minTank) vTank = minTank;

    // 9. Açma-Kapama Basınçları
    double pKapama = (hGeo + hUc) / 10.2;
    double pAcma = pKapama - 0.5;

    return HidroforResult(
      eszamanlilikFaktoru: fEz,
      debiLs: qTopLs,
      debiM3h: qM3h,
      geometrikYukseklik: hGeo,
      surtunmeKaybi: hSurt,
      ucBasincMss: hUc,
      toplamBasmaYuksekligiMss: hTopMss,
      pompaGucuKw: pPompa,
      tankHacmiL: vTank,
      acmaBasinciBar: pAcma,
      kapamaBasinciBar: pKapama,
    );
  }

  /// A5. Boyler Hesabı
  static BoylerResult calculateBoyler({
    required int daireSayisi,
    required double kisiBasiDaire,
    required double sicakSuIhtiyaciL, // L/kişi/gün
    required double sogukSuSicakligi,
    required double sicakSuSicakligi,
    required double pikKullanimSuresiSaat, // t_pik
    required BinaTipi binaTipi,
  }) {
    // 1. Toplam kişi sayısı
    int nToplam = (daireSayisi * kisiBasiDaire).ceil();

    // 2. Günlük sıcak su ihtiyacı
    double vGunluk = nToplam * sicakSuIhtiyaciL;

    // 3. Eşzamanlılık faktörü
    double fEz = 0.4 + (0.6 / sqrt(daireSayisi));
    if (daireSayisi <= 1) fEz = 1.0;

    // 4. Pik saat debisi
    // Bina tipine göre PİK ORAN
    double pikOran = 0.15; // Konut, Hastane
    if (binaTipi == BinaTipi.otel) pikOran = 0.20;
    // Diğer tipler: Spor=0.40, Okul=0.25, Yurt=0.30 vb. (Basitleştirilmiş)

    double vPik = (vGunluk * pikOran) / pikKullanimSuresiSaat;

    // 5. Boyler ısıtma gücü
    double dt = sicakSuSicakligi - sogukSuSicakligi;
    double qBoyler = (vPik * 1.163 * dt) / 1000; // kW

    // 6. Depo hacmi (0.75 saat yedek)
    double vDepo = vPik * 0.75;

    // 7. Isıtma süresi
    double tIsitma = 0.0;
    if (qBoyler > 0) {
      tIsitma = (vDepo * 1.163 * dt) / (qBoyler * 1000);
    }

    // 8. Sirkülasyon debisi (Yaklaşık)
    // Q_sir = Q_boyler * 0.10
    double qSir = qBoyler * 0.10;
    // DT_sir = 5K (T_gidis - (T_gidis - 5))
    double vSir =
        (qSir * 1000 * 860) / (5 * 1000); // kCal -> L/h (1.163'e bölersek L/h)
    // Daha basit formül: V (L/h) = Q(kW) * 860 / DT
    vSir = (qSir * 860) / 5;

    return BoylerResult(
      toplamKisi: nToplam,
      gunlukIhtiyacL: vGunluk,
      eszamanlilikFaktoru: fEz,
      pikSaatDebisiLh: vPik,
      boylerGucuKw: qBoyler,
      depoHacmiL: vDepo,
      isitmaSuresiSaat: tIsitma,
      sirkulasyonDebisiLh: vSir,
      sirkulasyonGucuKw: qSir,
    );
  }
}
