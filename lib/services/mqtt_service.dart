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
  bool isConnected = false;

  HydroData data = const HydroData();
  HydroSetpoint setpoint = HydroSetpoint();

  final List<double> tdsHistory = [905, 940, 990, 1010, 965, 980];
  final List<double> phHistory = [6.0, 6.3, 6.2, 6.1, 6.4, 6.2];

  Future<void> connect() async {
    final clientId = 'flutter_heydro_${DateTime.now().millisecondsSinceEpoch}';
    _client = createMqttClient(broker, clientId, port);
    _client.onConnected = () {
      isConnected = true;
      notifyListeners();
    };
    _client.onDisconnected = () {
      isConnected = false;
      notifyListeners();
    };

    try {
      await _client.connect();
      if (_client.connectionStatus?.state == MqttConnectionState.connected) {
        isConnected = true;
        _client.subscribe(topicSensor, MqttQos.atMostOnce);
        _client.updates?.listen(_onMessage);
        notifyListeners();
      }
    } catch (e) {
      isConnected = false;
      _client.disconnect();
      notifyListeners();
    }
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

      notifyListeners();
    } catch (_) {}
  }

  void _publishJson(String topic, Map<String, dynamic> payload) {
    if (!isConnected) return;
    final builder = MqttClientPayloadBuilder();
    builder.addString(jsonEncode(payload));
    _client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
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
    notifyListeners();
    _publishJson(topicKontrol, {'mode': modeStr});
  }

  void togglePompa(String key, bool value) {
    if (data.mode == 'AUTO') return;
    switch (key) {
      case 'pompa_air':
        data = data.copyWith(pompaAir: value);
        break;
      case 'pompa_ph_up':
        data = data.copyWith(pompaPhUp: value);
        break;
      case 'pompa_ph_down':
        data = data.copyWith(pompaPhDown: value);
        break;
      case 'pompa_nutrisi_a':
        data = data.copyWith(pompaNutrisiA: value);
        break;
      case 'pompa_nutrisi_b':
        data = data.copyWith(pompaNutrisiB: value);
        break;
    }
    notifyListeners();
    _publishJson(topicKontrol, {key: value ? 1 : 0});
  }

  void simpanSetpoint(HydroSetpoint baru) {
    setpoint = baru.copy();
    notifyListeners();
    _publishJson(topicSetpoint, setpoint.toJson());
  }
}
