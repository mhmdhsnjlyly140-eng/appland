import 'package:flutter/material.dart';
import '../game/my_game.dart';

class Hud extends StatelessWidget {
  final MyGame game;
  const Hud({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // جوی‌استیک سمت چپ
        Positioned(
          left: 30,
          bottom: 40,
          child: _Joystick(game: game),
        ),
        // دکمه‌ها سمت راست
        Positioned(
          right: 30,
          bottom: 40,
          child: Column(
            children: [
              _RoundButton(
                label: '👊',
                onTap: game.punch,
              ),
              const SizedBox(height: 20),
              _RoundButton(
                label: '🦵',
                onTap: game.kick,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _RoundButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onTap(),
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.6),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(fontSize: 28)),
      ),
    );
  }
}

class _Joystick extends StatelessWidget {
  final MyGame game;
  const _Joystick({required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        final dx = details.delta.dx / 50;
        final dy = details.delta.dy / 50;
        game.setJoystick(dx.clamp(-1, 1), dy.clamp(-1, 1));
      },
      onPanEnd: (_) => game.setJoystick(0, 0),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}