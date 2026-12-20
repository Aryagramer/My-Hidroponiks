import 'package:material_ui/material_ui.dart';

import '../models/hydro_data.dart';
import '../services/mqtt_service.dart';
import '../widgets/notifications_sheet.dart';
import '../widgets/panduan_sheet.dart';
import '../widgets/sensor_chart_card.dart';
import '../widgets/sensor_status_sheet.dart';

class HomeScreen extends StatelessWidget {
  final MqttService mqtt;

  const HomeScreen({super.key, required this.mqtt});

  String _formatKoma(double val, int decimals) {
    return val.toStringAsFixed(decimals).replaceAll('.', ',');
  }

  String _formatJamMenit(DateTime dt) {
    final jam = dt.hour.toString().padLeft(2, '0');
    final menit = dt.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  String _formatRibuan(double val) {
    final intVal = val.round().toString();
    return intVal.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = mqtt.data;
    final sp = mqtt.setpoint;
    final isAuto = d.mode == 'AUTO';

    final tdsStatus = HydroEvaluator.tds(d.tds, sp.modeCuaca);
    final phStatus = HydroEvaluator.ph(d.ph);
    final suhuStatus = HydroEvaluator.suhu(d.suhu);
    final semuaNormal = mqtt.semuaNormal;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Stack(
        children: [
          // Latar Header Hijau Melengkung di Bagian Atas
          Container(
            height: 225,
            decoration: const BoxDecoration(
              color: Color(0xFF11773C),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          // Konten Utama
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Baris Logo & Judul Heydro Monitor
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0x26FFFFFF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.eco_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'My Hidroponikse',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: mqtt.isConnected
                                        ? const Color(0xFF5CF293)
                                        : Colors.amberAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    mqtt.isConnected
                                        ? (semuaNormal
                                              ? 'Terhubung · semua normal'
                                              : 'Terhubung · perlu penyesuaian')
                                        : 'Menghubungkan ke broker MQTT...',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFFE6F4EC),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildInfoButton(context),
                      const SizedBox(width: 8),
                      _buildNotificationButton(context),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 1. Kartu Grafik TDS
                  SensorChartCard(
                    label: 'TDS',
                    subtitle: mqtt.lastCheckedTds != null
                        ? 'Terakhir dicek ${_formatJamMenit(mqtt.lastCheckedTds!)}'
                        : 'Cek manual agar probe awet',
                    values: mqtt.tdsHistory,
                    minY: 0,
                    maxY: 2000,
                    yTicks: const [0, 400, 800, 1200, 1600, 2000],
                    lineColor: const Color(0xFF11773C),
                    formatValue: (v) => v.round().toString(),
                    formatAxis: (v) => v == 0 ? '0' : _formatRibuan(v),
                    actionLabel: 'Cek TDS',
                    isLoading: mqtt.isCheckingTds,
                    onActionTap: () {
                      mqtt.cekSensor('tds');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            mqtt.isConnected
                                ? 'Meminta pembacaan sensor TDS...'
                                : 'Belum terhubung ke MQTT, menampilkan data terakhir.',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // 2. Kartu Grafik pH
                  SensorChartCard(
                    label: 'pH',
                    subtitle: mqtt.lastCheckedPh != null
                        ? 'Terakhir dicek ${_formatJamMenit(mqtt.lastCheckedPh!)}'
                        : 'Cek manual agar probe awet',
                    values: mqtt.phHistory,
                    minY: 0,
                    maxY: 14,
                    yTicks: const [0, 2, 4, 6, 8, 10, 12, 14],
                    lineColor: const Color(0xFF1A6D8A),
                    formatValue: (v) => _formatKoma(v, 1),
                    formatAxis: (v) => v.round().toString(),
                    actionLabel: 'Cek pH',
                    isLoading: mqtt.isCheckingPh,
                    onActionTap: () {
                      mqtt.cekSensor('ph');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            mqtt.isConnected
                                ? 'Meminta pembacaan sensor pH...'
                                : 'Belum terhubung ke MQTT, menampilkan data terakhir.',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // 3. Baris 3 Kartu Metrik (TDS, pH, Suhu air)
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          title: 'TDS (${sp.modeCuaca == 'PANAS' ? 'Kemarau' : 'Hujan'})',
                          value: d.tds.round().toString(),
                          unit: 'ppm',
                          statusText: tdsStatus.label,
                          statusColor: _statusColor(tdsStatus.level),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'pH',
                          value: _formatKoma(d.ph, 1),
                          unit: '',
                          statusText: phStatus.label,
                          statusColor: _statusColor(phStatus.level),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Suhu air',
                          value: _formatKoma(d.suhu, 1),
                          unit: '°C',
                          statusText: suhuStatus.label,
                          statusColor: _statusColor(suhuStatus.level),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 4. Baris 2 Kartu Metrik (Tinggi air & Cahaya)
                  Row(
                    children: [
                      Expanded(
                        child: _buildWaterLevelCard(
                          tinggiAir: d.tinggiAir,
                          minAir: sp.airMinCm,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Cahaya',
                          value: _formatRibuan(d.cahaya),
                          unit: 'lux',
                          statusText: d.cahaya >= 1000 ? 'Terang' : 'Redup',
                          statusColor: const Color(0xFF158A44),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 4b. Kartu Tombol Cek Semua Sensor (status hidup/mati)
                  _buildCheckAllSensorsCard(context),
                  const SizedBox(height: 12),

                  // 5. Kartu Saklar Mode Otomatis / Manual
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAuto ? 'Mode: Otomatis' : 'Mode: Manual',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1B2620),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isAuto ? 'Pompa jalan sendiri dari sensor' : 'Ketuk kartu pompa di bawah untuk kontrol',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF607268),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => mqtt.setMode(!isAuto),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 62,
                            height: 34,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isAuto
                                  ? const Color(0xFF11773C)
                                  : const Color(0xFFCBD5D0),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: AnimatedAlign(
                              duration: const Duration(milliseconds: 220),
                              alignment: isAuto
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 6. Baris 5 Kartu Status & Kontrol Pompa
                  Row(
                    children: [
                      _buildPumpCard(
                        context: context,
                        icon: Icons.water_drop_outlined,
                        label: 'Air',
                        isActive: d.pompaAir,
                        isAuto: isAuto,
                        onTap: () => mqtt.togglePompa('pompa_air', !d.pompaAir),
                      ),
                      const SizedBox(width: 8),
                      _buildPumpCard(
                        context: context,
                        icon: Icons.arrow_upward_rounded,
                        label: 'pH Up',
                        isActive: d.pompaPhUp,
                        isAuto: isAuto,
                        onTap: () =>
                            mqtt.togglePompa('pompa_ph_up', !d.pompaPhUp),
                      ),
                      const SizedBox(width: 8),
                      _buildPumpCard(
                        context: context,
                        icon: Icons.arrow_downward_rounded,
                        label: 'pH Down',
                        isActive: d.pompaPhDown,
                        isAuto: isAuto,
                        onTap: () =>
                            mqtt.togglePompa('pompa_ph_down', !d.pompaPhDown),
                      ),
                      const SizedBox(width: 8),
                      _buildPumpCard(
                        context: context,
                        icon: Icons.science_outlined,
                        label: 'Nutrisi A',
                        isActive: d.pompaNutrisiA,
                        isAuto: isAuto,
                        onTap: () => mqtt.togglePompa(
                          'pompa_nutrisi_a',
                          !d.pompaNutrisiA,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildPumpCard(
                        context: context,
                        icon: Icons.science_outlined,
                        label: 'Nutrisi B',
                        isActive: d.pompaNutrisiB,
                        isAuto: isAuto,
                        onTap: () => mqtt.togglePompa(
                          'pompa_nutrisi_b',
                          !d.pompaNutrisiB,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(StatusLevel level) => switch (level) {
    StatusLevel.ideal => const Color(0xFF158A44),
    StatusLevel.waspada => const Color(0xFFD97706),
    StatusLevel.kritis => const Color(0xFFDC2626),
    StatusLevel.info => const Color(0xFF1A6D8A),
  };

  Widget _buildInfoButton(BuildContext context) {
    return Material(
      color: const Color(0x26FFFFFF),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const PanduanSheet(),
          );
        },
        child: const SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            Icons.info_outline_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationButton(BuildContext context) {
    final unread = mqtt.unreadCount;
    return Material(
      color: const Color(0x26FFFFFF),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => NotificationsSheet(mqtt: mqtt),
          ).whenComplete(mqtt.markAllNotificationsRead);
        },
        child: SizedBox(
          width: 46,
          height: 46,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 25,
              ),
              if (unread > 0)
                Positioned(
                  right: 7,
                  top: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    constraints: const BoxConstraints(minWidth: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF11773C),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      unread > 9 ? '9+' : unread.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckAllSensorsCard(BuildContext context) {
    final hidup = mqtt.sensorHidupCount;
    final mati = mqtt.sensorMatiCount;
    final checking = mqtt.isCheckingAllSensors;
    final sudahDicek = mqtt.lastCheckedAll != null || hidup > 0 || mati > 0;

    final String subtitleText;
    if (checking) {
      subtitleText = 'Memeriksa 5 sensor...';
    } else if (!sudahDicek) {
      subtitleText = 'Ketuk untuk cek sensor hidup / mati';
    } else if (mati == 0) {
      subtitleText = '$hidup hidup · semua merespons';
    } else {
      subtitleText = '$hidup hidup · $mati mati';
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          mqtt.cekSemuaSensor();
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => SensorStatusSheet(mqtt: mqtt),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F2EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: checking
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Color(0xFF11773C),
                        ),
                      )
                    : const Icon(
                        Icons.sensors_rounded,
                        color: Color(0xFF11773C),
                        size: 22,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cek Semua Sensor',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1B2620),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: mati > 0 && !checking
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF607268),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF11773C),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Cek',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String unit,
    required String statusText,
    required Color statusColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF495A50),
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B2620),
                    ),
                  ),
                  if (unit.isNotEmpty)
                    TextSpan(
                      text: ' $unit',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF607268),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterLevelCard({
    required double tinggiAir,
    required double minAir,
  }) {
    const double maxTandon = 30.0;
    final fillRatio = (tinggiAir / maxTandon).clamp(0.0, 1.0);
    final minRatio = (minAir / maxTandon).clamp(0.05, 0.95);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tinggi air',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF495A50),
                ),
              ),
              Text(
                'min ${minAir.round()} cm',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF607268),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: _formatKoma(tinggiAir, 1),
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B2620),
                  ),
                ),
                const TextSpan(
                  text: ' cm',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF607268),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return SizedBox(
                height: 14,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 6,
                      width: w,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3ECE6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      height: 6,
                      width: w * fillRatio,
                      decoration: BoxDecoration(
                        color: const Color(0xFF11773C),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Positioned(
                      left: (w * minRatio) - 1,
                      child: Container(
                        width: 2,
                        height: 14,
                        color: const Color(0xFF1B2620),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPumpCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isAuto,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (isAuto) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ubah ke Mode Manual dulu untuk menekan pompa.'),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            onTap();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF11773C) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: isActive ? Colors.white : const Color(0xFF3A4A40),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : const Color(0xFF1B2620),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isActive ? 'Aktif' : 'Siaga',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? const Color(0xFFD9F7E4)
                      : const Color(0xFF607268),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
