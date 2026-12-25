import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'player.dart';

class Enemy extends PositionComponent with HasGameRef {
  final Player target;
  double speed = 50;
  int maxHealth = 4;
  int health = 4;
  bool isDead = false;
  double _attackCooldown = 0;
  double _hitFlashTimer = 0;

  Enemy({required this.target})
      : super(size: Vector2(45, 65), anchor: Anchor.bottomCenter);

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    if (_attackCooldown > 0) _attackCooldown -= dt;
    if (_hitFlashTimer > 0) _hitFlashTimer -= dt;

    final dir = target.position - position;
    if (dir.length > 5) {
      position += dir.normalized() * speed * dt;
    }

    // محدوده‌ی خاکی (هماهنگ با my_game.dart)
    final b = Rect.fromLTWH(
      gameRef.size.x * 0.18,
      gameRef.size.y * 0.38,
      gameRef.size.x * (0.82 - 0.18),
      gameRef.size.y * (0.78 - 0.38),
    );
    position.x = position.x.clamp(b.left, b.right);
    position.y = position.y.clamp(b.top, b.bottom);

    if (position.distanceTo(target.position) < 45 && _attackCooldown <= 0) {
      target.takeDamage(1);
      _attackCooldown = 1.0;
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;

    // بدنه‌ی دشمن (مربع قرمز)
    final bodyPaint = Paint()
      ..color = _hitFlashTimer > 0 ? Colors.white : Colors.red;
    canvas.drawRect(size.toRect(), bodyPaint);

    // نوار جان
    final w = size.x;
    const barHeight = 5.0;
    const barTop = -10.0;

    canvas.drawRect(
      Rect.fromLTWH(0, barTop, w, barHeight),
      Paint()..color = Colors.black54,
    );

    final ratio = (health / maxHealth).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(0, barTop, w * ratio, barHeight),
      Paint()..color = Colors.yellow,
    );
  }

  void hit(int dmg) {
    if (isDead) return;
    health -= dmg;
    _hitFlashTimer = 0.1;
    if (health <= 0) {
      isDead = true;
      try {
        (gameRef as dynamic).addScore(10);
      } catch (_) {}
      removeFromParent();
    }
  }
}