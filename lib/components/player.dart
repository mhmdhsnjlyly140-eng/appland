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

    // حرکت
    position += moveDirection * speed * dt;

    // کول‌داون آسیب
    if (_damageCooldown > 0) {
      _damageCooldown -= dt;
    }

    // اگه حرکت نمی‌کنه، وضعیت رو idle کن
    if (moveDirection == Vector2.zero() && action != 'idle') {
      action = 'idle';
    }
  }

  @override
  void render(Canvas canvas) {
    // بدنه‌ی بازیکن
    final bodyPaint = Paint()..color = Colors.blue;
    canvas.drawRect(size.toRect(), bodyPaint);

    // نوار جان بالای سر
    final barWidth = size.x;
    final barHeight = 6.0;
    final barTop = -16.0;

    // پس‌زمینه‌ی نوار
    final bgPaint = Paint()..color = Colors.black54;
    canvas.drawRect(
      Rect.fromLTWH(0, barTop, barWidth, barHeight),
      bgPaint,
    );

    // نوار سبز (به نسبت جان)
    final ratio = (health / maxHealth).clamp(0.0, 1.0);
    final hpPaint = Paint()
      ..color = ratio > 0.5
          ? Colors.green
          : (ratio > 0.25 ? Colors.orange : Colors.red);
    canvas.drawRect(
      Rect.fromLTWH(0, barTop, barWidth * ratio, barHeight),
      hpPaint,
    );

    // متن وضعیت (برای تست)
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
    // هر چیزی که نزدیک بازیکن باشه و متد hit داشته باشه، آسیب می‌بینه
    for (final c in gameRef.children) {
      if (c is PositionComponent && c != this) {
        if (c.position.distanceTo(position) < 80) {
          try {
            (c as dynamic).hit(dmg);
          } catch (_) {
            // اشیایی که hit ندارن نادیده گرفته می‌شن
          }
        }
      }
    }
  }

  void takeDamage(int dmg) {
    if (_damageCooldown > 0) return;

    health -= dmg;
    if (health < 0) health = 0;
    _damageCooldown = 1.0;

    // اگه مرد، ریست ساده برای تست
    if (health <= 0) {
      health = maxHealth;
      position = Vector2(200, 200);
    }
  }
}