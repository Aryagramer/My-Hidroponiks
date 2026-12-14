import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

MqttClient createMqttClient(String server, String clientId, int port) {
  final client = MqttServerClient.withPort(server, clientId, port);
  client.logging(on: false);
  client.keepAlivePeriod = 30;
  client.autoReconnect = true;
  return client;
}
