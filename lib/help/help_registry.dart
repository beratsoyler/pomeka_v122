import 'help_content.dart';

class HelpRegistry {
  static final Map<String, HelpArticle> _articles = {
    'hydrofor': _hydroforArticle,
    'modular_tank': _modularTankArticle,
    'pipe_diameter': _pipeDiameterArticle,
    'recirculation_pump': _recirculationPumpArticle,
    'circulation_pump': _circulationPumpArticle,
    'shunt_pump': _shuntPumpArticle,
    'boiler_installation': _boilerInstallationArticle,
    'fan_coil': _fanCoilArticle,
    'tank': _tankArticle,
    'boiler_expansion_tank': _boilerExpansionTankArticle,
    'radiator_calc': _radiatorCalcArticle,
    'boiler_pipe_calc': _boilerPipeCalcArticle,
    'unit_converter': _unitConverterArticle,
    'practical_floor_heating_simple': _practicalFloorHeatingSimpleArticle,
    'floor_heating_extended': _floorHeatingExtendedArticle,
    'clean_water_expansion': _cleanWaterExpansionArticle,
    'boyler_hesabi': _boylerHesabiArticle,
    'boru_capi': _heatingPipeDiameterArticle,
    'baca_capi': _chimneyArticle,
    'genlesme_secim': _expansionSelectionArticle,
    'modulasyon_yerden': _modulationFloorArticle,
    'rehau_malzeme': _rehauMaterialArticle,
    'c_kollektor': _cCollectorArticle,
    'kanal_basinc': _channelPressureArticle,
    'wc_fan': _wcFanArticle,
    'davlumbaz': _davlumbazArticle,
    'duct_section': _ductSectionArticle,
    'heat_recovery': _heatRecoveryArticle,
  };

  static HelpArticle? getArticle(String id) => _articles[id];

  // ============================================
  // HIDROFOR HESABI
  // ============================================
  static const _hydroforArticle = HelpArticle(
    id: 'hydrofor',
    title: 'Hidrofor Hesabı',
    quickSummary:
        'Binanın su ihtiyacını (Debi) ve suyu istenilen kata basmak için gereken basıncı (Hm) hesaplar.',
    howToUse: [
      'Binada bulunan toplam Daire veya Birim sayısını girin.',
      'Binanın kullanım amacını (Bina Tipi) seçin (Örn: Konut, Otel).',
      'Bodrum dahil toplam Kat Sayısını girin.',
      'Sonuç ekranında gerekli pompa kapasitesini ve basıncını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'units',
        title: 'Birim Sayısı',
        description: 'Binadaki toplam bağımsız bölüm sayısı (daire, oda vb.).',
        unit: 'Adet',
        typicalRange: '4 - 100+',
        exampleValue: '20',
        whereToFind: 'Mimari projeden veya yönetim planından.',
      ),
      InputHelp(
        fieldKey: 'building_type',
        title: 'Bina Tipi',
        description:
            'Binanın kullanım amacı. Bu seçim kişi başı günlük su tüketimini (q) ve eş zamanlı kullanım faktörünü (f) belirler.',
        unit: '-',
        typicalRange: 'Konut, Otel, AVM...',
        exampleValue: 'Toplu Konut',
        whereToFind: 'Binanın kullanım amacı.',
      ),
      InputHelp(
        fieldKey: 'floors',
        title: 'Kat Sayısı',
        description:
            'Pompanın suyu basacağı en yüksek nokta için gereklidir. Bodrum katlar ve çatı katı dahil edilmelidir.',
        unit: 'Kat',
        typicalRange: '1 - 50',
        exampleValue: '10',
        whereToFind: 'Mimari kesit projesinden.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Birim Sayısı': '60 Daire',
        'Bina Tipi': 'Konut',
        'Kat Sayısı': '10 Kat',
      },
      resultSummary:
          'Debi: 15.0 m³/h, Üst Basınç: 6.2 bar, Alt Basınç: 5.2 bar, Tank: 450 L',
    ),
    assumptions: [
      'Basınç hesabında her kat yüksekliği 3 metre kabul edilir.',
      'Hidrofor üst basıncı (Pü) = (kat × 3 / 10) + 3 bar.',
      'Hidrofor alt basıncı (Pa) = Pü − 1 bar.',
      'Eş zaman faktörü daire sayısına göre tablodan otomatik seçilir.',
      'Temiz su ana boru hızı 1.5 m/s önerilir (tesisat 1–2 m/s).',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Debi (Q) = d × N × q × f / 1000

d: Birim Sayısı
N: Kişi Sayısı/Birim (4 kabul edilir)
q: Günlük Tüketim (L/kişi-gün)
f: Eş Zaman Faktörü

Basınç:
Pü (bar) = (Kat × 3 / 10) + 3
Pa (bar) = Pü − 1

Tank Hacmi (L) = Q × 30 × (Pü + 1) / (Pü − Pa)
Ön Gaz Basıncı = Pa × 0.9

Ana Boru Çapı:
d = √(4 × Q / (π × v))
v: Su hızı (1.5 m/s önerilir)

Su Deposu: Daire sayısına göre tablodan
''',
      tableData: [
        'Toplu Konut: 150 L/gün',
        'Lüks Konut: 200 L/gün',
        'Lüks Villa: 225 L/gün',
        'Otel: 150 L/gün',
        'Hastane: 200-500 L/gün',
        'AVM: 50 L/gün',
        'Okul: 20 L/gün',
        'Su Deposu: 36 Daire→17 m³',
        'Standart Boru: DN15-DN150',
      ],
    ),
  );

  // ============================================
  // MODÜLER SU DEPOSU
  // ============================================
  static const _modularTankArticle = HelpArticle(
    id: 'modular_tank',
    title: 'Modüler Su Deposu Hesabı',
    quickSummary:
        'Binanın günlük su ihtiyacına göre modüler panel tank boyutlarını ve kapasitesini hesaplar.',
    howToUse: [
      'Gerekli depo kapasitesini (m³) girin veya hesaplatın.',
      'Panel boyutlarını seçin (1x1m, 1x0.5m vb.).',
      'Tank boyutlarını (En × Boy × Yükseklik) belirleyin.',
      'Sonuçta panel sayıları ve toplam maliyeti görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'capacity',
        title: 'Tank Kapasitesi',
        description: 'Depolanacak toplam su hacmi.',
        unit: 'm³',
        typicalRange: '5 - 500 m³',
        exampleValue: '50',
        whereToFind: 'Hidrofor hesabından veya yangın yönetmeliğinden.',
      ),
      InputHelp(
        fieldKey: 'width',
        title: 'Genişlik',
        description: 'Tankın eni (metre cinsinden).',
        unit: 'm',
        typicalRange: '1 - 10 m',
        exampleValue: '4',
        whereToFind: 'Makine dairesi planından.',
      ),
      InputHelp(
        fieldKey: 'length',
        title: 'Uzunluk',
        description: 'Tankın boyu (metre cinsinden).',
        unit: 'm',
        typicalRange: '1 - 15 m',
        exampleValue: '5',
        whereToFind: 'Makine dairesi planından.',
      ),
      InputHelp(
        fieldKey: 'height',
        title: 'Yükseklik',
        description: 'Tankın yüksekliği (metre cinsinden).',
        unit: 'm',
        typicalRange: '1 - 4 m',
        exampleValue: '2.5',
        whereToFind: 'Döşeme altı boşluk yüksekliği.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Genişlik': '4 m',
        'Uzunluk': '5 m',
        'Yükseklik': '2.5 m',
      },
      resultSummary: 'Kapasite: 50 m³, Panel Sayısı: ~120 adet',
    ),
    assumptions: [
      'Panel kalınlığı standart 1.2 mm galvaniz sac kabul edilir.',
      'Köşe ve birleştirme parçaları ayrıca hesaplanır.',
      'Deprem yükü için zemin ankrajı gereklidir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Kapasite (V) = En × Boy × Yükseklik

Panel Sayısı:
- Taban: (En/Panel) × (Boy/Panel)
- Yan: 2 × [(En + Boy) × Yükseklik / Panel²]
- Üst: Taban ile aynı
''',
      tableData: [
        'Panel 1×1m: Standart',
        'Panel 1×0.5m: Yükseklik ayarı',
        'Panel 0.5×0.5m: Köşe tamamlama',
      ],
    ),
  );

  // ============================================
  // BORU ÇAPI HESABI
  // ============================================
  static const _pipeDiameterArticle = HelpArticle(
    id: 'pipe_diameter',
    title: 'Boru Çapı Hesabı',
    quickSummary:
        'Verilen debi ve akış hızına göre uygun boru çapını hesaplar.',
    howToUse: [
      'İstenen debi değerini girin (m³/h veya L/s).',
      'Maksimum akış hızını seçin veya girin.',
      'Boru malzemesini seçin (PPR, Galvaniz vb.).',
      'Sonuçta hesaplanan boru çapını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'flow_rate',
        title: 'Debi',
        description: 'Borudan geçecek su miktarı.',
        unit: 'm³/h veya L/s',
        typicalRange: '0.5 - 100 m³/h',
        exampleValue: '10',
        whereToFind: 'Hidrofor veya pompa hesabından.',
      ),
      InputHelp(
        fieldKey: 'velocity',
        title: 'Akış Hızı',
        description:
            'Suyun borudaki maksimum hızı. Yüksek hız gürültüye, düşük hız çökeltiye neden olur.',
        unit: 'm/s',
        typicalRange: '1.0 - 2.5 m/s',
        exampleValue: '1.5',
        whereToFind: 'Standart: Kullanım suyu 1.5 m/s, Yangın 2.5 m/s.',
      ),
      InputHelp(
        fieldKey: 'pipe_type',
        title: 'Boru Tipi',
        description: 'Boru malzemesi iç çap hesabını etkiler.',
        unit: '-',
        typicalRange: 'PPR, Galvaniz, HDPE',
        exampleValue: 'PPR',
        whereToFind: 'Proje şartnamesinden.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Debi': '10 m³/h',
        'Akış Hızı': '1.5 m/s',
        'Boru Tipi': 'PPR',
      },
      resultSummary: 'Hesaplanan Çap: DN50, Gerçek Hız: 1.4 m/s',
    ),
    assumptions: [
      'Hesaplama süreklilik denklemine dayanır (A × v = Q).',
      'Boru iç çapları üretici kataloglarından alınır.',
      'Basınç kaybı bu hesaplamada dahil değildir.',
      'Standart boru çapları: DN15, 20, 25, 32, 40, 50, 65, 80, 100, 125, 150.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Süreklilik Denklemi: Q = A × v

A = π × d² / 4

d = √(4Q / πv)

Q: Debi (m³/s)
v: Hız (m/s)
d: İç çap (m)

Standart Boru Çapları:
DN(15, 20, 25, 32, 40, 50, 65, 80, 100, 125, 150)
''',
      tableData: [
        'PPR PN20: Dış çap − 4mm = İç çap',
        'Galvaniz: Nominal çap ≈ İç çap',
        'HDPE PE100: SDR tablosu kullanılır',
        'Temiz su hızı: 1.0–2.0 m/s',
        'Yangın hattı hızı: maks. 2.5 m/s',
      ],
    ),
  );

  // ============================================
  // REKÜPERATÖR POMPASI
  // ============================================
  static const _recirculationPumpArticle = HelpArticle(
    id: 'recirculation_pump',
    title: 'Re-Sirkülasyon Pompa Hesabı',
    quickSummary:
        'Sıcak kullanım suyu devir daim hattı için pompa debisi ve basıncını hesaplar.',
    howToUse: [
      'Bodrum kat sıcak su ve re-sirkülasyon boru hattı toplam uzunluğunu girin.',
      'Diğer katlardaki boru hattı toplam uzunluğunu girin.',
      'Sonuçta toplam ısı kaybı, pompa debisi ve basıncını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'basement_length',
        title: 'Bodrum Kat Boru Uzunluğu',
        description:
            'Bodrum kattaki sıcak su ve re-sirkülasyon boru hattının toplam uzunluğu.',
        unit: 'm',
        typicalRange: '50 - 300 m',
        exampleValue: '120',
        whereToFind: 'Tesisat projesinden ölçülerek.',
      ),
      InputHelp(
        fieldKey: 'other_floors_length',
        title: 'Diğer Katlar Boru Uzunluğu',
        description:
            'Diğer katlardaki sıcak su ve re-sirkülasyon boru hattının toplam uzunluğu.',
        unit: 'm',
        typicalRange: '30 - 200 m',
        exampleValue: '80',
        whereToFind: 'Tesisat projesinden ölçülerek.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Bodrum Kat': '120 m',
        'Diğer Katlar': '80 m',
      },
      resultSummary: 'Isı Kaybı: 1880 W, Debi: 783 L/h (0.78 m³/h)',
    ),
    assumptions: [
      'Bodrum kat ısı kaybı: 11 W/m (izoleli boru).',
      'Diğer katlar ısı kaybı: 7 W/m (izoleli boru).',
      'Sıcaklık düşüşü ΔT = 2.4°C kabul edilir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Isı Kaybı:
Q_bodrum = L_bodrum × 11 (W)
Q_diğer = L_diğer × 7 (W)
Q_toplam = Q_bodrum + Q_diğer

Debi:
m (L/h) = Q_toplam / (cp × ΔT) × 3600
cp: Suyun özgül ısısı (4186 J/kg·K)
ΔT: 2.4°C (standart)

m (m³/h) = m (L/h) / 1000
''',
      tableData: [
        'Bodrum kat: 11 W/m (izoleli)',
        'Diğer katlar: 7 W/m (izoleli)',
        'Basma yüks.: 3-4 kat → 3-4 mSS',
        'Basma yüks.: 10 kat → 4-5 mSS',
        'Basma yüks.: 10+ kat → 6 mSS~',
      ],
    ),
  );

  // ============================================
  // SİRKÜLASYON POMPASI
  // ============================================
  static const _circulationPumpArticle = HelpArticle(
    id: 'circulation_pump',
    title: 'Kalorifer Sirkülasyon Pompası',
    quickSummary:
        'Kalorifer tesisatı için sirkülasyon pompası debisi ve basıncını hesaplar.',
    howToUse: [
      'Toplam ısıtma yükünü girin (kW veya kcal/h).',
      'Gidiş-dönüş sıcaklık farkını belirtin (genelde 10-20°C).',
      'Tesisat direncini hesaplatın veya girin.',
      'Sonuçta pompa seçim değerlerini görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'heat_load',
        title: 'Isıtma Yükü',
        description: 'Binanın toplam ısı ihtiyacı.',
        unit: 'kW veya kcal/h',
        typicalRange: '20 - 2000 kW',
        exampleValue: '100',
        whereToFind: 'Isı kaybı hesabından veya kazan kapasitesinden.',
      ),
      InputHelp(
        fieldKey: 'delta_t',
        title: 'ΔT (Sıcaklık Farkı)',
        description: 'Gidiş ve dönüş suyu arasındaki sıcaklık farkı.',
        unit: '°C',
        typicalRange: '10 - 20 °C',
        exampleValue: '15',
        whereToFind: 'Standart: Radyatör 20°C, Yerden 10°C.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Isıtma Yükü': '60 kW',
        'ΔT': '20 °C',
      },
      resultSummary: 'Debi: 5.16 m³/h, Basma Yüksekliği: ~5.6 mSS',
    ),
    assumptions: [
      'Suyun özgül ısısı 1.163 Wh/kg·K kabul edilir.',
      'Tesisat direnci toplam uzunluğa göre hesaplanır.',
      '%20 emniyet payı eklenir.',
      'ΔT: Radyatör 20°C (70-90°C), Yerden Isıtma 10°C (35-45°C).',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Debi (m³/h) = (kW × 860) / (ΔT × 1000)

veya: Q = kcal/h / (ΔT × 1000)

kW: Isı yükü
ΔT: Sıcaklık farkı (°C)
860: kW→kcal/h dönüşüm

Basma Yüksekliği (mSS) = Σ(R × L) + ΣZ
R: Birim sürtünme kaybı (Pa/m)
L: Boru uzunluğu (m)
Z: Yerel kayıplar (Pa)
''',
      tableData: [
        'Radyatör: ΔT=20°C (70-90°C)',
        'Yerden Isıtma: ΔT=10°C (35-45°C)',
        'Basma yüks.: 3-4 kat → 3-4 mSS',
        'Basma yüks.: 10 kat → 4-5 mSS',
        'Basma yüks.: 10+ kat → 6 mSS~',
      ],
    ),
  );

  // ============================================
  // ŞANT POMPASI
  // ============================================
  static const _shuntPumpArticle = HelpArticle(
    id: 'shunt_pump',
    title: 'Şant Pompası Hesabı',
    quickSummary:
        '3 veya 4 yollu vana ile çalışan enjeksiyon devresi için pompa hesabı yapar.',
    howToUse: [
      'Sekonder devre ısı yükünü girin.',
      'Primer ve sekonder sıcaklıklarını belirtin.',
      'Karışım oranını hesaplatın.',
      'Pompa debisi ve basıncını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'secondary_load',
        title: 'Sekonder Yük',
        description: 'Şant devresi tarafından taşınacak ısı yükü.',
        unit: 'kW',
        typicalRange: '10 - 500 kW',
        exampleValue: '50',
        whereToFind: 'Bölge ısı yükü hesabından.',
      ),
      InputHelp(
        fieldKey: 'primary_temp',
        title: 'Primer Sıcaklık',
        description: 'Kazandan gelen su sıcaklığı.',
        unit: '°C',
        typicalRange: '70 - 90 °C',
        exampleValue: '80',
        whereToFind: 'Kazan ayar değerinden.',
      ),
      InputHelp(
        fieldKey: 'secondary_temp',
        title: 'Sekonder Sıcaklık',
        description: 'Devreye gönderilecek su sıcaklığı.',
        unit: '°C',
        typicalRange: '40 - 70 °C',
        exampleValue: '55',
        whereToFind: 'Radyatör veya yerden ısıtma gereksiniminden.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Sekonder Yük': '50 kW',
        'Primer': '80 °C',
        'Sekonder': '55 °C',
      },
      resultSummary: 'Debi: 2.1 m³/h, Karışım: %60',
    ),
    assumptions: [
      'Primer ve sekonder debi farkı bypass ile karşılanır.',
      'Vana yetkisi (otoritesi) minimum %50 olmalıdır.',
      '3 yollu karıştırma vanası kullanılır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Karışım Oranı: α = (Tp - Ts) / (Tp - Td)

Tp: Primer gidiş (°C)
Ts: Sekonder gidiş (°C)
Td: Sekonder dönüş (°C)

Şant Debisi = Sekonder Debi × α
''',
    ),
  );

  // ============================================
  // KAZAN TESİSATI
  // ============================================
  static const _boilerInstallationArticle = HelpArticle(
    id: 'boiler_installation',
    title: 'Kazan Tesisatı Hesabı',
    quickSummary:
        'Bina ısı yüküne göre kazan kapasitesi ve tesisat bileşenlerini hesaplar.',
    howToUse: [
      'Bina toplam m² alanını girin.',
      'Bina tipini ve izolasyon durumunu seçin.',
      'İklim bölgesini belirtin.',
      'Kazan kapasitesi ve tesisat detaylarını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'area',
        title: 'Bina Alanı',
        description: 'Isıtılacak toplam kullanım alanı.',
        unit: 'm²',
        typicalRange: '100 - 10000 m²',
        exampleValue: '500',
        whereToFind: 'Mimari projeden veya tapudan.',
      ),
      InputHelp(
        fieldKey: 'building_type',
        title: 'Bina Tipi',
        description: 'Konut, ofis, hastane vb. W/m² değerini belirler.',
        unit: '-',
        typicalRange: 'Konut, Ofis, Hastane...',
        exampleValue: 'Konut',
        whereToFind: 'Kullanım amacından.',
      ),
      InputHelp(
        fieldKey: 'insulation',
        title: 'İzolasyon',
        description: 'Bina dış cephe yalıtım durumu.',
        unit: '-',
        typicalRange: 'Yok, Orta, İyi',
        exampleValue: 'Orta',
        whereToFind: 'Yapı ruhsatı veya enerji kimlik belgesinden.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Alan': '500 m²',
        'Bina Tipi': 'Konut',
        'İzolasyon': 'Orta',
      },
      resultSummary: 'Kazan: 60 kW, Debi: 5.16 m³/h (ΔT=20°C), Genleşme: ~85 L',
    ),
    assumptions: [
      'Standart konut için 80-120 W/m² kabul edilir.',
      'İzolasyonlu binalarda %20-30 düşük değer kullanılır.',
      '%15-20 emniyet payı eklenir.',
      'Pompa debisi: kW × 860 / (ΔT × 1000) formülü ile hesaplanır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Isı Yükü (kW) = Alan × q / 1000

q: Özgül ısı yükü (W/m²)
- Konut (izoleli): 80 W/m²
- Konut (izolsuz): 120 W/m²
- Ofis: 100 W/m²
- Hastane: 150 W/m²

Kazan Kapasitesi = Isı Yükü × 1.15 (emniyet)

Pompa Debisi (m³/h) = kW × 860 / (ΔT × 1000)
ΔT: Radyatör=20°C, Yerden=10°C

Basma Yüksekliği:
3-4 kat: 3-4 mSS
10 kat: 4-5 mSS
10+ kat: 6 mSS~
''',
      tableData: [
        'İzoleli Konut: 60-80 W/m²',
        'Standart Konut: 80-100 W/m²',
        'Eski Bina: 100-130 W/m²',
        'Ofis: 80-100 W/m²',
        'Hastane: 120-150 W/m²',
        'Su Hacmi: Yerden=19.8, Panel=9.4, Çelik=16, Döküm=12 L/kW',
      ],
    ),
  );

  // ============================================
  // FAN COIL
  // ============================================
  static const _fanCoilArticle = HelpArticle(
    id: 'fan_coil',
    title: 'Fan Coil Hesabı',
    quickSummary:
        'Oda ısıtma/soğutma kapasitesine göre fan coil cihaz seçimi yapar.',
    howToUse: [
      'Oda alanını ve yüksekliğini girin.',
      'Isıtma veya soğutma modunu seçin.',
      'Su giriş/çıkış sıcaklıklarını belirtin.',
      'Uygun fan coil kapasitesini görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'room_area',
        title: 'Oda Alanı',
        description: 'Klimatize edilecek oda alanı.',
        unit: 'm²',
        typicalRange: '10 - 200 m²',
        exampleValue: '25',
        whereToFind: 'Mimari plandan.',
      ),
      InputHelp(
        fieldKey: 'mode',
        title: 'Çalışma Modu',
        description: 'Isıtma veya soğutma modunu belirler.',
        unit: '-',
        typicalRange: 'Isıtma / Soğutma',
        exampleValue: 'Soğutma',
        whereToFind: 'Tasarım koşuluna göre.',
      ),
      InputHelp(
        fieldKey: 'water_temp',
        title: 'Su Sıcaklıkları',
        description: 'Giriş ve çıkış su sıcaklıkları.',
        unit: '°C',
        typicalRange: 'Soğutma: 7/12°C, Isıtma: 45/40°C',
        exampleValue: '7/12',
        whereToFind: 'Chiller veya kazan ayar değerlerinden.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Alan': '25 m²',
        'Mod': 'Soğutma',
        'Su': '7/12 °C',
      },
      resultSummary: 'Kapasite: 2.5 kW, Model: FC-300',
    ),
    assumptions: [
      'Soğutma için 100-150 W/m² kabul edilir.',
      'Isıtma için 80-100 W/m² kabul edilir.',
      'Yüksek hızda katalog değerleri geçerlidir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Soğutma Kapasitesi = Alan × q

q (soğutma): 100-150 W/m²
q (ısıtma): 80-100 W/m²

Debi = Q / (1.163 × ΔT)
Q: Kapasite (kW)
ΔT: Su sıcaklık farkı (°C)
''',
    ),
  );

  // ============================================
  // GENLEŞME TANKI (KULLANIM SUYU)
  // ============================================
  static const _tankArticle = HelpArticle(
    id: 'tank',
    title: 'Genleşme Tankı Hesabı',
    quickSummary:
        'Kapalı devre tesisat için membran tipi genleşme tankı hacmini hesaplar.',
    howToUse: [
      'Sistemdeki toplam su hacmini girin.',
      'Maksimum çalışma sıcaklığını belirtin.',
      'Sistem basınçlarını girin (statik ve emniyet).',
      'Tank hacmini ve ön basıncını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'water_volume',
        title: 'Su Hacmi',
        description: 'Tesisattaki toplam su miktarı.',
        unit: 'Litre',
        typicalRange: '100 - 5000 L',
        exampleValue: '500',
        whereToFind: 'Tesisat projesinden veya kW başına 10-15 L kabulü.',
      ),
      InputHelp(
        fieldKey: 'max_temp',
        title: 'Maks. Sıcaklık',
        description: 'Sistemdeki en yüksek su sıcaklığı.',
        unit: '°C',
        typicalRange: '70 - 95 °C',
        exampleValue: '80',
        whereToFind: 'Kazan maksimum sıcaklık ayarından.',
      ),
      InputHelp(
        fieldKey: 'static_pressure',
        title: 'Statik Basınç',
        description: 'Sistemin en yüksek noktasındaki statik basınç.',
        unit: 'bar',
        typicalRange: '0.5 - 4 bar',
        exampleValue: '1.5',
        whereToFind: 'Bina yüksekliği / 10 = bar.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Su Hacmi': '1188 L',
        'Maks. Sıcaklık': '80 °C',
        'Statik Basınç': '0.5 bar',
      },
      resultSummary: 'Genleşme: 42.2 L, Tank: ~85 L',
    ),
    assumptions: [
      'Suyun genleşme katsayısı sıcaklığa göre tablolardan alınır.',
      'Tank ön basıncı statik basınca eşit olmalıdır.',
      'Emniyet ventili genelde 2-3 bar ayarlanır.',
      'Tesisat su hacmi: kW × katsayı (Yerden=19.8, Panel=9.4, Çelik=16, Döküm=12).',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Genleşme Hacmi: Ve = V × n

n: Genleşme katsayısı (%)
- 10°C→80°C: %2.9
- 10°C→90°C: %3.6

Tank Hacmi: Vt = Ve / [(Pf/(Pf+1)) - (Po/(Po+1))]

Po: Ön basınç (bar)
Pf: Final (emniyet) basıncı (bar)

Tesisat Su Hacmi (Yaklaşık):
V = P(kW) × katsayı
Yerden Isıtma: 19.8 L/kW
Panel Radyatör: 9.4 L/kW
Çelik Radyatör: 16 L/kW
Döküm Radyatör: 12 L/kW
''',
      tableData: [
        '10→60°C: %1.7',
        '10→70°C: %2.3',
        '10→80°C: %2.9',
        '10→90°C: %3.6',
        '10→95°C: %4.0',
        '---',
        '6 kW: 4 L (0.5 bar)',
        '12 kW: 8-12 L',
        '24 kW: 18-25 L',
        '50 kW: 35-50 L',
        '100 kW: 80-110 L',
        '165 kW: 110-180 L',
      ],
    ),
  );

  // ============================================
  // KAZAN GENLEŞME TANKI
  // ============================================
  static const _boilerExpansionTankArticle = HelpArticle(
    id: 'boiler_expansion_tank',
    title: 'Kazan Genleşme Tankı',
    quickSummary: 'Kazan tesisatı için özel genleşme tankı hesabı yapar.',
    howToUse: [
      'Kazan kapasitesini girin.',
      'Sistem su hacmini hesaplatın veya girin.',
      'Basınç değerlerini belirtin.',
      'Uygun tank hacmini görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'boiler_capacity',
        title: 'Kazan Kapasitesi',
        description: 'Kazan nominal gücü.',
        unit: 'kW',
        typicalRange: '20 - 2000 kW',
        exampleValue: '100',
        whereToFind: 'Kazan etiketinden veya hesaptan.',
      ),
      InputHelp(
        fieldKey: 'water_volume',
        title: 'Sistem Su Hacmi',
        description: 'Tesisattaki toplam su miktarı.',
        unit: 'Litre',
        typicalRange: '10-15 L/kW',
        exampleValue: '1000',
        whereToFind: 'Kazan kW × 10-15 yaklaşık değer.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Kazan': '60 kW',
        'Isıtma Tipi': 'Yerden Isıtma',
      },
      resultSummary: 'Su Hacmi: 1188 L, Genleşme: 42.2 L, Tank: ~85 L',
    ),
    assumptions: [
      'Tesisat su hacmi: kW × katsayı (Isıtma tipine göre değişir).',
      'Emniyet ventili 2-3 bar ayarlanır.',
      'Açma basıncı = Emniyet + 0.5 bar.',
      'Statik basınç: Bina yüksekliği / 10 = bar.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Tesisat Su Hacmi:
V = P(kW) × katsayı

Isıtma Tipi Katsayıları:
- Yerden Isıtma: 19.8 L/kW
- Panel Radyatör: 9.4 L/kW
- Çelik Radyatör: 16 L/kW
- Döküm Radyatör: 12 L/kW

Genleşme: Ve = V × 0.029 (10→80°C) veya V × 0.036 (10→90°C)

Tank = Ve × (Pf+1) / (Pf − Po)
Po: Statik basınç (bar)
Pf: Emniyet basıncı (bar)
''',
      tableData: [
        'Yerden Isıtma: 19.8 L/kW',
        'Panel Radyatör: 9.4 L/kW',
        'Çelik Radyatör: 16 L/kW',
        'Döküm Radyatör: 12 L/kW',
      ],
    ),
  );

  // ============================================
  // RADYATÖR HESABI
  // ============================================
  static const _radiatorCalcArticle = HelpArticle(
    id: 'radiator_calc',
    title: 'Radyatör Hesabı',
    quickSummary:
        'Oda ısı kaybına göre radyatör tipi ve dilim sayısını hesaplar.',
    howToUse: [
      'Oda boyutlarını girin.',
      'Dış duvar ve pencere alanlarını belirtin.',
      'Radyatör tipini seçin (Panel, Döküm vb.).',
      'Dilim/panel sayısını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'room_dimensions',
        title: 'Oda Boyutları',
        description: 'Odanın en, boy ve yüksekliği.',
        unit: 'm',
        typicalRange: '3×4×2.8 m',
        exampleValue: '4×5×2.8',
        whereToFind: 'Mimari plandan.',
      ),
      InputHelp(
        fieldKey: 'radiator_type',
        title: 'Radyatör Tipi',
        description: 'Panel, döküm veya alüminyum tipi.',
        unit: '-',
        typicalRange: 'Panel 11, 22, 33 / Döküm',
        exampleValue: 'Panel Tip 22',
        whereToFind: 'Tasarımcı tercihine göre.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Oda Alanı': '45 m²',
        'Yükseklik': '2.5 m',
        'Tip': 'Panel 22 (h:600mm)',
      },
      resultSummary: 'Isı Kaybı: 5625 kcal/h (6542 W), Radyatör: 3.73 m',
    ),
    assumptions: [
      'Standart iç sıcaklık 20°C kabul edilir.',
      'Gidiş/Dönüş: 75/65°C standart değerler.',
      'Pencere altı montaj için boy düzeltmesi yapılır.',
      'Isıl değer bölge, kat tipi ve izolasyon durumuna göre değişir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Isı Kaybı: Q = Hacim × Özgül Isı (kcal/h·m³)

Hacim = Alan × Yükseklik

Radyatör Metrajı = Q / (Birim Isıl Güç)
- Tip 22 (h:600mm): 1509 kcal/h per metre (75/65°C)

Isıl Güç (W) = kcal/h × 1.163
''',
      tableData: [
        'Tip 22 (600mm): 1509 kcal/h/m (75/65°C)',
        '---',
        '1.Bölge Ara Kat İzolasyonlu Korunmalı: 1912 kcal/h·m³',
        '1.Bölge Ara Kat İzolasyonsuz Serbest: 3937 kcal/h·m³',
        '2.Bölge Ara Kat İzolasyonlu Korunmalı: 2250 kcal/h·m³',
        '2.Bölge Ortalama: 2362–5062 kcal/h·m³',
        '3.Bölge Ortalama: 3037–5962 kcal/h·m³',
        '4.Bölge Ortalama: 3600–7200 kcal/h·m³',
      ],
    ),
  );

  // ============================================
  // TEMİZ SU GENLEŞME TANKI
  // ============================================
  static const _cleanWaterExpansionArticle = HelpArticle(
    id: 'clean_water_expansion',
    title: 'Temiz Su Genleşme Tankı Hesabı',
    quickSummary:
        'Boyler hacmi ve işletme basınçlarına göre kapalı tip genleşme kabı hacmini hesaplar.',
    howToUse: [
      'Boyler hacmini litre olarak girin.',
      'İşletme alt (min) ve üst (max/emniyet) basınçlarını girin.',
      'Hesapla butonuna basarak genleşme miktarını ve tank hacmini görün.',
      'Tank Seçim Tablosu sekmesinden hazır tablolara bakabilirsiniz.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'cwet_boyler_hacmi',
        title: 'Boyler Hacmi',
        description: 'Sistemdeki boylerin toplam su hacmi.',
        unit: 'Litre',
        typicalRange: '100 - 5000 L',
        exampleValue: '2000',
        whereToFind: 'Boyler etiketinden veya proje listesinden.',
      ),
      InputHelp(
        fieldKey: 'cwet_alt_basinc',
        title: 'İşletme Alt Basıncı',
        description:
            'Sistemin çalışacağı minimum basınç (statik basınçtan yüksek olmalıdır).',
        unit: 'bar',
        typicalRange: '2 - 6 bar',
        exampleValue: '5',
        whereToFind: 'Hidrofor alt basıncı veya şebeke basıncı.',
      ),
      InputHelp(
        fieldKey: 'cwet_ust_basinc',
        title: 'İşletme Üst Basıncı',
        description:
            'Sistemin ulaşacağı maksimum basınç (emniyet ventil ayarı).',
        unit: 'bar',
        typicalRange: '4 - 10 bar',
        exampleValue: '8',
        whereToFind: 'Emniyet ventili ayar değeri.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Boyler Hacmi': '2000 L',
        'Alt Basınç': '5 bar',
        'Üst Basınç': '8 bar',
      },
      resultSummary: 'Genleşme Miktarı: 43.40 L, Tank Hacmi: 130.20 L',
    ),
    assumptions: [
      'Suyun genleşme katsayısı sabit 0.0217 kabul edilir (10°C -> 60°C).',
      'Tank ön gaz basıncı, işletme alt basıncına eşit kabul edilir.',
      'Tank verimi (n) basınçlara göre hesaplanır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Genleşme Miktarı (Vg) = Vb × k
    
Vb: Boyler Hacmi (L)
k: Genleşme katsayısı (0.0217)

Tank Hacmi (Vt) = Vg / [(Pu+1 - (Pa+1)) / (Pu+1)]

veya basitleştirilmiş hali:
Vt = Vg × (Pu + 1) / (Pu - Pa)

Pa: Alt Basınç (bar)
Pu: Üst Basınç (bar)
''',
      tableData: [
        '6 bar: 100L→8L, 200L→25L, 500L→80L',
        '8 bar: 100L→8L, 300L→18L, 500L→35L',
        '10 bar: 100L→8L, 300L→12L, 500L→25L',
        'Not: Basınç Düşürücü 4 bar olarak ayarlanmalı.',
      ],
    ),
  );

  // ============================================
  // BOYLER HESABI
  // ============================================
  static const _boylerHesabiArticle = HelpArticle(
    id: 'boyler_hesabi',
    title: 'Boyler Hesabı',
    quickSummary:
        'Bina türü ve kullanma yeri bazlı sıcak su boyler kapasitesi, ısıtma yükü ve pompa debisi hesabı.',
    howToUse: [
      'Bina Türü seçin (Konut, Apartman, Hastane, Otel vb.).',
      'Görünen kullanma yerlerinin adetlerini girin.',
      'Eş zaman faktörü ve depolama katsayısını ayarlayın.',
      'Sıcaklık farkı (Δt) seçimi yapın.',
      'Hesapla butonuna basarak sonuçları görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'boyler_bina_turu',
        title: 'Bina Türü',
        description:
            'Kullanma yeri debi değerlerini ve eş zaman faktörünü belirler.',
        unit: '—',
        typicalRange: 'Konut, Apartman, Hastane, Otel, Fabrika, Okul',
        exampleValue: 'Konut (Özel)',
        whereToFind: 'Proje tanımından.',
      ),
      InputHelp(
        fieldKey: 'boyler_lavabo',
        title: 'Kullanma Yeri Adetleri',
        description:
            'Lavabo, banyo, duş, eviye, çamaşır ve bulaşık makinesi sayıları.',
        unit: 'Adet',
        typicalRange: '0 - 100+',
        exampleValue: 'Lavabo:5, Duş:3, Eviye:1',
        whereToFind: 'Mimari projeden.',
      ),
      InputHelp(
        fieldKey: 'boyler_es_zaman',
        title: 'Eş Zaman Kullanım Faktörü',
        description:
            'Aynı anda kaç noktanın kullanılacağının oranı. Apartmanda daire sayısına göre tablodan seçilir.',
        unit: '—',
        typicalRange: '0.25 - 1.0',
        exampleValue: '0.3',
        whereToFind: 'Bina türüne göre otomatik atanır.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Bina Türü': 'Konut (Özel)',
        'Lavabo': '5, Duş: 3, Eviye: 1',
        'Eş Zaman': '0.3, Δt: 45°C-10°C',
      },
      resultSummary: 'Debi: 932.5 lt/h, Isıtma: 9791.25 kcal/h (11.39 kW)',
    ),
    assumptions: [
      'Kullanma yeri debileri DIN ve Türk standartlarına göre belirlenmiştir.',
      'Eş zaman faktörü bina türüne göre sabit veya daire sayısına göre tablodandır.',
      'Serpantin yüzeyi 17 kW/m² ısı transfer katsayısıyla hesaplanır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Genel Toplam = Σ(adet × debi)
Sıcak Su = Toplam × Eş Zaman Faktörü
Isıtma = Δt × Sıcak Su (kcal/h)
Isıtma (kW) = kcal / 860
Serpantin = kW / 17 (m²)
Depolama = Sıcak Su × Depolama Katsayısı
Pompa Debi = Sıcak Su / 1000 (m³/h)
Re-Sirk = Pompa × Devir Sayısı
''',
      tableData: [
        'Konut: Eş Zaman 0.30, Depolama 0.70',
        'Apartman: Eş Zaman tablo, Depolama 1.25',
        'Hastane: Eş Zaman 0.25, Depolama 0.60',
        'Otel: Eş Zaman 0.25, Depolama 0.80',
        'Fabrika: Eş Zaman 0.40, Depolama 1.00',
        'Okul(Yatılı): Eş Zaman 0.40, Depolama 1.00',
        '---',
        'Daire Eş Zaman: 1→1.00, 5→0.55, 10→0.45',
        'Daire Eş Zaman: 20→0.38, 60→0.30, 100→0.30',
        'Re-Sirkülasyon devri: 3 kere/saat',
      ],
    ),
  );

  // ============================================
  // KAZAN BORU ÇAPI
  // ============================================
  static const _boilerPipeCalcArticle = HelpArticle(
    id: 'boiler_pipe_calc',
    title: 'Kazan Boru Çapı Hesabı',
    quickSummary:
        'Kazan kapasitesine göre kazan bağlantı boru çaplarını belirler.',
    howToUse: [
      'Kazan kapasitesini girin.',
      'Gidiş/Dönüş sıcaklık farkını belirtin.',
      'Boru malzemesini seçin.',
      'Uygun boru çaplarını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'boiler_power',
        title: 'Kazan Gücü',
        description: 'Kazan nominal termal gücü.',
        unit: 'kW',
        typicalRange: '20 - 2000 kW',
        exampleValue: '150',
        whereToFind: 'Kazan etiketinden.',
      ),
      InputHelp(
        fieldKey: 'delta_t',
        title: 'ΔT',
        description: 'Gidiş-dönüş sıcaklık farkı.',
        unit: '°C',
        typicalRange: '10 - 20 °C',
        exampleValue: '20',
        whereToFind: 'Standart: 80/60°C için 20°C.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Güç': '150 kW',
        'ΔT': '20 °C',
      },
      resultSummary: 'Debi: 6.4 m³/h, Boru: DN50',
    ),
    assumptions: [
      'Akış hızı maksimum 1.5 m/s kabul edilir.',
      'Çelik boru standart çapları kullanılır.',
      'Basınç kaybı bu hesapta dahil değildir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Debi: Q = P / (1.163 × ΔT)

P: Güç (kW)
ΔT: Sıcaklık farkı (°C)

Boru Çapı: d = √(4Q / πv)

v: Maksimum hız (1.5 m/s)
''',
      tableData: [
        '< 50 kW: DN32',
        '50-100 kW: DN40',
        '100-200 kW: DN50',
        '200-400 kW: DN65',
        '400-700 kW: DN80',
      ],
    ),
  );

  // ============================================
  // BİRİM ÇEVİRİCİ
  // ============================================
  static const _unitConverterArticle = HelpArticle(
    id: 'unit_converter',
    title: 'Birim Çevirici',
    quickSummary:
        'Tesisat mühendisliğinde kullanılan birimleri birbirine çevirir.',
    howToUse: [
      'Kategori seçin (Basınç, Debi, Güç vb.).',
      'Kaynak birimi ve değeri girin.',
      'Hedef birimi seçin.',
      'Dönüştürülmüş değeri görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'category',
        title: 'Kategori',
        description: 'Çevrilecek birim kategorisi.',
        unit: '-',
        typicalRange: 'Basınç, Debi, Güç, Uzunluk',
        exampleValue: 'Basınç',
        whereToFind: '-',
      ),
      InputHelp(
        fieldKey: 'value',
        title: 'Değer',
        description: 'Çevrilecek sayısal değer.',
        unit: '-',
        typicalRange: 'Herhangi bir pozitif sayı',
        exampleValue: '10',
        whereToFind: '-',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Kategori': 'Basınç',
        'Değer': '10 bar',
      },
      resultSummary: '10 bar = 1000 kPa = 145 psi',
    ),
    assumptions: [
      'Standart dönüşüm faktörleri kullanılır.',
      'Hassasiyet 4 ondalık haneye kadardır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Dönüşüm Faktörleri:

Basınç:
1 bar = 100 kPa = 14.5 psi = 10.2 mSS
1 atm = 1.013 bar = 101325 Pa = 760 mmHg

Debi:
1 m³/h = 16.67 L/dak = 0.278 L/s
1 m³/h = 4.4 GPM

Güç:
1 kW = 860 kcal/h = 3412 BTU/h
1 HP(BG) = 0.7355 kW = 735.5 W

Isı:
1 kcal = 4186 J
20640 kcal/h = 24 kW

Sıcaklık:
°F = °C × 1.8 + 32
K = °C + 273.15
''',
      tableData: [
        'Basınç: 1 atm=1.013 bar=760 mmHg',
        'Debi: 1 m³/h=16.67 L/dak',
        'Güç: 1 HP=0.7355 kW',
        'Isı: 1 kcal=4186 J',
      ],
    ),
  );

  // ============================================
  // PRATİK YERDEN ISITMA (BASİT)
  // ============================================
  static const _practicalFloorHeatingSimpleArticle = HelpArticle(
    id: 'practical_floor_heating_simple',
    title: 'Pratik Yerden Isıtma (Basit)',
    quickSummary:
        'Isıtılacak alana göre yerden ısıtma boru metrajı, kolektör sayısı ve ısı kapasitesini hesaplar.',
    howToUse: [
      'Isıtılacak alan m² değerini girin.',
      'Boru aralığını (Modülasyon) seçin (7.5, 15, 20, 22.5, 30, 37.5 cm).',
      '1 kolektör ağzının max boru metrajını girin (standart 80m).',
      'Kullanılacak kolektör ağız sayısını girin.',
      'Hesapla butonuna basarak sonuçları görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'area',
        title: 'Isıtılacak Alan A (m²)',
        description:
            'Yerden ısıtma uygulanacak net döşeme alanı. Duvar altları, mobilya altları hariç.',
        unit: 'm²',
        typicalRange: '10 - 500 m²',
        exampleValue: '100',
        whereToFind: 'Mimari kat planından ölçülerek.',
      ),
      InputHelp(
        fieldKey: 'spacing',
        title: 'Modülasyon / Boru Aralığı s (cm)',
        description:
            'İki boru ekseni arasındaki mesafe. Düşük aralık = daha fazla boru = daha yüksek ısı kapasitesi.',
        unit: 'cm',
        typicalRange: '7.5 - 37.5 cm',
        exampleValue: '22.5',
        whereToFind: 'Isı kaybı hesabına göre veya standart 15-22.5 cm.',
      ),
      InputHelp(
        fieldKey: 'max_length',
        title: '1 Kolektör Ağzının Max Boru Metrajı (Lmax)',
        description:
            'Tek bir devrenin maksimum boru uzunluğu. 80m üzeri basınç kaybı sorunlarına yol açar.',
        unit: 'm',
        typicalRange: '60 - 100 m',
        exampleValue: '80',
        whereToFind: 'Üretici kataloglarından veya standart 80m.',
      ),
      InputHelp(
        fieldKey: 'collector_ports',
        title: 'Kullanılacak Kolektör Ağız Sayısı (P)',
        description:
            'Seçilen kolektörün devre çıkış sayısı. Yaygın kolektörler 2-12 ağızlıdır.',
        unit: 'Adet',
        typicalRange: '2 - 12',
        exampleValue: '8',
        whereToFind: 'Kolektör kataloglarından.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Alan': '100 m²',
        'Boru Aralığı': '22.5 cm',
        'Lmax': '80 m',
        'Kolektör Ağız': '8',
      },
      resultSummary:
          'm/m²: 4.4, Boru: 444m, Kapasite: 5.2kW, Devre boyu: 55.6m',
    ),
    assumptions: [
      'Standart PEX boru çapı 16mm kabul edilir.',
      'Şap kalınlığı 4cm kabul edilir.',
      'Lineer ısı transferi qLin = 11.75 W/m kabul edilir.',
      'Sistem verimi η = 0.95 kabul edilir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''m²'ye Boru Metrajı:
m/m² = 100 / s_cm

Toplam Boru Uzunluğu:
L = A × (100 / s)

Devre Boyu:
Ldevre = L / P

Gerekli Minimum Kolektör Ağzı:
Pmin = ceil(L / Lmax)

Isı Kapasitesi:
Q_W = L × qLin (qLin ≈ 11.75 W/m)
Q_ortam = Q_W × η (η ≈ 0.95)
Q_kcal/h = Q_ortam × 0.86

Uyarı Koşulu:
Eğer Ldevre > Lmax veya P < Pmin ise
"Devre boyu Lmax'i aşıyor" uyarısı gösterilir.
''',
      tableData: [
        's=7.5cm → 13.3 m/m², 148.8 W/m²',
        's=15cm → 6.7 m/m², 74.4 W/m²',
        's=20cm → 5.0 m/m², 55.8 W/m²',
        's=22.5cm → 4.4 m/m², 49.6 W/m²',
        's=30cm → 3.3 m/m², 37.2 W/m²',
        's=37.5cm → 2.7 m/m², 29.8 W/m²',
      ],
    ),
  );

  // ============================================
  // GENİŞLETİLMİŞ YERDEN ISITMA
  // ============================================
  static const _floorHeatingExtendedArticle = HelpArticle(
    id: 'floor_heating_extended',
    title: 'Genişletilmiş Yerden Isıtma Hesabı',
    quickSummary:
        'Isıtılacak alana göre boru metrajı, ısı kapasitesi, kolektör adedi ve tesisat su hacmini detaylı olarak hesaplar. Basit ve Mühendis olmak üzere iki mod sunar.',
    howToUse: [
      'Isıtılacak alan değerini m² cinsinden girin.',
      'm/m² (metrekare başına boru) oranını seçin. Düşük değer = fazla boru = yüksek kapasite.',
      'Kullanacağınız kolektörün ağız sayısını seçin (7-12 arası).',
      'Boru çapını seçin (Ø16 veya Ø17 mm).',
      '"Hesapla" butonuna basarak sonuçları görün.',
      'Mühendis modunda: W/m, Lmax, kcal faktörü gibi gelişmiş parametreleri ayarlayabilir, çoklu kat ve kolektör tanımlayabilirsiniz.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'area',
        title: 'Isıtılacak Alan (m²)',
        description:
            'Yerden ısıtma uygulanacak net döşeme alanı. Duvarlar, sabit donatılar hariç tutulmalıdır.',
        unit: 'm²',
        typicalRange: '20 - 500 m²',
        exampleValue: '100',
        whereToFind: 'Mimari kat planından net alan hesaplanarak.',
      ),
      InputHelp(
        fieldKey: 'm_per_m2',
        title: 'm/m² (Boru Yoğunluğu)',
        description:
            'Her metrekare alana döşenecek boru uzunluğu. Düşük değer daha seyrek döşeme, yüksek değer daha yoğun döşeme anlamına gelir.',
        unit: 'm/m²',
        typicalRange: '5 - 10 m/m²',
        exampleValue: '7',
        whereToFind:
            'Tasarım tercihine göre. Standart konut: 6-7, yüksek performans: 8-10.',
      ),
      InputHelp(
        fieldKey: 'collector_outlets',
        title: 'Kolektör Ağız Sayısı',
        description:
            'Kullanılacak kolektörün devre çıkış sayısı. Her ağız bir devreye boru götürür.',
        unit: 'Adet',
        typicalRange: '7 - 12',
        exampleValue: '9',
        whereToFind: 'Kolektör üretici kataloglarından.',
      ),
      InputHelp(
        fieldKey: 'pipe_diameter',
        title: 'Boru Çapı',
        description:
            'Yerden ısıtma borusunun dış çapı. 16mm daha yaygın, 17mm bazı sistemlerde tercih edilir.',
        unit: 'mm',
        typicalRange: '16 - 17 mm',
        exampleValue: '17',
        whereToFind: 'Proje şartnamesinden veya üretici önerisinden.',
      ),
      InputHelp(
        fieldKey: 'w_per_m',
        title: 'W/m (Lineer Isı Transferi)',
        description:
            'Borunun her metresinin ortama verdiği ısı gücü. Şap kalınlığı ve su sıcaklığına bağlıdır.',
        unit: 'W/m',
        typicalRange: '10 - 15 W/m',
        exampleValue: '12.5',
        whereToFind:
            'Üretici teknik verileri veya yerden ısıtma hesap tabloları.',
      ),
      InputHelp(
        fieldKey: 'lmax',
        title: 'Lmax (Maks. Devre Boyu)',
        description:
            'Tek bir devrenin izin verilen maksimum boru uzunluğu. Aşılması durumunda basınç kaybı ve dengeleme sorunları oluşur.',
        unit: 'm',
        typicalRange: '60 - 100 m',
        exampleValue: '80',
        whereToFind:
            'Standart 80m kabul edilir. Bazı sistemlerde 100m\'e kadar çıkabilir.',
      ),
      InputHelp(
        fieldKey: 'kcal_factor',
        title: 'kcal Dönüşüm Faktörü',
        description:
            'kW\'dan kcal/h\'e dönüşüm katsayısı. Standart değer 860\'tır.',
        unit: 'kcal/(kW·h)',
        typicalRange: '860',
        exampleValue: '860',
        whereToFind: 'Fiziksel sabit, değiştirmeye gerek yoktur.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Alan': '100 m²',
        'm/m²': '7',
        'Kolektör Ağzı': '9',
        'Boru Çapı': 'Ø17 mm',
      },
      resultSummary:
          'Boru: 700m, Güç: 8.75kW, 7525 kcal/h, 5 Kolektör, Su: 15.9L',
    ),
    assumptions: [
      'Standart lineer ısı transferi 12.5 W/m kabul edilir.',
      'Maksimum devre boyu 80m kabul edilir.',
      'Boru iç çapı: Ø17mm için 14mm, Ø16mm için 13mm hesaplanır.',
      'Su hacmi π×r²×L formülü ile hesaplanır.',
      'Kolektör adedi = Toplam boru / (Lmax × Ağız sayısı) formülünden türetilir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''TEMEL FORMÜLLER:

Toplam Boru Uzunluğu:
L = Alan × (m/m²)

Isı Kapasitesi:
Q (kW) = L × W/m / 1000
Q (kcal/h) = Q (kW) × kcal_faktörü

Gerekli Kolektör Ağzı:
P_min = ceil(L / Lmax)

Kolektör Adedi:
K = ceil(P_min / Ağız_sayısı)

Tesisat Su Hacmi:
V (L) = π × (d_iç/2)² × L × 1000
  d_iç: Ø16mm için 13mm, Ø17mm için 14mm

UYARI KOŞULLARI:
- Eğer L / Seçilen_Ağız > Lmax → Devre boyu uyarısı
- Eğer Gerekli_Ağız > Seçilen_Toplam_Ağız → Kapasite uyarısı
''',
      tableData: [
        'm/m²=5 → ~55 W/m² kapasite',
        'm/m²=6 → ~66 W/m² kapasite',
        'm/m²=7 → ~77 W/m² kapasite (standart)',
        'm/m²=8 → ~88 W/m² kapasite',
        'm/m²=10 → ~110 W/m² kapasite (yüksek)',
        'Ø16mm iç çap: 13mm → 0.133 L/m',
        'Ø17mm iç çap: 14mm → 0.154 L/m',
      ],
    ),
  );

  // ============================================
  // HAVALANDIRMA - DAVLUMBAZ HESABI
  // ============================================
  static const _davlumbazArticle = HelpArticle(
    id: 'davlumbaz',
    title: 'Davlumbaz Hesabı',
    quickSummary:
        'Davlumbazın alın çevresi, toplama hızı ve mesafeye göre gerekli egzoz hava debisini hesaplar.',
    howToUse: [
      'Davlumbazın alın çevresini (Ux) girin.',
      'İstenen toplama hızını (Vx) girin (Genelde 0.1 - 0.25 m/s).',
      'Davlumbaz ile ocak/masa arasındaki mesafeyi (A) girin.',
      'Sonuç ekranında gerekli debiyi görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'davlumbaz_ux',
        title: 'Alın Çevresi (Ux)',
        description: 'Davlumbazın açık olan kenarlarının toplam uzunluğu.',
        unit: 'm',
        typicalRange: '1.0 - 5.0',
        exampleValue: '1.4',
        whereToFind: 'Davlumbaz ölçülerinden.',
      ),
      InputHelp(
        fieldKey: 'davlumbaz_vx',
        title: 'Toplama Hızı (Vx)',
        description: 'Kirletici kaynağın yakalanması için gereken hava hızı.',
        unit: 'm/s',
        typicalRange: '0.1 (Hafif) - 0.5 (Ağır)',
        exampleValue: '0.1',
        whereToFind: 'Standartlardan veya literatürden.',
      ),
      InputHelp(
        fieldKey: 'davlumbaz_a',
        title: 'Mesafe (A)',
        description:
            'Davlumbaz alt kotu ile pişirme yüzeyi arasındaki dikey mesafe.',
        unit: 'm',
        typicalRange: '0.6 - 1.2',
        exampleValue: '0.65',
        whereToFind: 'Montaj detayından.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Ux': '1.4 m',
        'Vx': '0.1 m/s',
        'A': '0.65 m',
      },
      resultSummary: 'Debi: 655.2 m³/h (0.182 m³/s)',
    ),
    assumptions: [
      'Hava yoğunluğu standart kabul edilmiştir.',
      'Sızıntı kayıpları dahil edilmemiştir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Q (m³/s) = 2 × A × Ux × Vx
Q (m³/h) = Q (m³/s) × 3600''',
      tableData: [],
    ),
  );

  // ============================================
  // HAVALANDIRMA - KANAL KESİT HESABI
  // ============================================
  static const _ductSectionArticle = HelpArticle(
    id: 'duct_section',
    title: 'Kanal Kesit Hesabı',
    quickSummary:
        'Verilen hava debisi ve hız değerine göre gerekli kanal kesit alanını ve eşdeğer yuvarlak/kare/dikdörtgen ölçülerini hesaplar.',
    howToUse: [
      'Taşınacak hava debisini (Q) girin.',
      'Kanal içindeki hava hızını (V) seçin.',
      '(Opsiyonel) Dikdörtgen kanal için bilinen bir kenar uzunluğunu girin.',
      'Uygulama gerekli alanı ve farklı kesit tipleri için ölçüleri hesaplar.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'duct_flow',
        title: 'Hava Debisi (Q)',
        description: 'Kanaldan geçecek hava miktarı.',
        unit: 'm³/h',
        typicalRange: '100 - 50000',
        exampleValue: '1000',
        whereToFind: 'Mahal ihtiyacından.',
      ),
      InputHelp(
        fieldKey: 'duct_velocity',
        title: 'Hava Hızı (V)',
        description: 'Kanal içindeki maximum hava hızı.',
        unit: 'm/s',
        typicalRange: '3 - 10 (Konfor: 3-5, Endüstriyel: 6-10)',
        exampleValue: '5',
        whereToFind: 'Tasarım kriterlerinden.',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Debi': '630 m³/h',
        'Hız': '4.3 m/s',
      },
      resultSummary: 'Alan: 0.0407 m², Çap: Ø228 mm, Kare: 202x202 mm',
    ),
    assumptions: [
      'Sürtünme kayıpları ihmal edilmiştir.',
      'Dikdörtgen kanal hesabı için eş alan yöntemi kullanılır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Alan (A) = Q (m³/h) / (V (m/s) × 3600)
Yuvarlak Çap (d) = √ (4 × A / π) × 1000 (mm)
Kare Kenar (a) = √ A × 1000 (mm)''',
      tableData: [
        'Hız Sınırları (Önerilen):',
        'Ana Kanal (Konfor): 6-8 m/s',
        'Branşman (Konfor): 3-5 m/s',
        'Endüstriyel: 8-12 m/s',
      ],
    ),
  );

  // ============================================
  // HAVALANDIRMA - ISI GERİ KAZANIM
  // ============================================
  static const _heatRecoveryArticle = HelpArticle(
    id: 'heat_recovery',
    title: 'Isı Geri Kazanım Cihazı',
    quickSummary:
        'Mahal boyutları ve hava değişim katsayısına göre gerekli taze hava debisini ve ısıtıcı kapasitesini hesaplar.',
    howToUse: [
      'Oda boyutlarını (En, Boy, Yükseklik) girin.',
      'Saatteki hava değişim sayısını girin.',
      'Dış ortam ve istenen üfleme sıcaklıklarını girin.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'hr_dims',
        title: 'Mahal Boyutları',
        description: 'Odanın en, boy ve yükseklik ölçüleri.',
        unit: 'm',
        typicalRange: '-',
        exampleValue: '8 x 5 x 3',
        whereToFind: 'Mimari proje.',
      ),
      InputHelp(
        fieldKey: 'hr_air_change',
        title: 'Hava Değişim Sayısı',
        description: 'Oda havasının saatte kaç kez değişeceği.',
        unit: '1/h',
        typicalRange: '2 - 20',
        exampleValue: '10',
        whereToFind: 'Standartlardan (Tablo verilir).',
      ),
    ],
    exampleScenario: ExampleScenario(
      inputs: {
        'Boyutlar': '8x5x3 m (120 m³)',
        'Değişim': '10 1/h',
        'ΔT': '10°C (10°C -> 20°C)',
      },
      resultSummary: 'Debi: 1200 m³/h, Isıtıcı: ~3.96 kW',
    ),
    assumptions: [
      'Hava yoğunluğu 1.2 kg/m³, ısınma ısısı 1.0 kJ/kgK kabulü ile.',
      'Isıtıcı verimi %100 kabul edilmiştir (Elektrikli).',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Hacim (V) = En × Boy × Yük
Debi (Q) = V × Değişim Sayısı
Güç (W) = 0.33 × Q × (Tout - Tin)''',
      tableData: [
        'Hava Değişim Katsayıları:',
        'Ofis: 3-6',
        'Toplantı Salonu: 10-15',
        'Tuvalet: 10-15',
        'Mutfak: 8-10',
        'Otopark: 4-6',
        'Sigara Odası: 10-15',
      ],
    ),
  );
  // ============================================
  // ISITMA BORU ÇAPI (HEATING PIPE)
  // ============================================
  static const _heatingPipeDiameterArticle = HelpArticle(
    id: 'boru_capi',
    title: 'Isıtma Boru Çapı Hesabı',
    quickSummary:
        'Isıtma yükü (kcal/h) ve sıcaklık farkına göre boru çapını hesaplar.',
    howToUse: [
      'Hattan geçecek ısı yükünü (kcal/h) girin.',
      'Sıcaklık farkını (ΔT) girin (Radyatör: 20°C, Yerden: 10°C).',
      'Su hızını belirleyin (Genelde 0.5 - 1.0 m/s).',
      'Sonuçta boru iç çapını ve debiyi görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'load',
        title: 'Isı Yükü',
        description: 'Boru hattının taşıyacağı ısı kapasitesi.',
        unit: 'kcal/h',
        typicalRange: '1000 - 1.000.000 kcal/h',
        exampleValue: '10000',
        whereToFind: 'Isı kaybı hesabından.',
      ),
      InputHelp(
        fieldKey: 'delta_t',
        title: 'ΔT (Sıcaklık Farkı)',
        description: 'Gidiş ve dönüş suyu sıcaklık farkı.',
        unit: '°C',
        typicalRange: '10 - 20°C',
        exampleValue: '20',
        whereToFind: 'Sistem tasarım kriteri.',
      ),
      InputHelp(
        fieldKey: 'velocity',
        title: 'Su Hızı',
        description: 'Borudaki suyun akış hızı.',
        unit: 'm/s',
        typicalRange: '0.3 - 1.5 m/s',
        exampleValue: '0.8',
        whereToFind: 'Kriter: Küçük çapta düşük, büyük çapta yüksek hız.',
      ),
    ],
    assumptions: [
      'Suyun özgül ısısı ve yoğunluğu standart kabul edilir.',
      'Boru iç pürüzlülüğü ihmal edilmiştir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Debi (m³/h) = Q(kcal/h) / (ΔT × 1000)
Çap (mm) = √((4 × Debi) / (π × v × 3600)) × 1000
''',
    ),
  );

  // ============================================
  // BACA ÇAPI
  // ============================================
  static const _chimneyArticle = HelpArticle(
    id: 'baca_capi',
    title: 'Baca Çapı Hesabı',
    quickSummary: 'Kazan kapasitesi ve yakıt tipine göre baca çapını hesaplar.',
    howToUse: [
      'Kazan kapasitesini girin.',
      'Yakıt tipini seçin (Doğalgaz, Sıvı, Katı).',
      'Baca yüksekliğini belirtin.',
      'Gerekli baca kesitini görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'capacity',
        title: 'Kazan Kapasitesi',
        description: 'Kazanın ısıl gücü.',
        unit: 'kW veya kcal/h',
        typicalRange: '20 - 5000 kW',
        exampleValue: '100',
        whereToFind: 'Kazan etiketi.',
      ),
      InputHelp(
        fieldKey: 'fuel_type',
        title: 'Yakıt Tipi',
        description: 'Kullanılan yakıt cinsi baca gazı miktarını etkiler.',
        unit: '-',
        typicalRange: 'Doğalgaz, Motorin, Kömür',
        exampleValue: 'Doğalgaz',
        whereToFind: 'Kazan tipi.',
      ),
      InputHelp(
        fieldKey: 'height',
        title: 'Baca Yüksekliği',
        description: 'Kazandan baca şapkasına kadar olan dikey mesafe.',
        unit: 'm',
        typicalRange: '3 - 50 m',
        exampleValue: '12',
        whereToFind: 'Mimari kesit.',
      ),
    ],
    assumptions: [
      'Standart deniz seviyesi basıncı kabul edilir.',
      'Ortalama duman gazı sıcaklığı yakıta göre belirlenir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Kesit Hesabı (TSE Standartlarına Yaklaşım):
A = Q / (C × √h)

Q: Kapasite
h: Yükseklik
C: Yakıt katsayısı
''',
    ),
  );

  // ============================================
  // GENLEŞME TANKI SEÇİMİ
  // ============================================
  static const _expansionSelectionArticle = HelpArticle(
    id: 'genlesme_secim',
    title: 'Genleşme Tankı Seçimi',
    quickSummary: 'Sistem özelliklerine göre uygun tank hacmini belirler.',
    howToUse: [
      'Kazan kapasitesini ve sistem tipini girin.',
      'Statik basıncı ve emniyet ventili basıncını girin.',
      'Gerekli tank hacmini görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'capacity',
        title: 'Kapasite',
        description: 'Sistem toplam ısıl gücü.',
        unit: 'kW',
        typicalRange: '10 - 5000 kW',
        exampleValue: '45',
        whereToFind: 'Proje hesabı.',
      ),
      InputHelp(
        fieldKey: 'static_pressure',
        title: 'Statik Basınç',
        description: 'Bina yüksekliğine bağlı hidrostatik basınç.',
        unit: 'bar',
        typicalRange: '1 - 10 bar',
        exampleValue: '1.5',
        whereToFind: 'Bina yüksekliği / 10.',
      ),
    ],
    assumptions: [
      'Panel radyatör su hacmi ortalama 10 L/kW kabul edilir.',
      'Yerden ısıtma su hacmi ortalama 20 L/kW kabul edilir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''V_tank = V_genleşme / Verim
Verim = (P_son - P_ön) / (P_son + 1)
''',
    ),
  );

  // ============================================
  // MODÜLASYON YERDEN ISITMA
  // ============================================
  static const _modulationFloorArticle = HelpArticle(
    id: 'modulasyon_yerden',
    title: 'Yerden Isıtma Modülasyon',
    quickSummary: 'Oda ısı kaybına göre boru döşeme aralığını hesaplar.',
    howToUse: [
      'Oda alanını ve ısı kaybını girin.',
      'İstenen su sıcaklığını ve oda sıcaklığını girin.',
      'Uygun modülasyon aralığını (cm) görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'heat_loss',
        title: 'Isı Kaybı',
        description: 'Odanın ısıtma ihtiyacı.',
        unit: 'W veya kcal/h',
        typicalRange: '100 - 5000 W',
        exampleValue: '1200',
        whereToFind: 'Isı kaybı hesabı.',
      ),
      InputHelp(
        fieldKey: 'area',
        title: 'Net Alan',
        description: 'Boru döşenecek net zemin alanı.',
        unit: 'm²',
        typicalRange: '5 - 100 m²',
        exampleValue: '15',
        whereToFind: 'Mimari plan.',
      ),
    ],
    assumptions: [
      'Boruların şap içi derinliği standart kabul edilir.',
      'Yüzey dirençleri tipik parke/seramik değerleridir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''q (W/m²) = Q_kayıp / A_net
Modülasyon, q değerini sağlayacak şekilde tablodan seçilir.
''',
    ),
  );

  // ============================================
  // REHAU MALZEME
  // ============================================
  static const _rehauMaterialArticle = HelpArticle(
    id: 'rehau_malzeme',
    title: 'Rehau Malzeme Listesi',
    quickSummary:
        'Yerden ısıtma projesi için yaklaşık malzeme metrajı çıkarır.',
    howToUse: [
      'Toplam uygulama alanını girin.',
      'Ortalama modülasyon aralığını seçin.',
      'Kollektör sayısını girin.',
      'Tahmini boru, strafor ve kenar bandı miktarını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'total_area',
        title: 'Toplam Alan',
        description: 'Uygulama yapılacak brüt alan.',
        unit: 'm²',
        typicalRange: '50 - 5000 m²',
        exampleValue: '120',
        whereToFind: 'Proje toplamı.',
      ),
      InputHelp(
        fieldKey: 'modulation',
        title: 'Ort. Modülasyon',
        description: 'Genel boru döşeme sıklığı.',
        unit: 'cm',
        typicalRange: '10, 15, 20 cm',
        exampleValue: '15',
        whereToFind: 'Tasarım tercihi.',
      ),
    ],
    assumptions: [
      'Fire payı %5-10 civarında eklenmelidir.',
      'Boru miktarı modülasyona göre (örn. 15cm için ~6.7 m/m²) hesaplanır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Boru (m) = Alan × (100 / Modülasyon)
Strafor (m²) = Alan × 1.05
Kenar Bandı (m) = Alan × 1.2 (Yaklaşık çevre)
''',
    ),
  );

  // ============================================
  // C-KOLLEKTÖR
  // ============================================
  static const _cCollectorArticle = HelpArticle(
    id: 'c_kollektor',
    title: 'C-Kollektör (Denge Kabı) Hesabı',
    quickSummary: 'Kaskad sistemler için C tipi denge kabı boyutlandırması.',
    howToUse: [
      'Toplam sistem kapasitesini girin.',
      'Primer ve sekonder sıcaklık rejimlerini belirtin.',
      'Kollektör çapını ve denge kabı hacmini görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'system_capacity',
        title: 'Sistem Kapasitesi',
        description: 'Kazanların toplam gücü.',
        unit: 'kW',
        typicalRange: '50 - 2000 kW',
        exampleValue: '300',
        whereToFind: 'Kazan listesi.',
      ),
    ],
    assumptions: [
      'Kollektör içi su hızı < 0.5 m/s olacak şekilde çap seçilir.',
      'Denge kabı 3d kuralına göre boyutlandırılır.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Debi = Q / (c × ΔT)
Çap hesabı düşük hız (0.2-0.5 m/s) kriterine göre yapılır.
''',
    ),
  );

  // ============================================
  // KANAL BASINÇ KAYBI
  // ============================================
  static const _channelPressureArticle = HelpArticle(
    id: 'kanal_basinc',
    title: 'Kanal Basınç Kaybı',
    quickSummary: 'Havalandırma kanalındaki sürtünme kaybını hesaplar.',
    howToUse: [
      'Kanal ölçülerini (En x Yükseklik) veya çapını girin.',
      'Hava debisini girin.',
      'Kanal uzunluğunu belirtin.',
      'Toplam basınç kaybını (Pa) görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'flow',
        title: 'Hava Debisi',
        description: 'Kanaldan geçen hava miktarı.',
        unit: 'm³/h',
        typicalRange: '100 - 50.000 m³/h',
        exampleValue: '5000',
        whereToFind: 'Menfez veya cihaz seçimi.',
      ),
      InputHelp(
        fieldKey: 'dimensions',
        title: 'Kanal Ölçüleri',
        description: 'Dikdörtgen veya dairesel kesit ölçüleri.',
        unit: 'mm',
        typicalRange: '200x200 - 2000x2000',
        exampleValue: '500x400',
        whereToFind: 'Kanal projesi.',
      ),
    ],
    assumptions: [
      'Hava yoğunluğu 1.2 kg/m³ kabul edilir.',
      'Sac pürüzlülüğü 0.15 mm kabul edilir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText:
          '''Eşdeğer Çap (Dikdörtgen): De = 1.3 × (a×b)^0.625 / (a+b)^0.25
Sürtünme Kaybı (Darcy-Weisbach): ΔP = λ × (L/D) × (ρ·v²/2)
''',
    ),
  );

  // ============================================
  // WC FAN HESABI
  // ============================================
  static const _wcFanArticle = HelpArticle(
    id: 'wc_fan',
    title: 'WC Fan Seçimi',
    quickSummary: 'Tuvalet ve banyolar için egzoz fanı kapasitesini belirler.',
    howToUse: [
      'Mahal hacmini (En x Boy x Yükseklik) girin.',
      'Değişim katsayısını seçin (Hava değişim saati).',
      'Kanal uzunluğu varsa ekleyin.',
      'Gerekli fan debisini ve basıncını görün.',
    ],
    inputs: [
      InputHelp(
        fieldKey: 'volume',
        title: 'Hacim',
        description: 'Havalandırılacak alanın hacmi.',
        unit: 'm³',
        typicalRange: '5 - 50 m³',
        exampleValue: '12',
        whereToFind: 'Oda ölçüleri.',
      ),
      InputHelp(
        fieldKey: 'ach',
        title: 'Hava Değişimi',
        description: 'Saatte kaç kez hava değişeceği.',
        unit: 'h⁻¹',
        typicalRange: '10 - 20 (WC için)',
        exampleValue: '15',
        whereToFind: 'Yönetmelik veya konfor kriteri.',
      ),
    ],
    assumptions: [
      'WC için hava değişim katsayısı genelde 10-15 alınır.',
      'Kanal yoksa direkt atış fanı (duvar tipi) seçilir.',
    ],
    engineerDetails: EngineerDetails(
      formulaText: '''Debi (Q) = Hacim (V) × Değişim Sayısı (ACH)
Basınç (Pa) = Kanal Kaybı + Menfez Kaybı
''',
    ),
  );
}
