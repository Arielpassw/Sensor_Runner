import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_page.dart';
import 'sensor_controller.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  ControlMode mode = ControlMode.accelerometer;
  int best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => best = p.getInt('best') ?? 0);
  }

  String _description(ControlMode m) {
    switch (m) {
      case ControlMode.accelerometer:
        return 'Gravedad: inclina el teléfono izquierda o derecha.';
      case ControlMode.gyroscope:
        return 'Giroscopio: gira el teléfono para impulsar la bola con inercia.';
      case ControlMode.touch:
        return 'Táctil: arrastra con el dedo (ideal si no hay sensores).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1321), Color(0xFF1D2D50)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'SENSOR RUNNER',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFFB703),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Mejor puntuación: $best',
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 32),
                SegmentedButton<ControlMode>(
                  segments: const [
                    ButtonSegment(
                      value: ControlMode.accelerometer,
                      label: Text('Gravedad'),
                      icon: Icon(Icons.screen_rotation),
                    ),
                    ButtonSegment(
                      value: ControlMode.gyroscope,
                      label: Text('Giroscopio'),
                      icon: Icon(Icons.rotate_right),
                    ),
                    ButtonSegment(
                      value: ControlMode.touch,
                      label: Text('Táctil'),
                      icon: Icon(Icons.touch_app),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => setState(() => mode = s.first),
                ),
                const SizedBox(height: 12),
                Text(
                  _description(mode),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(220, 56)),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('JUGAR', style: TextStyle(fontSize: 18)),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => GamePage(mode: mode)),
                    );
                    _loadBest();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}