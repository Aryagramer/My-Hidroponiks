import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'screens/kontrol_screen.dart';
import 'services/mqtt_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const HeydroMonitorApp());
}

class HeydroMonitorApp extends StatefulWidget {
  const HeydroMonitorApp({super.key});

  @override
  State<HeydroMonitorApp> createState() => _HeydroMonitorAppState();
}

class _HeydroMonitorAppState extends State<HeydroMonitorApp> {
  final MqttService _mqttService = MqttService();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _mqttService.connect();
  }

  @override
  void dispose() {
    _mqttService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Hidroponikse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF3F7F4),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF11773C)),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: _mqttService,
        builder: (context, _) {
          return Scaffold(
            body: _selectedIndex == 0
                ? HomeScreen(mqtt: _mqttService)
                : KontrolScreen(mqtt: _mqttService),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF11773C),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavTab(
                      index: 0,
                      icon: Icons.home_outlined,
                      label: 'Home',
                    ),
                    _buildNavTab(
                      index: 1,
                      icon: Icons.tune_rounded,
                      label: 'Kontrol',
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavTab({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? const Color(0xFF11773C) : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isSelected ? const Color(0xFF11773C) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
