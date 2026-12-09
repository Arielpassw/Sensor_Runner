import 'package:flutter/material.dart';
import 'game_state.dart';

class GamePainter extends CustomPainter {
  final GameState s;
  GamePainter(this.s) : super(repaint: s);

  @override
  void paint(Canvas c, Size size) {
    final rect = Offset.zero & size;

    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D1321), Color(0xFF1D2D50)],
        ).createShader(rect),
    );

    final py = size.height * 0.85;
    c.drawLine(
      Offset(0, py + GameState.playerR + 8),
      Offset(size.width, py + GameState.playerR + 8),
      Paint()
        ..color = const Color(0x558ECAE6)
        ..strokeWidth = 2,
    );

    for (final it in s.items) {
      final color = switch (it.type) {
        ItemType.coin => const Color(0xFFFFB703),
        ItemType.rock => const Color(0xFFEF476F),
        ItemType.shield => const Color(0xFF4CC9F0),
      };
      final center = Offset(it.x, it.y);
      c.drawCircle(
        center,
        it.r,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      c.drawCircle(center, it.r, Paint()..color = color);
    }

    final pc = Offset(s.playerX, py);
    if (s.shieldLeft > 0) {
      c.drawCircle(
        pc,
        GameState.playerR + 10,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xAA4CC9F0),
      );
    }
    c.drawCircle(
      pc,
      GameState.playerR,
      Paint()
        ..color = const Color(0xFF8ECAE6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    c.drawCircle(pc, GameState.playerR, Paint()..color = const Color(0xFFBDE7FF));

    if (s.flash > 0) {
      c.drawRect(
        rect,
        Paint()..color = const Color(0xFFEF476F).withValues(alpha: s.flash * 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => false;
}