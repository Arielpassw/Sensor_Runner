import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'menu_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const SensorRunnerApp());
}

class SensorRunnerApp extends StatelessWidget {
  const SensorRunnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensor Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFFFB703),
      ),
      home: const MenuPage(),
    );
  }
}