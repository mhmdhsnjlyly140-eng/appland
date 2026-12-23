import 'package:flutter/material.dart';
import 'game/my_game.dart';
import 'ui/hud.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = MyGame();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Stack(
          children: [
            GameWidget(game: game),
            Hud(game: game),
          ],
        ),
      ),
    );
  }
}