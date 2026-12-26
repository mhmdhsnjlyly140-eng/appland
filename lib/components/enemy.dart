import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'player.dart';

class Enemy extends PositionComponent with HasGameRef {
  final Player target;
  double speed = 40; // سرعت نرم‌تر
  int maxHealth = 4;
  int health = 4;
  bool isDead = false;
  double _attackCooldown = 0;
  double _hitFlashTimer = 0;

  // انیمیشن
  ui.Image? _idleSheet;
  ui.Image? _walkSheet;
  ui.Image? _punchSheet;
  ui.Image? _hurtSheet;
  ui.Image? _deathSheet;

  String _state = 'idle';
  int _row = 0;
  int _frame = 0;
  double _frameTimer = 0;

  double _stateTimer = 0;

  static const double _idleFrameTime = 0.50;
  static const double _walkFrameTime = 0.40;
  static const double _punchFrameTime = 0.10;
  static const double _hurtFrameTime = 0.15;
  static const double _deathFrameTime = 0.20;

  // منطق تکثیر
  bool isClone = false;
  bool _hasCloned = false;
  double _cloneCooldown = 2.0;
  double _reviveTimer = 0;

  Enemy({required this.target})
      : super(size: Vector2(70, 85), anchor: Anchor.bottomCenter);

  @override
  Future<void> onLoad() async {
    _idleSheet = await _safeLoad('enemy_idle_sheet.png');
    _walkSheet = await _safeLoad('enemy_walk_sheet.png');
    _punchSheet = await _safeLoad('enemy_punch_sheet.png');
    _hurtSheet = await _safeLoad('enemy_hurt_sheet.png');
    _deathSheet = await _safeLoad('enemy_death_sheet.png');
  }

  Future<ui.Image?> _safeLoad(String path) async {
    try {
      return await gameRef.images.load(path);
    } catch (e) {
      debugPrint('ENEMY LOAD ERROR ($path): $e');
      return null;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    if (_attackCooldown > 0) _attackCooldown -= dt;
    if (_hitFlashTimer > 0) _hitFlashTimer -= dt;
    if (_stateTimer > 0) _stateTimer -= dt;

    // تایمر تکثیر
    if (!isClone && !_hasCloned) {
      _cloneCooldown -= dt;
      if (_cloneCooldown <= 0) {
        _tryClone();
        return;
      }
    }

    // حرکت به سمت بازیکن
    final dir = target.position - position;
    if (dir.length > 5) {
      position += dir.normalized() * speed * dt;

      // تعیین جهت
      if (dir.y > 0.3) {
        _row = 0;
      } else if (dir.y < -0.3) {
        _row = 1;
      } else if (dir.x < 0) {
        _row = 2;
      } else if (dir.x > 0) {
        _row = 3;
      }

      if (_state == 'idle' || _state == 'walk') {
        _state = 'walk';
      }
    } else {
      if (_state == 'walk') {
        _state = 'idle';
        _frame = 0;
        _frameTimer = 0;
      }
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
      _state = 'punch';
      _frame = 0;
      _frameTimer = 0;
      _stateTimer = 0.35;
      target.takeDamage(isClone ? 1 : 2);
      _attackCooldown = 1.0;
    }

    // پایان حالت‌های موقت
    if (_stateTimer <= 0 &&
        (_state == 'punch' || _state == 'hurt')) {
      _state = 'idle';
      _frame = 0;
      _frameTimer = 0;
    }

    // پیشرفت انیمیشن
    _frameTimer += dt;
    final frameTime = _frameTimeForState();
    if (_frameTimer >= frameTime) {
      _frameTimer = 0;
      final total = _totalFramesForState();
      _frame = (_frame + 1) % total;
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
      clone.speed = 50;
      clone.position = position + Vector2(
        math.cos(angles[i]) * 80,
        math.sin(angles[i]) * 80,
      );
      final b = Rect.fromLTWH(
        gameRef.size.x * 0.18,
        gameRef.size.y * 0.42,
        gameRef.size.x * (0.82 - 0.18),
        gameRef.size.y * (0.78 - 0.42),
      );
      clone.position.x = clone.position.x.clamp(b.left, b.right);
      clone.position.y = clone.position.y.clamp(b.top, b.bottom);

      clones.add(clone);
      gameRef.add(clone);
    }

    isDead = true;
    removeFromParent();

    Future.delayed(const Duration(seconds: 3), () {
      _checkRevive(clones);
    });
  }

  void _checkRevive(List<Enemy> clones) {
    final aliveClones = clones.where((c) => !c.isDead && c.isMounted).toList();

    if (aliveClones.length == 1) {
      final lastClone = aliveClones.first;
      lastClone.isClone = false;
      lastClone._hasCloned = false;
      lastClone._cloneCooldown = 3.0;
      lastClone.maxHealth = 4;
      lastClone.health = 4;
      lastClone.speed = 40;
    } else if (aliveClones.length > 1) {
      Future.delayed(const Duration(seconds: 3), () {
        _checkRevive(aliveClones);
      });
    }
  }

  double _frameTimeForState() {
    switch (_state) {
      case 'idle':
        return _idleFrameTime;
      case 'walk':
        return _walkFrameTime;
      case 'punch':
        return _punchFrameTime;
      case 'hurt':
        return _hurtFrameTime;
      case 'death':
        return _deathFrameTime;
      default:
        return 1.0;
    }
  }

  int _totalFramesForState() {
    switch (_state) {
      case 'idle':
        return 4;
      case 'walk':
        return 8;
      case 'punch':
        return 5;
      case 'hurt':
        return 3;
      case 'death':
        return 4;
      default:
        return 1;
    }
  }

  ui.Image? _imageForState() {
    switch (_state) {
      case 'idle':
        return _idleSheet;
      case 'walk':
        return _walkSheet ?? _idleSheet;
      case 'punch':
        return _punchSheet ?? _idleSheet;
      case 'hurt':
        return _hurtSheet ?? _idleSheet;
      case 'death':
        return _deathSheet ?? _idleSheet;
      default:
        return _idleSheet;
    }
  }

  @override
  void render(Canvas canvas) {
    if (isDead) return;

    // اگه عکس داریم، عکس بکش
    final image = _imageForState();
    if (image != null) {
      final cols = _totalFramesForState();
      _drawFrame(canvas, image, _frame, _row, cols, 4);
    } else {
      // fallback: مربع قرمز یا خاکستری
      final bodyColor = _hitFlashTimer > 0
          ? Colors.white
          : (isClone ? Colors.grey : Colors.red);
      canvas.drawRect(size.toRect(), Paint()..color = bodyColor);
    }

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

  void _drawFrame(
    Canvas canvas,
    ui.Image image,
    int col,
    int row,
    int cols,
    int rows,
  ) {
    final frameW = image.width / cols;
    final frameH = image.height / rows;

    const padding = 0.05;

    final src = Rect.fromLTWH(
      col * frameW + frameW * padding,
      row * frameH + frameH * padding,
      frameW * (1 - 2 * padding),
      frameH * (1 - 2 * padding),
    );

    final dst = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawImageRect(image, src, dst, Paint());
  }

  void hit(int dmg) {
    if (isDead) return;
    health -= dmg;
    _hitFlashTimer = 0.1;

    if (health > 0) {
      _state = 'hurt';
      _frame = 0;
      _frameTimer = 0;
      _stateTimer = 0.30;
    } else {
      _state = 'death';
      _frame = 0;
      _frameTimer = 0;
      // بعد از ۰.۸ ثانیه حذف کن
      Future.delayed(const Duration(milliseconds: 800), () {
        isDead = true;
        try {
          (gameRef as dynamic).addScore(isClone ? 5 : 10);
        } catch (_) {}
        removeFromParent();
      });
    }
  }
}