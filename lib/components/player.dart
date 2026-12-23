import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;

  Sprite? _sprite;
  String _error = '';

  Player() : super(size: Vector2(120, 150), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    try {
      final image = await gameRef.images.load('player_idle.png');
      _sprite = Sprite(image);
    } catch (e) {
      _error = e.toString();
      debugPrint('PLAYER LOAD ERROR: $_error');
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += moveDirection * speed * dt;
  }

  @override
  void render(Canvas canvas) {
    if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      // اگه عکس لود نشد، مربع سبز + متن خطا
      canvas.drawRect(size.toRect(), Paint()..color = Colors.green);

      if (_error.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            text: _error,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              backgroundColor: Colors.black,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 600);
        tp.paint(canvas, const Offset(0, -40));
      }
    }
  }
}