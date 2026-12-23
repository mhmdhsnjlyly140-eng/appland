import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import '../components/player.dart';

class MyGame extends FlameGame with HasCollisionDetection {
  late Player player;
  double _joystickX = 0;
  double _joystickY = 0;

  @override
  Future<void> onLoad() async {
    player = Player();
    player.position = Vector2(size.x / 2, size.y / 2);
    add(player);
  }

  void setJoystick(double x, double y) {
    _joystickX = x;
    _joystickY = y;
    player.moveDirection = Vector2(x, y);
  }

  void punch() => player.punch();
  void kick() => player.kick();
}