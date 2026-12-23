import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'player.dart';

class Enemy extends PositionComponent with HasGameRef {
  final Player target;
  double speed = 100;
  int health = 2;
  bool isDead = false;

  Enemy({required this.target})
      : super(size: Vector2(50, 70), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    // حرکت به سمت بازیکن
    final dir = (target.position - position);
    if (dir.length > 5) {
      position += dir.normalized() * speed * dt;
    }

    // اگه به بازیکن رسید
    if (position.distanceTo(target.position) < 40) {
      target.takeDamage(1);
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;
    final paint = Paint()..color = Colors.red;
    canvas.drawRect(size.toRect(), paint);
  }

  void hit(int dmg) {
    health -= dmg;
    if (health <= 0) {
      isDead = true;
      removeFromParent();
    }
  }
}