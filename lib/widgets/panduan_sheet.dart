import 'package:flutter/material.dart';

class PanduanSheet extends StatelessWidget {
  const PanduanSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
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
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF11773C),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Petunjuk Penggunaan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1B2620),
                      ),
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
            Flexible(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                shrinkWrap: true,
                children: const [
                  _GuideCard(
                    icon: Icons.touch_app_outlined,
                    iconColor: Color(0xFF11773C),
                    iconBg: Color(0xFFE5F2EA),
                    title: 'Cara Pakai Singkat',
                    children: [
                      _Bullet(
                        'Tab Home',
                        'Pantau grafik TDS & pH, angka sensor terbaru, dan saklar Mode Otomatis / Manual.',
                      ),
                      _Bullet(
                        'Tombol Cek TDS & Cek pH',
                        'Sensor TDS dan pH tidak diaktifkan terus-menerus untuk menjaga alat agar tidak cepat rusak. Tekan tombol Cek TDS / Cek pH saat ingin mengecek langsung.',
                      ),
                      _Bullet(
                        'Mode Manual',
                        'Matikan saklar Mode Otomatis untuk menekan tombol pompa Air, pH Up, pH Down, Nutrisi A, dan Nutrisi B.',
                      ),
                      _Bullet(
                        'Tab Kontrol',
                        'Atur target pH, TDS, tinggi air minimum, Mode Cuaca, dan jadwal pemberian.',
                      ),
                      _Bullet(
                        'Notifikasi Harian',
                        'Setiap jam 07.00 pagi muncul laporan kondisi tanaman (normal atau perlu dicek) di ikon lonceng.',
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _GuideCard(
                    icon: Icons.water_drop_outlined,
                    iconColor: Color(0xFF158A44),
                    iconBg: Color(0xFFDCFCE7),
                    title: '1. Patokan TDS / PPM (Mode Cuaca)',
                    children: [
                      _SectionLabel('Mode Kemarau (default)'),
                      _Bullet(
                        'Ideal: 600–700 ppm',
                        'Target utama ±650 ppm.',
                        dotColor: Color(0xFF158A44),
                      ),
                      _Bullet(
                        'Waspada: 701–800 ppm',
                        'Batas aman atas pada musim kemarau.',
                        dotColor: Color(0xFFD97706),
                      ),
                      _Bullet(
                        'Rendah / Kritis: < 600 ppm',
                        'Jangan terlalu lama, memicu daun menguning.',
                        dotColor: Color(0xFFDC2626),
                      ),
                      _Bullet(
                        'Tinggi / Kritis: > 800 ppm',
                        'Kelebihan nutrisi hanya bisa diturunkan dengan menambah air baru.',
                        dotColor: Color(0xFFDC2626),
                      ),
                      SizedBox(height: 6),
                      _SectionLabel('Mode Hujan'),
                      _Bullet(
                        'Ideal: 1.000–1.200 ppm',
                        'Nutrisi dapat sedikit lebih pekat saat musim hujan.',
                        dotColor: Color(0xFF158A44),
                      ),
                      _Bullet(
                        'Rendah / Tinggi',
                        '< 1.000 ppm (rendah) atau > 1.200 ppm (tinggi).',
                        dotColor: Color(0xFFDC2626),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _GuideCard(
                    icon: Icons.thermostat_outlined,
                    iconColor: Color(0xFFD97706),
                    iconBg: Color(0xFFFEF3C7),
                    title: '2. Patokan Suhu Air & Oksigen (DO)',
                    children: [
                      _Bullet(
                        'Ideal: 24–28 °C',
                        'Oksigen terlarut (DO) tinggi dan mudah diserap akar.',
                        dotColor: Color(0xFF158A44),
                      ),
                      _Bullet(
                        'Waspada: > 28–30 °C',
                        'Pantau kondisi air dan aliran aerator. Bila < 24 °C muncul info suhu rendah.',
                        dotColor: Color(0xFFD97706),
                      ),
                      _Bullet(
                        'Kritis: > 30 °C',
                        'Di atas 30–35 °C, oksigen mudah lepas walau memakai aerator. Suhu biasanya turun sekitar pukul 15.00.',
                        dotColor: Color(0xFFDC2626),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _GuideCard(
                    icon: Icons.science_outlined,
                    iconColor: Color(0xFF1A6D8A),
                    iconBg: Color(0xFFE0F2FE),
                    title: '3. Patokan pH Air',
                    children: [
                      _Bullet(
                        'Ideal: 5,5–6,5',
                        'Target kontrol sistem untuk pertumbuhan selada.',
                        dotColor: Color(0xFF158A44),
                      ),
                      _Bullet(
                        '< 5,5 (Terlalu Asam)',
                        'Koreksi dengan pH Up (Kalium Hidroksida / KOH 10%) untuk menaikkan pH.',
                        dotColor: Color(0xFFDC2626),
                      ),
                      _Bullet(
                        '> 6,5 (Terlalu Basa)',
                        'Koreksi dengan pH Down (Asam Fosfat / H₃PO₄ 10%) untuk menurunkan pH.',
                        dotColor: Color(0xFFDC2626),
                      ),
                      _Bullet(
                        'Referensi lapangan',
                        'Air normal / sumur bor umumnya memiliki pH 6,0–7,0.',
                        dotColor: Color(0xFF1A6D8A),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _GuideCard(
                    icon: Icons.schedule_rounded,
                    iconColor: Color(0xFF11773C),
                    iconBg: Color(0xFFE5F2EA),
                    title: '4. Jadwal Pemberian',
                    children: [
                      _Bullet(
                        'Otomatis',
                        'Pilih jangka waktu (misal 3 hari sekali) dan jam pemberian.',
                      ),
                      _Bullet(
                        'Manual',
                        'Pilih tanggal dan jam pemberian tertentu. Ketuk angka tanggal/jam untuk memilih lewat kalender atau jam.',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final List<Widget> children;

  const _GuideCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B2620),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4, top: 2),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Color(0xFF11773C),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String title;
  final String desc;
  final Color? dotColor;

  const _Bullet(this.title, this.desc, {this.dotColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor ?? const Color(0xFF11773C),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.38,
                  color: Color(0xFF495A50),
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1B2620),
                    ),
                  ),
                  TextSpan(text: desc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
