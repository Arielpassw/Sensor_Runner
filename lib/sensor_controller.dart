import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

enum ControlMode { accelerometer, gyroscope, touch }

class SensorController {
  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  /// Componente X de la gravedad (filtrada). En reposo ≈ 0.
  double accelX = 0;

  /// Velocidad de rotación alrededor del eje Y (rad/s).
  double gyroY = 0;

  void start(ControlMode mode) {
    stop();
    if (mode == ControlMode.accelerometer) {
      _accSub = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen((e) {
        // Filtro paso bajo para suavizar el temblor de la mano
        accelX += (e.x - accelX) * 0.25;
      });
    } else if (mode == ControlMode.gyroscope) {
      _gyroSub = gyroscopeEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen((e) => gyroY = e.y);
    }
  }

  void stop() {
    _accSub?.cancel();
    _gyroSub?.cancel();
    _accSub = null;
    _gyroSub = null;
    accelX = 0;
    gyroY = 0;
  }

  void dispose() => stop();
}