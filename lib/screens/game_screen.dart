import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/my_game.dart';
import '../ui/hud.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = MyGame();
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          Hud(game: game),
        ],
      ),
    );
  }
}