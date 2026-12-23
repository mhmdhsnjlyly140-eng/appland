import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;
  String action = 'idle';

  int maxHealth = 10;
  int health = 10;
  double _damageCooldown = 0;

  Player() : super(size: Vector2(60, 80), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);

    position += moveDirection * speed * dt;

    if (_damageCooldown > 0) {
      _damageCooldown -= dt;
    }

    if (moveDirection == Vector2.zero()) {
      action = 'idle';
    }
  }

  @override
  void render(Canvas canvas) {
    final bodyPaint = Paint()..color = Colors.blue;
    canvas.drawRect(size.toRect(), bodyPaint);

    final barWidth = size.x;
    const barHeight = 6.0;
    const barTop = -16.0;

    final bgPaint = Paint()..color = Colors.black54;
    canvas.drawRect(Rect.fromLTWH(0, barTop, barWidth, barHeight), bgPaint);

    final ratio = (health / maxHealth).clamp(0.0, 1.0);
    final hpPaint = Paint()
      ..color = ratio > 0.5
          ? Colors.green
          : (ratio > 0.25 ? Colors.orange : Colors.red);
    canvas.drawRect(
      Rect.fromLTWH(0, barTop, barWidth * ratio, barHeight),
      hpPaint,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: action,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(0, -32));
  }

  void punch() {
    action = 'punch';
    _attack(dmg: 1);
  }

  void kick() {
    action = 'kick';
    _attack(dmg: 2);
  }

  void _attack({required int dmg}) {
    for (final c in gameRef.children) {
      if (c is PositionComponent && c != this) {
        if (c.position.distanceTo(position) < 80) {
          try {
            (c as dynamic).hit(dmg);
          } catch (_) {}
        }
      }
    }
  }

  void takeDamage(int dmg) {
    if (_damageCooldown > 0) return;

    health -= dmg;
    if (health < 0) health = 0;
    _damageCooldown = 1.0;

    if (health <= 0) {
      health = maxHealth;
      position = Vector2(200, 200);
    }
  }
}