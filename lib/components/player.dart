import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;
  String action = 'idle';

  Player() : super(size: Vector2(60, 80));

  @override
  void update(double dt) {
    super.update(dt);
    position += moveDirection * speed * dt;
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = Colors.blue;
    canvas.drawRect(size.toRect(), paint);

    // نمایش وضعیت (برای تست)
    final tp = TextPainter(
      text: TextSpan(
        text: action,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(0, -20));
  }

  void punch() => action = 'punch';
  void kick() => action = 'kick';
}