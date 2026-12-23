import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'player.dart';

class Enemy extends PositionComponent with HasGameRef {
  final Player target;
  double speed = 100;
  int maxHealth = 4;
  int health = 4;
  bool isDead = false;
  double _attackCooldown = 0;

  Enemy({required this.target})
      : super(size: Vector2(50, 70), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    if (_attackCooldown > 0) {
      _attackCooldown -= dt;
    }

    final dir = target.position - position;
    if (dir.length > 5) {
      position += dir.normalized() * speed * dt;
    }

    if (position.distanceTo(target.position) < 40 && _attackCooldown <= 0) {
      target.takeDamage(1);
      _attackCooldown = 1.0;
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;

    // بدنه‌ی دشمن
    final bodyPaint = Paint()..color = Colors.red;
    canvas.drawRect(size.toRect(), bodyPaint);

    // نوار جان بالای سر
    final barWidth = size.x;
    const barHeight = 6.0;
    const barTop = -16.0;

    final bgPaint = Paint()..color = Colors.black54;
    canvas.drawRect(Rect.fromLTWH(0, barTop, barWidth, barHeight), bgPaint);

    final ratio = (health / maxHealth).clamp(0.0, 1.0);
    final hpPaint = Paint()..color = Colors.yellow;
    canvas.drawRect(
      Rect.fromLTWH(0, barTop, barWidth * ratio, barHeight),
      hpPaint,
    );
  }

  void hit(int dmg) {
    if (isDead) return;

    health -= dmg;
    if (health <= 0) {
      isDead = true;
      removeFromParent();
    }
  }
}