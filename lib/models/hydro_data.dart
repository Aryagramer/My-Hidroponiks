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
    this.tds = 650,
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
  String jadwalMode; // "AUTO" atau "MANUAL"
  int intervalHari; // Jangka waktu hari sekali untuk mode otomatis (1..30)
  DateTime tanggalManual; // Tanggal pemberian untuk mode manual
  String modeCuaca; // "PANAS" (default) atau "DINGIN"

  HydroSetpoint({
    this.phMin = 5.5,
    this.phMax = 6.5,
    this.tdsMin = 600,
    this.tdsMax = 700,
    this.airMinCm = 12,
    this.waktuMenit = 8 * 60,
    this.jadwalMode = 'AUTO',
    this.intervalHari = 1,
    DateTime? tanggalManual,
    this.modeCuaca = 'PANAS',
  }) : tanggalManual =
           tanggalManual ??
           DateTime(
             DateTime.now().year,
             DateTime.now().month,
             DateTime.now().day,
           );

  HydroSetpoint copy() => HydroSetpoint(
    phMin: phMin,
    phMax: phMax,
    tdsMin: tdsMin,
    tdsMax: tdsMax,
    airMinCm: airMinCm,
    waktuMenit: waktuMenit,
    jadwalMode: jadwalMode,
    intervalHari: intervalHari,
    tanggalManual: DateTime(
      tanggalManual.year,
      tanggalManual.month,
      tanggalManual.day,
    ),
    modeCuaca: modeCuaca,
  );

  void terapkanModeCuaca(String modeBaru) {
    modeCuaca = modeBaru;
    if (modeBaru == 'PANAS') {
      tdsMin = 600;
      tdsMax = 700;
    } else {
      tdsMin = 1000;
      tdsMax = 1200;
    }
  }

  String get modeCuacaLabel =>
      modeCuaca == 'PANAS' ? 'Mode Kemarau' : 'Mode Hujan';

  String get waktuFormatted {
    final jam = (waktuMenit ~/ 60).toString().padLeft(2, '0');
    final menit = (waktuMenit % 60).toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  String get tanggalFormatted {
    const namaBulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hari = tanggalManual.day.toString().padLeft(2, '0');
    final bulan = namaBulan[tanggalManual.month - 1];
    return '$hari $bulan ${tanggalManual.year}';
  }

  String get tanggalIso {
    final thn = tanggalManual.year.toString().padLeft(4, '0');
    final bln = tanggalManual.month.toString().padLeft(2, '0');
    final hr = tanggalManual.day.toString().padLeft(2, '0');
    return '$thn-$bln-$hr';
  }

  String get intervalFormatted =>
      intervalHari == 1 ? 'Setiap hari' : '$intervalHari hari sekali';

  String get jadwalRingkas {
    if (jadwalMode == 'AUTO') {
      return '$intervalFormatted pukul $waktuFormatted';
    }
    return 'Tgl $tanggalFormatted pukul $waktuFormatted';
  }

  Map<String, dynamic> toJson() => {
    'ph_min': double.parse(phMin.toStringAsFixed(1)),
    'ph_max': double.parse(phMax.toStringAsFixed(1)),
    'tds_min': tdsMin.round(),
    'tds_max': tdsMax.round(),
    'air_min_cm': airMinCm.round(),
    'waktu_pemberian': waktuFormatted,
    'jadwal_mode': jadwalMode,
    'interval_hari': intervalHari,
    'tanggal_pemberian': tanggalIso,
    'mode_cuaca': modeCuaca,
  };
}

enum StatusLevel { ideal, waspada, kritis, info }

class MetricStatus {
  final StatusLevel level;
  final String label;
  final String detail;

  const MetricStatus({
    required this.level,
    required this.label,
    required this.detail,
  });

  bool get isIdeal => level == StatusLevel.ideal;
  bool get isKritis => level == StatusLevel.kritis;
}

class HydroEvaluator {
  static MetricStatus tds(double value, String modeCuaca) {
    if (modeCuaca == 'PANAS') {
      if (value < 600) {
        return const MetricStatus(
          level: StatusLevel.kritis,
          label: 'Rendah',
          detail: 'Di bawah 600 ppm (risiko daun menguning).',
        );
      }
      if (value <= 700) {
        return const MetricStatus(
          level: StatusLevel.ideal,
          label: 'Ideal',
          detail: 'Ideal 600–700 ppm untuk Mode Kemarau (target ±650 ppm).',
        );
      }
      if (value <= 800) {
        return const MetricStatus(
          level: StatusLevel.waspada,
          label: 'Waspada',
          detail: 'Batas aman atas 701–800 ppm pada Mode Kemarau.',
        );
      }
      return const MetricStatus(
        level: StatusLevel.kritis,
        label: 'Tinggi',
        detail: 'Melebihi 800 ppm. Turunkan dengan menambah air baru.',
      );
    }

    // Mode Hujan
    if (value < 1000) {
      return const MetricStatus(
        level: StatusLevel.kritis,
        label: 'Rendah',
        detail: 'Di bawah 1.000 ppm untuk Mode Hujan.',
      );
    }
    if (value <= 1200) {
      return const MetricStatus(
        level: StatusLevel.ideal,
        label: 'Ideal',
        detail: 'Ideal 1.000–1.200 ppm untuk Mode Hujan.',
      );
    }
    return const MetricStatus(
      level: StatusLevel.kritis,
      label: 'Tinggi',
      detail: 'Melebihi 1.200 ppm. Turunkan dengan menambah air baru.',
    );
  }

  static MetricStatus suhu(double value) {
    if (value < 24) {
      return const MetricStatus(
        level: StatusLevel.info,
        label: 'Rendah',
        detail: 'Suhu di bawah 24 °C (ideal 24–28 °C).',
      );
    }
    if (value <= 28) {
      return const MetricStatus(
        level: StatusLevel.ideal,
        label: 'Ideal',
        detail: 'Ideal 24–28 °C (oksigen terlarut / DO tinggi).',
      );
    }
    if (value <= 30) {
      return const MetricStatus(
        level: StatusLevel.waspada,
        label: 'Waspada',
        detail: 'Suhu > 28–30 °C. Pantau oksigen terlarut.',
      );
    }
    return const MetricStatus(
      level: StatusLevel.kritis,
      label: 'Kritis',
      detail:
          'Suhu > 30 °C. Oksigen mudah lepas walau memakai aerator (biasanya turun ±15.00).',
    );
  }

  static MetricStatus ph(double value) {
    if (value < 5.5) {
      return const MetricStatus(
        level: StatusLevel.kritis,
        label: 'Asam',
        detail: 'pH < 5,5 (terlalu asam). Koreksi dengan pH Up (KOH 10%).',
      );
    }
    if (value <= 6.5) {
      return const MetricStatus(
        level: StatusLevel.ideal,
        label: 'Ideal',
        detail: 'Ideal 5,5–6,5 (target kontrol sistem).',
      );
    }
    return const MetricStatus(
      level: StatusLevel.kritis,
      label: 'Basa',
      detail: 'pH > 6,5 (terlalu basa). Koreksi dengan pH Down (H₃PO₄ 10%).',
    );
  }

  static MetricStatus tinggiAir(double value, double minCm) {
    if (value < minCm) {
      return MetricStatus(
        level: StatusLevel.kritis,
        label: 'Kurang',
        detail: 'Di bawah batas minimum ${minCm.round()} cm.',
      );
    }
    return const MetricStatus(
      level: StatusLevel.ideal,
      label: 'Aman',
      detail: 'Tinggi air berada di atas batas minimum.',
    );
  }
}

enum NotificationType { info, warning, success }

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.type = NotificationType.info,
    this.isRead = false,
  });

  String get waktuFormatted {
    final jam = timestamp.hour.toString().padLeft(2, '0');
    final menit = timestamp.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }
}
