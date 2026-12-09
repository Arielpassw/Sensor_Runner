import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum ItemType { coin, rock, shield }

class Falling {
  double x;
  double y;
  final double r;
  final double baseSpeed;
  final ItemType type;
  bool done = false;

  Falling({
    required this.x,
    required this.y,
    required this.r,
    required this.baseSpeed,
    required this.type,
  });
}

class GameState extends ChangeNotifier {
  static const double playerR = 18;
  static const int winCoins = 60;   // condición de victoria
  static const int startLives = 3;  // condición de derrota: llegar a 0

  final _rnd = Random();

  double width = 360, height = 640;
  double playerX = 180;
  double _vx = 0;
  final List<Falling> items = [];

  int coins = 0, lives = startLives, best = 0;
  double elapsed = 0, _spawnTimer = 0, shieldLeft = 0, flash = 0;
  bool started = false, playing = false, gameOver = false, victory = false;

  int _shownLevel = 1;          // último nivel que el jugador ya vio
  bool levelUpPending = false;  // true mientras se muestra la pantalla de nivel nuevo

  // Puntuación: monedas valen 10 y sobrevivir da 2 puntos por segundo
  int get score => coins * 10 + (elapsed * 2).floor();
  // Dificultad progresiva: cada 10 monedas sube un nivel
  int get level => 1 + coins ~/ 10;
  double get speedMul => 1 + (level - 1) * 0.12;
  double get progress => min(1.0, coins / winCoins);

  void resize(double w, double h) {
    width = w;
    height = h;
    if (!playing) playerX = w / 2;
  }

  void start() {
    items.clear();
    coins = 0;
    lives = startLives;
    elapsed = 0;
    _spawnTimer = 0;
    shieldLeft = 0;
    flash = 0;
    _vx = 0;
    playerX = width / 2;
    started = true;
    playing = true;
    gameOver = false;
    victory = false;
    levelUpPending = false;
    _shownLevel = 1;
    notifyListeners();
  }

  /// Se llama al pulsar "Comenzar nivel X" en la pantalla de nivel nuevo.
  void startNextLevel() {
    items.clear();
    _spawnTimer = 0;
    levelUpPending = false;
    playing = true;
    notifyListeners();
  }

  void pause() {
    if (playing) {
      playing = false;
      notifyListeners();
    }
  }

  void resume() {
    if (started && !gameOver && !levelUpPending) {
      playing = true;
      notifyListeners();
    }
  }

  /// [tilt]: -1..1 (acelerómetro), [rotation]: rad/s (giroscopio), [touch]: píxeles (táctil)
  void update(double dt, {double? tilt, double? rotation, double? touch}) {
    if (!playing) return;

    if (touch != null) {
      playerX += (touch - playerX) * min(1.0, dt * 12);
      _vx = 0;
    } else if (rotation != null) {
      // Giroscopio: la rotación empuja la bola y la inercia la frena
      _vx += rotation * dt * width * 0.6;
      _vx *= exp(-dt * 2.5);
      playerX += _vx * dt;
    } else if (tilt != null) {
      final target = width / 2 + tilt * (width / 2 - playerR);
      playerX += (target - playerX) * min(1.0, dt * 10);
      _vx = 0;
    }

    if (playerX < playerR) {
      playerX = playerR;
      _vx = 0;
    }
    if (playerX > width - playerR) {
      playerX = width - playerR;
      _vx = 0;
    }

    elapsed += dt;
    shieldLeft = max(0.0, shieldLeft - dt);
    flash = max(0.0, flash - dt);

    _spawnTimer -= dt;
    if (_spawnTimer <= 0) {
      _spawn();
      _spawnTimer = max(0.28, 0.9 / speedMul) * (0.75 + _rnd.nextDouble() * 0.5);
    }

    final py = height * 0.85;
    for (final it in items) {
      it.y += it.baseSpeed * speedMul * dt;
      if (it.done) continue;
      final dx = it.x - playerX;
      final dy = it.y - py;
      if (sqrt(dx * dx + dy * dy) < it.r + playerR) {
        it.done = true;
        _collide(it);
        if (gameOver || levelUpPending) break;
      }
    }

    if (levelUpPending) {
      items.clear();
    } else {
      items.removeWhere((it) => it.done || it.y > height + 40);
    }

    notifyListeners();
  }

  void _spawn() {
    final roll = _rnd.nextDouble();
    final rockChance = min(0.5, 0.25 + (level - 1) * 0.05);
    final ItemType t;
    if (roll < 0.03) {
      t = ItemType.shield;
    } else if (roll < 0.03 + rockChance) {
      t = ItemType.rock;
    } else {
      t = ItemType.coin;
    }
    final r = t == ItemType.rock ? 16.0 : (t == ItemType.shield ? 13.0 : 11.0);
    items.add(Falling(
      x: r + _rnd.nextDouble() * (width - 2 * r),
      y: -30,
      r: r,
      baseSpeed: t == ItemType.rock ? 170 : 150,
      type: t,
    ));
  }

  void _collide(Falling it) {
    if (it.type == ItemType.coin) {
      coins++;
      HapticFeedback.selectionClick();
      if (coins >= winCoins) {
        _finish(true);
        return;
      }
      if (level > _shownLevel) {
        _shownLevel = level;
        levelUpPending = true;
        playing = false; // pausa hasta que el jugador pulse el botón
        HapticFeedback.mediumImpact();
      }
    } else if (it.type == ItemType.shield) {
      shieldLeft = 5;
      HapticFeedback.lightImpact();
    } else {
      if (shieldLeft > 0) {
        HapticFeedback.lightImpact();
      } else {
        lives--;
        flash = 0.4;
        HapticFeedback.heavyImpact();
        if (lives <= 0) _finish(false);
      }
    }
  }

  void _finish(bool won) {
    playing = false;
    gameOver = true;
    victory = won;
    levelUpPending = false;
    if (score > best) best = score;
  }
}