import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';

import '../models/hydro_data.dart';
import 'mqtt_client_stub.dart'
    if (dart.library.io) 'mqtt_client_io.dart'
    if (dart.library.js_interop) 'mqtt_client_web.dart';

class MqttService extends ChangeNotifier {
  static const String broker = 'broker.emqx.io';
  static const int port = 1883;
  static const String topicSensor = 'hidroponik/selada/sensor';
  static const String topicKontrol = 'hidroponik/selada/kontrol';
  static const String topicSetpoint = 'hidroponik/selada/setpoint';

  late MqttClient _client;
  bool _clientInitialized = false;
  bool _disposed = false;
  bool isConnected = false;

  HydroData data = const HydroData();
  HydroSetpoint setpoint = HydroSetpoint();

  final List<double> tdsHistory = [620, 640, 675, 660, 635, 650];
  final List<double> phHistory = [6.0, 6.3, 6.2, 6.1, 6.4, 6.2];

  final List<AppNotification> notifications = [];
  StatusLevel _lastPhLevel = StatusLevel.ideal;
  StatusLevel _lastTdsLevel = StatusLevel.ideal;
  StatusLevel _lastSuhuLevel = StatusLevel.ideal;
  StatusLevel _lastAirLevel = StatusLevel.ideal;
  Timer? _dailyCheckTimer;
  Timer? _tdsCheckTimer;
  Timer? _phCheckTimer;
  Timer? _allCheckTimer;
  String? _lastDailyReportKey;

  bool isCheckingTds = false;
  bool isCheckingPh = false;
  bool isCheckingAllSensors = false;
  DateTime? lastCheckedTds;
  DateTime? lastCheckedPh;
  DateTime? lastCheckedAll;

  /// Status masing-masing sensor: true = Hidup, false = Mati, null = Belum dicek
  final Map<String, bool?> sensorOnline = {
    'tds': null,
    'ph': null,
    'suhu': null,
    'tinggi_air': null,
    'cahaya': null,
  };

  int get sensorHidupCount =>
      sensorOnline.values.where((v) => v == true).length;

  int get sensorMatiCount =>
      sensorOnline.values.where((v) => v == false).length;

  MqttService() {
    _cekLaporanHarian(now: DateTime.now(), notify: false);
    _dailyCheckTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _cekLaporanHarian(now: DateTime.now(), notify: true),
    );
  }

  String _dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  bool get semuaNormal {
    final tdsSt = HydroEvaluator.tds(data.tds, setpoint.modeCuaca);
    final phSt = HydroEvaluator.ph(data.ph);
    final suhuSt = HydroEvaluator.suhu(data.suhu);
    final airSt = HydroEvaluator.tinggiAir(data.tinggiAir, setpoint.airMinCm);
    return tdsSt.isIdeal && phSt.isIdeal && suhuSt.isIdeal && airSt.isIdeal;
  }

  void _cekLaporanHarian({required DateTime now, bool notify = true}) {
    final key = _dateKey(now);
    if (_lastDailyReportKey == key) return;
    if (now.hour < 7) return;

    _lastDailyReportKey = key;
    final tdsSt = HydroEvaluator.tds(data.tds, setpoint.modeCuaca);
    final phSt = HydroEvaluator.ph(data.ph);
    final suhuSt = HydroEvaluator.suhu(data.suhu);
    final airSt = HydroEvaluator.tinggiAir(data.tinggiAir, setpoint.airMinCm);

    final issues = <String>[];
    if (!tdsSt.isIdeal) issues.add('TDS ${tdsSt.label}');
    if (!phSt.isIdeal) issues.add('pH ${phSt.label}');
    if (!suhuSt.isIdeal) issues.add('Suhu ${suhuSt.label}');
    if (!airSt.isIdeal) issues.add('Tinggi air ${airSt.label}');

    final phStr = data.ph.toStringAsFixed(1).replaceAll('.', ',');
    final suhuStr = data.suhu.toStringAsFixed(1).replaceAll('.', ',');
    final airStr = data.tinggiAir.toStringAsFixed(1).replaceAll('.', ',');

    if (issues.isEmpty) {
      addNotification(
        title: 'Laporan Harian (07:00) · Tanaman Normal',
        message:
            'Tanaman hari ini normal (${setpoint.modeCuacaLabel}). TDS ${data.tds.round()} ppm, pH $phStr, suhu $suhuStr °C, tinggi air $airStr cm.',
        type: NotificationType.success,
        notify: notify,
      );
    } else {
      addNotification(
        title: 'Laporan Harian (07:00) · Perlu Perhatian',
        message:
            'Perlu dicek: ${issues.join(', ')}. TDS ${data.tds.round()} ppm (${setpoint.modeCuacaLabel}), pH $phStr, suhu $suhuStr °C, tinggi air $airStr cm.',
        type: NotificationType.warning,
        notify: notify,
      );
    }
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  void addNotification({
    required String title,
    required String message,
    NotificationType type = NotificationType.info,
    bool notify = true,
  }) {
    if (_disposed) return;
    notifications.insert(
      0,
      AppNotification(
        id: '${DateTime.now().microsecondsSinceEpoch}_${notifications.length}',
        title: title,
        message: message,
        timestamp: DateTime.now(),
        type: type,
      ),
    );
    if (notifications.length > 50) {
      notifications.removeRange(50, notifications.length);
    }
    if (notify) notifyListeners();
  }

  void markAllNotificationsRead() {
    var changed = false;
    for (final n in notifications) {
      if (!n.isRead) {
        n.isRead = true;
        changed = true;
      }
    }
    if (changed && !_disposed) notifyListeners();
  }

  void clearNotifications() {
    if (notifications.isEmpty) return;
    notifications.clear();
    if (!_disposed) notifyListeners();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> connect() async {
    final clientId = 'flutter_heydro_${DateTime.now().millisecondsSinceEpoch}';
    _client = createMqttClient(broker, clientId, port);
    _clientInitialized = true;
    _client.onConnected = () {
      if (_disposed) return;
      final wasConnected = isConnected;
      isConnected = true;
      if (!wasConnected) {
        addNotification(
          title: 'Terhubung ke broker MQTT',
          message: 'Koneksi ke $broker aktif dan siap menerima data sensor.',
          type: NotificationType.success,
          notify: false,
        );
      }
      _safeNotify();
    };
    _client.onDisconnected = () {
      if (_disposed) return;
      final wasConnected = isConnected;
      isConnected = false;
      if (wasConnected) {
        addNotification(
          title: 'Koneksi MQTT terputus',
          message: 'Mencoba menghubungkan kembali ke $broker...',
          type: NotificationType.warning,
          notify: false,
        );
      }
      _safeNotify();
    };

    try {
      await _client.connect();
      if (_disposed) {
        _client.disconnect();
        return;
      }
      if (_client.connectionStatus?.state == MqttConnectionState.connected) {
        isConnected = true;
        _client.subscribe(topicSensor, MqttQos.atMostOnce);
        _client.updates?.listen(_onMessage);
        _safeNotify();
      }
    } catch (e) {
      isConnected = false;
      if (_clientInitialized) _client.disconnect();
      _safeNotify();
    }
  }

  void _checkSensorAlerts() {
    final phSt = HydroEvaluator.ph(data.ph);
    if (!phSt.isIdeal && phSt.level != _lastPhLevel) {
      addNotification(
        title: 'pH ${phSt.label}',
        message:
            'pH ${data.ph.toStringAsFixed(1).replaceAll('.', ',')}. ${phSt.detail}',
        type: NotificationType.warning,
        notify: false,
      );
    }
    _lastPhLevel = phSt.level;

    final tdsSt = HydroEvaluator.tds(data.tds, setpoint.modeCuaca);
    if (!tdsSt.isIdeal && tdsSt.level != _lastTdsLevel) {
      addNotification(
        title: 'TDS ${tdsSt.label} (${setpoint.modeCuacaLabel})',
        message: 'TDS ${data.tds.round()} ppm. ${tdsSt.detail}',
        type: NotificationType.warning,
        notify: false,
      );
    }
    _lastTdsLevel = tdsSt.level;

    final suhuSt = HydroEvaluator.suhu(data.suhu);
    if (!suhuSt.isIdeal && suhuSt.level != _lastSuhuLevel) {
      addNotification(
        title: 'Suhu Air ${suhuSt.label}',
        message:
            'Suhu ${data.suhu.toStringAsFixed(1).replaceAll('.', ',')} °C. ${suhuSt.detail}',
        type: suhuSt.level == StatusLevel.info
            ? NotificationType.info
            : NotificationType.warning,
        notify: false,
      );
    }
    _lastSuhuLevel = suhuSt.level;

    final airSt = HydroEvaluator.tinggiAir(data.tinggiAir, setpoint.airMinCm);
    if (!airSt.isIdeal && airSt.level != _lastAirLevel) {
      addNotification(
        title: 'Tinggi Air ${airSt.label}',
        message:
            'Tinggi air ${data.tinggiAir.toStringAsFixed(1).replaceAll('.', ',')} cm. ${airSt.detail}',
        type: NotificationType.warning,
        notify: false,
      );
    }
    _lastAirLevel = airSt.level;
  }

  void setModeCuaca(String modeCuaca) {
    if (setpoint.modeCuaca == modeCuaca) return;
    setpoint.terapkanModeCuaca(modeCuaca);
    _lastTdsLevel = StatusLevel.ideal;
    _checkSensorAlerts();
    addNotification(
      title: '${setpoint.modeCuacaLabel} diaktifkan',
      message: modeCuaca == 'PANAS'
          ? 'Target TDS ideal: 600–700 ppm (±650 ppm, batas atas waspada 701–800 ppm).'
          : 'Target TDS ideal: 1.000–1.200 ppm.',
      type: NotificationType.info,
      notify: false,
    );
    _safeNotify();
    _publishJson(topicSetpoint, setpoint.toJson());
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage>> events) {
    final recMess = events[0].payload as MqttPublishMessage;
    final payloadStr = MqttPublishPayload.bytesToStringAsString(
      recMess.payload.message,
    );

    try {
      final decoded = jsonDecode(payloadStr) as Map<String, dynamic>;
      data = HydroData.fromJson(decoded);

      if (tdsHistory.length >= 6) tdsHistory.removeAt(0);
      tdsHistory.add(data.tds);

      if (phHistory.length >= 6) phHistory.removeAt(0);
      phHistory.add(data.ph);

      if (isCheckingTds) {
        isCheckingTds = false;
        _tdsCheckTimer?.cancel();
        lastCheckedTds = DateTime.now();
      }
      if (isCheckingPh) {
        isCheckingPh = false;
        _phCheckTimer?.cancel();
        lastCheckedPh = DateTime.now();
      }

      // Perbarui status hidup/mati tiap sensor dari payload MQTT
      final rawStatus = decoded['status_sensor'];
      if (rawStatus is Map) {
        for (final key in sensorOnline.keys) {
          if (rawStatus.containsKey(key)) {
            final v = rawStatus[key];
            sensorOnline[key] = v == true || v == 1 || v == '1';
          }
        }
      } else {
        for (final key in sensorOnline.keys) {
          final v = decoded[key];
          sensorOnline[key] = v is num && !v.isNaN && !v.isInfinite;
        }
      }

      if (isCheckingAllSensors) {
        isCheckingAllSensors = false;
        _allCheckTimer?.cancel();
        lastCheckedAll = DateTime.now();
        _catatRingkasanCekSemua();
      }

      _checkSensorAlerts();
      _safeNotify();
    } catch (_) {}
  }

  void _publishJson(String topic, Map<String, dynamic> payload) {
    if (!isConnected) return;
    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(payload));
    _client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  void _catatRingkasanCekSemua() {
    final hidup = sensorHidupCount;
    final mati = sensorMatiCount;
    final namaSensor = {
      'tds': 'TDS',
      'ph': 'pH',
      'suhu': 'Suhu air',
      'tinggi_air': 'Tinggi air',
      'cahaya': 'Cahaya',
    };
    final daftarMati = sensorOnline.entries
        .where((e) => e.value == false)
        .map((e) => namaSensor[e.key] ?? e.key)
        .toList();

    addNotification(
      title: mati == 0
          ? 'Cek Semua Sensor · Semua Hidup ($hidup/5)'
          : 'Cek Semua Sensor · $mati Sensor Mati',
      message: mati == 0
          ? 'Semua sensor merespons normal.'
          : 'Sensor mati/tidak merespons: ${daftarMati.join(', ')}. Periksa kabel atau daya sensor.',
      type: mati == 0 ? NotificationType.success : NotificationType.warning,
      notify: false,
    );
  }

  void cekSemuaSensor() {
    if (isCheckingAllSensors) return;
    isCheckingAllSensors = true;
    _allCheckTimer?.cancel();
    _safeNotify();

    _publishJson(topicKontrol, {
      'cek_sensor': 'semua',
      'waktu_cek': DateTime.now().toIso8601String(),
    });

    _allCheckTimer = Timer(const Duration(seconds: 5), () {
      if (_disposed) return;
      isCheckingAllSensors = false;
      lastCheckedAll = DateTime.now();
      if (!isConnected) {
        for (final key in sensorOnline.keys) {
          sensorOnline[key] = false;
        }
      } else {
        for (final key in sensorOnline.keys) {
          sensorOnline[key] = sensorOnline[key] ?? false;
        }
      }
      _catatRingkasanCekSemua();
      _safeNotify();
    });
  }

  void cekSensor(String jenis) {
    final isTds = jenis == 'tds';
    if (isTds && isCheckingTds) return;
    if (!isTds && isCheckingPh) return;

    final now = DateTime.now();
    if (isTds) {
      isCheckingTds = true;
      _tdsCheckTimer?.cancel();
      _tdsCheckTimer = Timer(const Duration(seconds: 5), () {
        if (_disposed) return;
        isCheckingTds = false;
        lastCheckedTds = DateTime.now();
        _safeNotify();
      });
    } else {
      isCheckingPh = true;
      _phCheckTimer?.cancel();
      _phCheckTimer = Timer(const Duration(seconds: 5), () {
        if (_disposed) return;
        isCheckingPh = false;
        lastCheckedPh = DateTime.now();
        _safeNotify();
      });
    }

    addNotification(
      title: isTds ? 'Cek sensor TDS diminta' : 'Cek sensor pH diminta',
      message: isConnected
          ? 'Perintah cek langsung dikirim ke perangkat (sensor hanya aktif saat pengecekan agar awet).'
          : 'Belum terhubung ke broker MQTT. Menampilkan pembacaan terakhir.',
      type: isConnected ? NotificationType.info : NotificationType.warning,
      notify: false,
    );
    _safeNotify();
    _publishJson(topicKontrol, {
      'cek_sensor': jenis,
      'waktu_cek': now.toIso8601String(),
    });
  }

  void setMode(bool isAuto) {
    final modeStr = isAuto ? 'AUTO' : 'MANUAL';
    data = data.copyWith(
      mode: modeStr,
      pompaAir: false,
      pompaPhUp: false,
      pompaPhDown: false,
      pompaNutrisiA: false,
      pompaNutrisiB: false,
    );
    addNotification(
      title: isAuto ? 'Mode Otomatis aktif' : 'Mode Manual aktif',
      message: isAuto
          ? 'Pompa bekerja otomatis mengikuti sensor dan jadwal.'
          : 'Pompa dapat dikontrol secara manual dari halaman Home.',
      type: NotificationType.info,
      notify: false,
    );
    _safeNotify();
    _publishJson(topicKontrol, {'mode': modeStr});
  }

  void togglePompa(String key, bool value) {
    if (data.mode == 'AUTO') return;
    String namaPompa = key;
    switch (key) {
      case 'pompa_air':
        data = data.copyWith(pompaAir: value);
        namaPompa = 'Pompa Air';
        break;
      case 'pompa_ph_up':
        data = data.copyWith(pompaPhUp: value);
        namaPompa = 'Pompa pH Up';
        break;
      case 'pompa_ph_down':
        data = data.copyWith(pompaPhDown: value);
        namaPompa = 'Pompa pH Down';
        break;
      case 'pompa_nutrisi_a':
        data = data.copyWith(pompaNutrisiA: value);
        namaPompa = 'Pompa Nutrisi A';
        break;
      case 'pompa_nutrisi_b':
        data = data.copyWith(pompaNutrisiB: value);
        namaPompa = 'Pompa Nutrisi B';
        break;
    }
    addNotification(
      title: '$namaPompa ${value ? 'dinyalakan' : 'dimatikan'}',
      message: 'Kontrol manual dikirim ke perangkat.',
      type: NotificationType.info,
      notify: false,
    );
    _safeNotify();
    _publishJson(topicKontrol, {key: value ? 1 : 0});
  }

  void simpanSetpoint(HydroSetpoint baru) {
    setpoint = baru.copy();
    addNotification(
      title: 'Target & jadwal disimpan',
      message:
          'Mode jadwal ${setpoint.jadwalMode == 'AUTO' ? 'Otomatis' : 'Manual'}: ${setpoint.jadwalRingkas}.',
      type: NotificationType.success,
      notify: false,
    );
    _safeNotify();
    _publishJson(topicSetpoint, setpoint.toJson());
  }

  @override
  void dispose() {
    _disposed = true;
    _dailyCheckTimer?.cancel();
    _tdsCheckTimer?.cancel();
    _phCheckTimer?.cancel();
    _allCheckTimer?.cancel();
    if (_clientInitialized) {
      _client.autoReconnect = false;
      _client.disconnect();
    }
    super.dispose();
  }
}
