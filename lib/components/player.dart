import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;

  Player() : super(size: Vector2(60, 80), anchor: Anchor.center);

  @override
  void update(double dt) {
    super.update(dt);
    position += moveDirection * speed * dt;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), Paint()..color = Colors.blue);
  }

  void punch() {}
  void kick() {}
  void jump() {}
  void takeDamage(int dmg) {}
}