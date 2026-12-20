import 'package:material_ui/material_ui.dart';

import '../models/hydro_data.dart';
import '../services/mqtt_service.dart';
import '../widgets/panduan_sheet.dart';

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

  Future<void> _pilihJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: draft.waktuMenit ~/ 60,
        minute: draft.waktuMenit % 60,
      ),
    );
    if (picked != null) {
      setState(() {
        draft.waktuMenit = picked.hour * 60 + picked.minute;
      });
    }
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = draft.tanggalManual.isBefore(today)
        ? today
        : draft.tanggalManual;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        draft.tanggalManual = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isJadwalAuto = draft.jadwalMode == 'AUTO';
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kontrol',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Atur target tanaman selada',
                              style: TextStyle(
                                color: Color(0xFFE6F4EC),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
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
                      ),
                    ],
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
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Mode cuaca',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1B2620),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5F2EA),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildModeChip(
                                      label: 'Kemarau',
                                      selected: draft.modeCuaca == 'PANAS',
                                      onTap: () => setState(() {
                                        draft.terapkanModeCuaca('PANAS');
                                      }),
                                    ),
                                    _buildModeChip(
                                      label: 'Hujan',
                                      selected: draft.modeCuaca == 'DINGIN',
                                      onTap: () => setState(() {
                                        draft.terapkanModeCuaca('DINGIN');
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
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
                          valueText: '${_formatRibuan(draft.tdsMax)} ppm',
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
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Waktu pemberian',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1B2620),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5F2EA),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildModeChip(
                                      label: 'Otomatis',
                                      selected: isJadwalAuto,
                                      onTap: () => setState(() {
                                        draft.jadwalMode = 'AUTO';
                                      }),
                                    ),
                                    _buildModeChip(
                                      label: 'Manual',
                                      selected: !isJadwalAuto,
                                      onTap: () => setState(() {
                                        draft.jadwalMode = 'MANUAL';
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        if (isJadwalAuto)
                          _buildStepperRow(
                            label: 'Jangka waktu',
                            valueText: draft.intervalFormatted,
                            onMinus: () => setState(() {
                              draft.intervalHari = (draft.intervalHari - 1)
                                  .clamp(1, 30);
                            }),
                            onPlus: () => setState(() {
                              draft.intervalHari = (draft.intervalHari + 1)
                                  .clamp(1, 30);
                            }),
                          )
                        else
                          _buildStepperRow(
                            label: 'Tanggal',
                            valueText: draft.tanggalFormatted,
                            onValueTap: _pilihTanggal,
                            onMinus: () => setState(() {
                              final now = DateTime.now();
                              final today = DateTime(
                                now.year,
                                now.month,
                                now.day,
                              );
                              final prev = draft.tanggalManual.subtract(
                                const Duration(days: 1),
                              );
                              draft.tanggalManual = prev.isBefore(today)
                                  ? today
                                  : prev;
                            }),
                            onPlus: () => setState(() {
                              draft.tanggalManual = draft.tanggalManual.add(
                                const Duration(days: 1),
                              );
                            }),
                          ),
                        const Divider(height: 1, color: Color(0xFFEAEFEA)),
                        _buildStepperRow(
                          label: 'Jam pemberian',
                          valueText: draft.waktuFormatted,
                          onValueTap: _pilihJam,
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
                            'Pada jadwal Otomatis, pompa pH Up, pH Down, dan Nutrisi aktif sesuai jangka waktu (contoh: 3 hari sekali) pada jam yang dipilih. Pada jadwal Manual, pemberian dilakukan tepat pada tanggal dan jam yang ditentukan. Ketuk nilai tanggal atau jam untuk memilih langsung.',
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

  Widget _buildModeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF11773C) : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF11773C),
          ),
        ),
      ),
    );
  }

  Widget _buildStepperRow({
    required String label,
    required String valueText,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    VoidCallback? onValueTap,
  }) {
    final valueWidget = SizedBox(
      width: 108,
      child: Text(
        valueText,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          height: 1.2,
          color: onValueTap != null
              ? const Color(0xFF11773C)
              : const Color(0xFF1B2620),
          decoration: onValueTap != null
              ? TextDecoration.underline
              : TextDecoration.none,
          decorationColor: const Color(0xFF11773C).withAlpha(110),
        ),
      ),
    );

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
          onValueTap != null
              ? InkWell(
                  onTap: onValueTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: valueWidget,
                  ),
                )
              : valueWidget,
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
