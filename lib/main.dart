import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'game/my_game.dart';
import 'ui/hud.dart';

void main() {
  // گرفتن همه‌ی خطاهای Flutter و نشون دادنشون روی صفحه
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Text(
          'ERROR:\n${details.exceptionAsString()}',
          style: const TextStyle(color: Colors.red, fontSize: 14),
        ),
      ),
    );
  };

  runApp(const MyApp());
}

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
            GameWidget(
              game: game,
              // اگه بازی خطا داد، متن خطا رو روی صفحه نشون بده
              errorBuilder: (context, error) {
                return Container(
                  color: Colors.black,
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Text(
                      'GAME ERROR:\n$error',
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ),
                );
              },
              loadingBuilder: (context) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              },
            ),
            Hud(game: game),
          ],
        ),
      ),
    );
  }
}