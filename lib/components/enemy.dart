import 'dart:math' as math;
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

  // منطق تکثیر
  bool isClone = false;
  bool _hasCloned = false;
  double _cloneCooldown = 2.0; // بعد از ۲ ثانیه تکثیر
  int _cloneCount = 0; // تعداد کلون‌های زنده‌ی این گروه
  double _reviveTimer = 0;
  bool _isRevived = false;

  Enemy({required this.target})
      : super(size: Vector2(45, 65), anchor: Anchor.bottomCenter);

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    if (_attackCooldown > 0) _attackCooldown -= dt;
    if (_hitFlashTimer > 0) _hitFlashTimer -= dt;

    // تایمر تکثیر
    if (!isClone && !_hasCloned) {
      _cloneCooldown -= dt;
      if (_cloneCooldown <= 0) {
        _tryClone();
      }
    }

    // حرکت به سمت بازیکن
    final dir = target.position - position;
    if (dir.length > 5) {
      position += dir.normalized() * speed * dt;
    }

    // محدوده‌ی خاکی
    final b = Rect.fromLTWH(
      gameRef.size.x * 0.18,
      gameRef.size.y * 0.42,
      gameRef.size.x * (0.82 - 0.18),
      gameRef.size.y * (0.78 - 0.42),
    );
    position.x = position.x.clamp(b.left, b.right);
    position.y = position.y.clamp(b.top, b.bottom);

    // حمله به بازیکن
    if (position.distanceTo(target.position) < 45 && _attackCooldown <= 0) {
      target.takeDamage(1);
      _attackCooldown = 1.0;
    }
  }

  void _tryClone() {
    if (_hasCloned || isClone) return;
    _hasCloned = true;

    final clones = <Enemy>[];
    const totalClones = 4;
    final angles = [0.0, 1.57, 3.14, 4.71];

    for (int i = 0; i < totalClones; i++) {
      final clone = Enemy(target: target);
      clone.isClone = true;
      clone.maxHealth = 1;
      clone.health = 1;
      clone.speed = 60;
      clone.position = position + Vector2(
        math.cos(angles[i]) * 80,
        math.sin(angles[i]) * 80,
      );
      // محدود کردن به محدوده
      final b = Rect.fromLTWH(
        gameRef.size.x * 0.18,
        gameRef.size.y * 0.42,
        gameRef.size.x * (0.82 - 0.18),
        gameRef.size.y * (0.78 - 0.42),
      );
      clone.position.x = clone.position.x.clamp(b.left, b.right);
      clone.position.y = clone.position.y.clamp(b.top, b.bottom);

      // این کلون‌ها به اصلی وصل می‌شن
      clone._cloneCount = _cloneCount + 1;
      clones.add(clone);
      gameRef.add(clone);
    }

    // این اصلی هم می‌میره (جاش رو به کلون‌ها می‌ده)
    isDead = true;
    removeFromParent();

    // بعد از مردن ۳ کلون، آخرین کلون به اصلی تبدیل می‌شه
    Future.delayed(const Duration(seconds: 3), () {
      _checkRevive(clones);
    });
  }

  void _checkRevive(List<Enemy> clones) {
    // کلون‌هایی که هنوز زنده‌ان
    final aliveClones = clones.where((c) => !c.isDead && c.isMounted).toList();

    // اگه فقط ۱ کلون مونده، تبدیل به اصلی می‌شه
    if (aliveClones.length == 1) {
      final lastClone = aliveClones.first;
      lastClone.isClone = false;
      lastClone._hasCloned = false;
      lastClone._cloneCooldown = 3.0; // بعد از ۳ ثانیه دوباره تکثیر
      lastClone.maxHealth = 4;
      lastClone.health = 4;
      lastClone.speed = 50;
    }
    // اگه ۲ تا یا بیشتر موندن، صبر کن
    else if (aliveClones.length > 1) {
      Future.delayed(const Duration(seconds: 3), () {
        _checkRevive(aliveClones);
      });
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;

    // رنگ: اصلی = قرمز، کلون = خاکستری
    final bodyColor = _hitFlashTimer > 0
        ? Colors.white
        : (isClone ? Colors.grey : Colors.red);

    final bodyPaint = Paint()..color = bodyColor;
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
      Paint()..color = isClone ? Colors.grey : Colors.yellow,
    );
  }

  void hit(int dmg) {
    if (isDead) return;
    health -= dmg;
    _hitFlashTimer = 0.1;
    if (health <= 0) {
      isDead = true;
      try {
        (gameRef as dynamic).addScore(isClone ? 5 : 10);
      } catch (_) {}
      removeFromParent();
    }
  }
}