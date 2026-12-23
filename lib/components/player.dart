import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;

  ui.Image? _idleImage;
  ui.Image? _walkImage;

  int _row = 0;
  int _frame = 0;
  double _frameTimer = 0;
  static const double _frameTime = 0.20; // سرعت انیمیشن (کمتر = کندتر)

  bool _isWalking = false;

  Player() : super(size: Vector2(100, 125), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    try {
      _idleImage = await gameRef.images.load('player_idle.png');
    } catch (e) {
      debugPrint('IDLE LOAD ERROR: $e');
    }

    try {
      _walkImage = await gameRef.images.load('player_walk_sheet.png');
    } catch (e) {
      debugPrint('WALK LOAD ERROR: $e');
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (moveDirection != Vector2.zero()) {
      _isWalking = true;
      position += moveDirection * speed * dt;

      if (moveDirection.y > 0.3) {
        _row = 0;
      } else if (moveDirection.y < -0.3) {
        _row = 1;
      } else if (moveDirection.x < 0) {
        _row = 2;
      } else if (moveDirection.x > 0) {
        _row = 3;
      }

      _frameTimer += dt;
      if (_frameTimer >= _frameTime) {
        _frameTimer = 0;
        _frame = (_frame + 1) % 4;
      }
    } else {
      _isWalking = false;
      _frame = 0;
      _frameTimer = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    if (_isWalking && _walkImage != null) {
      _drawFrame(canvas, _walkImage!, _frame, _row, 4, 4);
    } else if (_idleImage != null) {
      _drawFullImage(canvas, _idleImage!);
    } else {
      canvas.drawRect(size.toRect(), Paint()..color = Colors.green);
    }
  }

  void _drawFullImage(Canvas canvas, ui.Image image) {
    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final dst = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawImageRect(image, src, dst, Paint());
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

    // کمی برش از حاشیه‌ها برای کاهش لرزش
    const padding = 0.02; // ۲٪ از هر طرف
    final src = Rect.fromLTWH(
      col * frameW + frameW * padding,
      row * frameH + frameH * padding,
      frameW * (1 - 2 * padding),
      frameH * (1 - 2 * padding),
    );

    final dst = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawImageRect(image, src, dst, Paint());
  }
}