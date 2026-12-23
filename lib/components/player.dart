import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;

  Sprite? _idleSprite;
  SpriteSheet? _walkSheet;

  int _row = 0; // 0=جلو, 1=عقب, 2=چپ, 3=راست
  int _frame = 0;
  double _frameTimer = 0;
  const double _frameTime = 0.12;

  bool _isWalking = false;

  Player() : super(size: Vector2(120, 150), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    try {
      final idleImage = await gameRef.images.load('player_idle.png');
      _idleSprite = Sprite(idleImage);
    } catch (e) {
      debugPrint('IDLE LOAD ERROR: $e');
    }

    try {
      final walkImage = await gameRef.images.load('player_walk_sheet.png');
      _walkSheet = SpriteSheet(
        image: walkImage,
        srcSize: Vector2(walkImage.width / 4, walkImage.height / 4),
      );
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

      // تعیین ردیف بر اساس جهت
      if (moveDirection.y > 0.3) {
        _row = 0; // پایین/جلو
      } else if (moveDirection.y < -0.3) {
        _row = 1; // بالا/عقب
      } else if (moveDirection.x < 0) {
        _row = 2; // چپ
      } else if (moveDirection.x > 0) {
        _row = 3; // راست
      }

      // پیشرفت انیمیشن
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
    if (_isWalking && _walkSheet != null) {
      final sprite = _walkSheet!.getSprite(_frame, _row);
      sprite.render(canvas, size: size);
    } else if (_idleSprite != null) {
      _idleSprite!.render(canvas, size: size);
    } else {
      // fallback: مربع سبز
      canvas.drawRect(size.toRect(), Paint()..color = Colors.green);
    }
  }
}