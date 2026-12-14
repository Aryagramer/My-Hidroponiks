import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

MqttClient createMqttClient(String server, String clientId, int port) {
  final client = MqttBrowserClient('ws://$server/mqtt', clientId);
  client.port = 8083;
  client.websocketProtocols = MqttClientConstants.protocolsSingleDefault;
  client.logging(on: false);
  client.keepAlivePeriod = 30;
  client.autoReconnect = true;
  return client;
}
