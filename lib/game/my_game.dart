import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../components/player.dart';

class MyGame extends FlameGame {
  late Player player;

  @override
  Future<void> onLoad() async {
    player = Player();
    player.position = Vector2(size.x / 2, size.y / 2);
    add(player);
  }

  void setJoystick(double x, double y) {
    player.moveDirection = Vector2(x, y);
  }

  void punch() => player.punch();
  void kick() => player.kick();
  void jump() => player.jump();

  @override
  Color backgroundColor() => const Color(0xFF1a1a2e);
}