import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'game_painter.dart';
import 'game_state.dart';
import 'sensor_controller.dart';

class GamePage extends StatefulWidget {
  final ControlMode mode;
  const GamePage({super.key, required this.mode});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final GameState game = GameState();
  final SensorController sensors = SensorController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double? _touchX;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SharedPreferences.getInstance().then((p) => game.best = p.getInt('best') ?? 0);
    sensors.start(widget.mode);
    _ticker = createTicker(_onTick)..start();
    WakelockPlus.enable(); // la pantalla no se apaga mientras se juega
  }

  void _onTick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (dt <= 0 || dt > 0.1) return;

    double? tilt, rotation, touch;
    switch (widget.mode) {
      case ControlMode.accelerometer:
        tilt = _clamp1(-sensors.accelX / 4.9);
        break;
      case ControlMode.gyroscope:
        rotation = sensors.gyroY;
        break;
      case ControlMode.touch:
        touch = _touchX;
        break;
    }

    game.update(dt, tilt: tilt, rotation: rotation, touch: touch);

    if (game.gameOver && !_saved) {
      _saved = true;
      _saveBest();
    }
  }

  double _clamp1(double v) => v < -1 ? -1 : (v > 1 ? 1 : v);

  Future<void> _saveBest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('best', game.best);
  }

  void _onButton() {
    if (game.levelUpPending) {
      game.startNextLevel();
    } else if (game.gameOver || !game.started) {
      _saved = false;
      game.start();
    } else {
      game.resume();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) game.pause();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    sensors.dispose();
    game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (d) => _touchX = d.localPosition.dx,
        onPanUpdate: (d) => _touchX = d.localPosition.dx,
        onPanEnd: (_) => _touchX = null,
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(builder: (context, c) {
                game.resize(c.maxWidth, c.maxHeight);
                return CustomPaint(
                  painter: GamePainter(game),
                  size: Size.infinite,
                );
              }),
            ),
            SafeArea(child: Hud(game: game)),
            ListenableBuilder(
              listenable: game,
              builder: (context, _) => _overlay(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overlay() {
    if (game.playing) return const SizedBox.shrink();

    final String title;
    if (game.gameOver) {
      title = game.victory ? '¡Victoria!' : 'Game Over';
    } else if (game.levelUpPending) {
      title = '¡Nivel ${game.level}!';
    } else {
      title = game.started ? 'Pausa' : 'Sensor Runner';
    }

    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (game.gameOver) ...[
                Text('Puntos: ${game.score}'),
                Text('Mejor: ${game.best}'),
                Text('Monedas: ${game.coins}  ·  Nivel: ${game.level}'),
                const SizedBox(height: 12),
              ] else if (game.levelUpPending) ...[
                const Text(
                  'Subes de nivel.\nLa velocidad aumenta y habrá más rocas.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ] else
                const Text(
                  'Inclina, gira o arrastra para mover la bola.\n'
                  'Recoge monedas, evita rocas y toma los escudos azules.',
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _onButton,
                child: Text(
                  game.levelUpPending
                      ? 'Comenzar nivel ${game.level}'
                      : (game.gameOver || !game.started ? 'Jugar' : 'Continuar'),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Menú'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Hud extends StatelessWidget {
  final GameState game;
  const Hud({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('${game.score}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const Spacer(),
                Chip(label: Text('Nivel ${game.level}')),
              ],
            ),
            Row(
              children: [
                for (int i = 0; i < GameState.startLives; i++)
                  Icon(
                    i < game.lives ? Icons.favorite : Icons.favorite_border,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                const Spacer(),
                if (game.shieldLeft > 0)
                  Text('Escudo ${game.shieldLeft.ceil()} s',
                      style: const TextStyle(color: Colors.lightBlueAccent)),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: game.progress, minHeight: 6),
            Text('Monedas ${game.coins}/${GameState.winCoins}',
                style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}