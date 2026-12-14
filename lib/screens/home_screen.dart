import 'package:flutter/material.dart';

import '../services/mqtt_service.dart';
import '../widgets/sensor_chart_card.dart';

class HomeScreen extends StatelessWidget {
  final MqttService mqtt;

  const HomeScreen({super.key, required this.mqtt});

  String _formatKoma(double val, int decimals) {
    return val.toStringAsFixed(decimals).replaceAll('.', ',');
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

    final tdsNormal = d.tds >= sp.tdsMin && d.tds <= sp.tdsMax;
    final phNormal = d.ph >= sp.phMin && d.ph <= sp.phMax;
    final suhuNormal = d.suhu >= 18 && d.suhu <= 30;
    final semuaNormal =
        tdsNormal && phNormal && suhuNormal && d.tinggiAir >= sp.airMinCm;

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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Heydro Monitor',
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
                              Text(
                                mqtt.isConnected
                                    ? (semuaNormal
                                          ? 'Terhubung · semua normal'
                                          : 'Terhubung · perlu penyesuaian')
                                    : 'Menghubungkan ke broker MQTT...',
                                style: const TextStyle(
                                  color: Color(0xFFE6F4EC),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 1. Kartu Grafik TDS
                  SensorChartCard(
                    label: 'TDS',
                    values: mqtt.tdsHistory,
                    minY: 0,
                    maxY: 2000,
                    yTicks: const [0, 400, 800, 1200, 1600, 2000],
                    lineColor: const Color(0xFF11773C),
                    formatValue: (v) => v.round().toString(),
                    formatAxis: (v) => v == 0 ? '0' : _formatRibuan(v),
                  ),
                  const SizedBox(height: 14),

                  // 2. Kartu Grafik pH
                  SensorChartCard(
                    label: 'pH',
                    values: mqtt.phHistory,
                    minY: 0,
                    maxY: 14,
                    yTicks: const [0, 2, 4, 6, 8, 10, 12, 14],
                    lineColor: const Color(0xFF1A6D8A),
                    formatValue: (v) => _formatKoma(v, 1),
                    formatAxis: (v) => v.round().toString(),
                  ),
                  const SizedBox(height: 14),

                  // 3. Baris 3 Kartu Metrik (TDS, pH, Suhu air)
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          title: 'TDS',
                          value: d.tds.round().toString(),
                          unit: 'ppm',
                          statusText: tdsNormal ? 'Normal' : 'Di luar target',
                          isNormal: tdsNormal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'pH',
                          value: _formatKoma(d.ph, 1),
                          unit: '',
                          statusText: phNormal ? 'Normal' : 'Di luar target',
                          isNormal: phNormal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricCard(
                          title: 'Suhu air',
                          value: _formatKoma(d.suhu, 1),
                          unit: '°C',
                          statusText: suhuNormal ? 'Normal' : 'Hangat',
                          isNormal: suhuNormal,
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
                          isNormal: true,
                        ),
                      ),
                    ],
                  ),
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

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String unit,
    required String statusText,
    required bool isNormal,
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
                  color: isNormal
                      ? const Color(0xFF158A44)
                      : const Color(0xFFD97706),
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
                    color: isNormal
                        ? const Color(0xFF158A44)
                        : const Color(0xFFD97706),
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
