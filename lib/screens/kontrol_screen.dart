import 'package:flutter/material.dart';

import '../models/hydro_data.dart';
import '../services/mqtt_service.dart';

class KontrolScreen extends StatefulWidget {
  final MqttService mqtt;

  const KontrolScreen({super.key, required this.mqtt});

  @override
  State<KontrolScreen> createState() => _KontrolScreenState();
}

class _KontrolScreenState extends State<KontrolScreen> {
  late HydroSetpoint draft;

  @override
  void initState() {
    super.initState();
    draft = widget.mqtt.setpoint.copy();
  }

  String _formatKoma(double val) => val.toStringAsFixed(1).replaceAll('.', ',');

  String _formatRibuan(double val) {
    final intVal = val.round().toString();
    return intVal.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Stack(
        children: [
          // Latar Header Hijau Melengkung
          Container(
            height: 205,
            decoration: const BoxDecoration(
              color: Color(0xFF11773C),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Kontrol',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Atur target tanaman selada',
                    style: TextStyle(
                      color: Color(0xFFE6F4EC),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Kartu Putih Berisi 6 Baris Pengaturan Target
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildStepperRow(
                          label: 'pH minimum',
                          valueText: _formatKoma(draft.phMin),
                          onMinus: () => setState(() {
                            draft.phMin = (draft.phMin - 0.1).clamp(
                              4.0,
                              draft.phMax - 0.1,
                            );
                          }),
                          onPlus: () => setState(() {
                            draft.phMin = (draft.phMin + 0.1).clamp(
                              4.0,
                              draft.phMax - 0.1,
                            );
                          }),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        _buildStepperRow(
                          label: 'pH maksimum',
                          valueText: _formatKoma(draft.phMax),
                          onMinus: () => setState(() {
                            draft.phMax = (draft.phMax - 0.1).clamp(
                              draft.phMin + 0.1,
                              9.0,
                            );
                          }),
                          onPlus: () => setState(() {
                            draft.phMax = (draft.phMax + 0.1).clamp(
                              draft.phMin + 0.1,
                              9.0,
                            );
                          }),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        _buildStepperRow(
                          label: 'TDS minimum',
                          valueText: '${_formatRibuan(draft.tdsMin)} ppm',
                          onMinus: () => setState(() {
                            draft.tdsMin = (draft.tdsMin - 50).clamp(
                              200,
                              draft.tdsMax - 50,
                            );
                          }),
                          onPlus: () => setState(() {
                            draft.tdsMin = (draft.tdsMin + 50).clamp(
                              200,
                              draft.tdsMax - 50,
                            );
                          }),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        _buildStepperRow(
                          label: 'TDS maksimum',
                          valueText: '${_formatRibuan(draft.tdsMax)}\nppm',
                          onMinus: () => setState(() {
                            draft.tdsMax = (draft.tdsMax - 50).clamp(
                              draft.tdsMin + 50,
                              2000,
                            );
                          }),
                          onPlus: () => setState(() {
                            draft.tdsMax = (draft.tdsMax + 50).clamp(
                              draft.tdsMin + 50,
                              2000,
                            );
                          }),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        _buildStepperRow(
                          label: 'Air minimum',
                          valueText: '${draft.airMinCm.round()} cm',
                          onMinus: () => setState(() {
                            draft.airMinCm = (draft.airMinCm - 1).clamp(4, 25);
                          }),
                          onPlus: () => setState(() {
                            draft.airMinCm = (draft.airMinCm + 1).clamp(4, 25);
                          }),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        _buildStepperRow(
                          label: 'Waktu pemberian',
                          valueText: draft.waktuFormatted,
                          onMinus: () => setState(() {
                            draft.waktuMenit =
                                (draft.waktuMenit - 30 + 1440) % 1440;
                          }),
                          onPlus: () => setState(() {
                            draft.waktuMenit = (draft.waktuMenit + 30) % 1440;
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Batal & Simpan
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              draft = widget.mqtt.setpoint.copy();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Perubahan dibatalkan.'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF11773C),
                            side: const BorderSide(
                              color: Color(0xFF11773C),
                              width: 1.8,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Batal',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            widget.mqtt.simpanSetpoint(draft);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Target disimpan dan dikirim ke ESP32!',
                                ),
                                backgroundColor: Color(0xFF11773C),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF11773C),
                            foregroundColor: Colors.white,
                            elevation: 3,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Simpan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Kotak Informasi Hijau Muda
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5F2EA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFF11773C),
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Di mode Otomatis, pompa Air menambah air saat tinggi air di bawah Air minimum. Pompa pH Up, pH Down, dan Nutrisi menyala sendiri saat nilai sensor di luar rentang, dan juga setiap hari pada Waktu pemberian.',
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: Color(0xFF284234),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperRow({
    required String label,
    required String valueText,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B2620),
              ),
            ),
          ),
          // Tombol Minus
          InkWell(
            onTap: onMinus,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE5F2EA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.remove_rounded,
                color: Color(0xFF11773C),
                size: 22,
              ),
            ),
          ),
          // Nilai Tengah
          SizedBox(
            width: 88,
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: Color(0xFF1B2620),
              ),
            ),
          ),
          // Tombol Plus
          InkWell(
            onTap: onPlus,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF11773C),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
