import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/my_game.dart';
import '../ui/hud.dart';
import 'settings_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late MyGame game;

  @override
  void initState() {
    super.initState();
    game = MyGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          Hud(game: game),

          // دکمه پاز (استپ) بالا راست
          Positioned(
            top: 16,
            right: 16,
            child: GestureDetector(
              onTap: () {
                game.togglePause();
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: const Color(0xFF1a1a2e),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text(
                      'بازی متوقف شد',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          game.togglePause();
                        },
                        child: const Text(
                          'ادامه',
                          style: TextStyle(color: Colors.greenAccent),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          game.togglePause();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'تنظیمات',
                          style: TextStyle(color: Colors.yellow),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.of(context).pop();
                        },
                        child: const Text(
                          'خروج',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: Image.asset(
                'assets/images/icon_pause.png',
                width: 70,
                height: 70,
              ),
            ),
          ),
        ],
      ),
    );
  }
}