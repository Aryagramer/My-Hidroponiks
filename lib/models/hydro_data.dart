class HydroData {
  final String mode; // "AUTO" atau "MANUAL"
  final double ph;
  final double tds;
  final double suhu;
  final double cahaya;
  final double tinggiAir;
  final bool pompaAir;
  final bool pompaPhUp;
  final bool pompaPhDown;
  final bool pompaNutrisiA;
  final bool pompaNutrisiB;

  const HydroData({
    this.mode = 'AUTO',
    this.ph = 6.2,
    this.tds = 980,
    this.suhu = 26.0,
    this.cahaya = 12400,
    this.tinggiAir = 18.5,
    this.pompaAir = false,
    this.pompaPhUp = false,
    this.pompaPhDown = false,
    this.pompaNutrisiA = false,
    this.pompaNutrisiB = false,
  });

  factory HydroData.fromJson(Map<String, dynamic> json) {
    return HydroData(
      mode: (json['mode'] ?? 'AUTO').toString().toUpperCase(),
      ph: (json['ph'] ?? 6.2).toDouble(),
      tds: (json['tds'] ?? 0).toDouble(),
      suhu: (json['suhu'] ?? 25.0).toDouble(),
      cahaya: (json['cahaya'] ?? 0).toDouble(),
      tinggiAir: (json['tinggi_air'] ?? 0).toDouble(),
      pompaAir: (json['pompa_air'] ?? 0) == 1,
      pompaPhUp: (json['pompa_ph_up'] ?? 0) == 1,
      pompaPhDown: (json['pompa_ph_down'] ?? 0) == 1,
      pompaNutrisiA: (json['pompa_nutrisi_a'] ?? 0) == 1,
      pompaNutrisiB: (json['pompa_nutrisi_b'] ?? 0) == 1,
    );
  }

  HydroData copyWith({
    String? mode,
    bool? pompaAir,
    bool? pompaPhUp,
    bool? pompaPhDown,
    bool? pompaNutrisiA,
    bool? pompaNutrisiB,
  }) {
    return HydroData(
      mode: mode ?? this.mode,
      ph: ph,
      tds: tds,
      suhu: suhu,
      cahaya: cahaya,
      tinggiAir: tinggiAir,
      pompaAir: pompaAir ?? this.pompaAir,
      pompaPhUp: pompaPhUp ?? this.pompaPhUp,
      pompaPhDown: pompaPhDown ?? this.pompaPhDown,
      pompaNutrisiA: pompaNutrisiA ?? this.pompaNutrisiA,
      pompaNutrisiB: pompaNutrisiB ?? this.pompaNutrisiB,
    );
  }
}

class HydroSetpoint {
  double phMin;
  double phMax;
  double tdsMin;
  double tdsMax;
  double airMinCm;
  int waktuMenit; // Menit dari 00:00 (contoh: 480 = 08:00)

  HydroSetpoint({
    this.phMin = 5.8,
    this.phMax = 6.5,
    this.tdsMin = 800,
    this.tdsMax = 1200,
    this.airMinCm = 12,
    this.waktuMenit = 8 * 60,
  });

  HydroSetpoint copy() => HydroSetpoint(
    phMin: phMin,
    phMax: phMax,
    tdsMin: tdsMin,
    tdsMax: tdsMax,
    airMinCm: airMinCm,
    waktuMenit: waktuMenit,
  );

  String get waktuFormatted {
    final jam = (waktuMenit ~/ 60).toString().padLeft(2, '0');
    final menit = (waktuMenit % 60).toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  Map<String, dynamic> toJson() => {
    'ph_min': double.parse(phMin.toStringAsFixed(1)),
    'ph_max': double.parse(phMax.toStringAsFixed(1)),
    'tds_min': tdsMin.round(),
    'tds_max': tdsMax.round(),
    'air_min_cm': airMinCm.round(),
    'waktu_pemberian': waktuFormatted,
  };
}
