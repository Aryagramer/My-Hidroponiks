import 'package:flutter/material.dart';

import '../services/mqtt_service.dart';

class SensorStatusSheet extends StatelessWidget {
  final MqttService mqtt;

  const SensorStatusSheet({super.key, required this.mqtt});

  String _formatJamMenit(DateTime dt) {
    final jam = dt.hour.toString().padLeft(2, '0');
    final menit = dt.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: mqtt,
      builder: (context, _) {
        final d = mqtt.data;
        final checking = mqtt.isCheckingAllSensors;
        final hidup = mqtt.sensorHidupCount;
        final mati = mqtt.sensorMatiCount;

        final sensors = [
          (
            key: 'tds',
            label: 'Sensor TDS',
            value: '${d.tds.round()} ppm',
            icon: Icons.opacity_outlined,
          ),
          (
            key: 'ph',
            label: 'Sensor pH',
            value: d.ph.toStringAsFixed(1).replaceAll('.', ','),
            icon: Icons.science_outlined,
          ),
          (
            key: 'suhu',
            label: 'Sensor Suhu Air',
            value: '${d.suhu.toStringAsFixed(1).replaceAll('.', ',')} °C',
            icon: Icons.thermostat_outlined,
          ),
          (
            key: 'tinggi_air',
            label: 'Sensor Tinggi Air',
            value: '${d.tinggiAir.toStringAsFixed(1).replaceAll('.', ',')} cm',
            icon: Icons.water_drop_outlined,
          ),
          (
            key: 'cahaya',
            label: 'Sensor Cahaya',
            value: '${d.cahaya.round()} lux',
            icon: Icons.wb_sunny_outlined,
          ),
        ];

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFF3F7F4),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5D0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Semua Sensor',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1B2620),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Periksa mana sensor yang hidup dan mati',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF607268),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF607268),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE0E9E3)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      _SummaryPill(
                        label: '$hidup Hidup',
                        color: const Color(0xFF158A44),
                        bg: const Color(0xFFDCFCE7),
                      ),
                      const SizedBox(width: 8),
                      _SummaryPill(
                        label: '$mati Mati',
                        color: const Color(0xFFDC2626),
                        bg: const Color(0xFFFEE2E2),
                      ),
                      const Spacer(),
                      if (mqtt.lastCheckedAll != null && !checking)
                        Text(
                          'Dicek ${_formatJamMenit(mqtt.lastCheckedAll!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF607268),
                          ),
                        )
                      else if (checking)
                        const Text(
                          'Mengecek...',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF11773C),
                          ),
                        ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    shrinkWrap: true,
                    itemCount: sensors.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final s = sensors[index];
                      final online = mqtt.sensorOnline[s.key];

                      final (
                        String statusText,
                        Color statusColor,
                        Color statusBg,
                        IconData statusIcon,
                      ) = checking && online == null
                          ? (
                              'Mengecek',
                              const Color(0xFF1A6D8A),
                              const Color(0xFFE0F2FE),
                              Icons.hourglass_top_rounded,
                            )
                          : switch (online) {
                              true => (
                                'Hidup',
                                const Color(0xFF158A44),
                                const Color(0xFFDCFCE7),
                                Icons.check_circle_rounded,
                              ),
                              false => (
                                'Mati',
                                const Color(0xFFDC2626),
                                const Color(0xFFFEE2E2),
                                Icons.cancel_rounded,
                              ),
                              null => (
                                'Belum dicek',
                                const Color(0xFF607268),
                                const Color(0xFFEAEFEA),
                                Icons.help_outline_rounded,
                              ),
                            };

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5F2EA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                s.icon,
                                color: const Color(0xFF11773C),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.label,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1B2620),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    online == false
                                        ? 'Tidak ada respons'
                                        : s.value,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: online == false
                                          ? const Color(0xFFDC2626)
                                          : const Color(0xFF607268),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(statusIcon, size: 15, color: statusColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    statusText,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: checking ? null : mqtt.cekSemuaSensor,
                      icon: checking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sensors_rounded),
                      label: Text(
                        checking ? 'Sedang Mengecek...' : 'Cek Ulang Semua Sensor',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF11773C),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFF7BAA8F),
                        disabledForegroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _SummaryPill({
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
