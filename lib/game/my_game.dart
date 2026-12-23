import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../components/player.dart';
import '../components/enemy.dart';

class MyGame extends FlameGame with HasCollisionDetection {
  late Player player;
  double _spawnTimer = 0;

  @override
  Future<void> onLoad() async {
    player = Player();
    add(player);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (!isMounted || player.isMounted == false) return;
    if (player.position == Vector2.zero()) {
      player.position = Vector2(size.x / 2, size.y / 2);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _spawnTimer += dt;
    if (_spawnTimer > 2.0) {
      _spawnTimer = 0;
      _spawnEnemy();
    }
  }

  void _spawnEnemy() {
    final enemy = Enemy(target: player);
    enemy.position = Vector2(
      size.x + 30,
      size.y * (0.3 + 0.4 * (DateTime.now().millisecond / 1000)),
    );
    add(enemy);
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