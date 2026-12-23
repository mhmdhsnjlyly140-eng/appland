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
          left: 40,
          bottom: 40,
          child: _Joystick(game: game),
        ),
        // دکمه‌ها سمت راست
        Positioned(
          right: 40,
          bottom: 40,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundButton(label: '👊', onTap: game.punch),
              const SizedBox(height: 20),
              _RoundButton(label: '🦵', onTap: game.kick),
              const SizedBox(height: 20),
              _RoundButton(label: '🦘', onTap: game.jump),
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

class _Joystick extends StatefulWidget {
  final MyGame game;
  const _Joystick({required this.game});

  @override
  State<_Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<_Joystick> {
  static const double _baseRadius = 60; // شعاع دایره‌ی بزرگ
  static const double _knobRadius = 24; // شعاع دایره‌ی کوچیک
  static const double _maxDistance = _baseRadius - _knobRadius;

  Offset _knobOffset = Offset.zero;
  bool _active = false;

  void _update(Offset localPosition) {
    // مرکز دایره‌ی بزرگ
    const center = Offset(_baseRadius, _baseRadius);
    Offset delta = localPosition - center;

    // محدود کردن به داخل دایره‌ی بزرگ
    if (delta.distance > _maxDistance) {
      delta = delta / delta.distance * _maxDistance;
    }

    setState(() => _knobOffset = delta);

    // نرمال‌سازی به بازه‌ی -1 تا 1
    final dx = delta.dx / _maxDistance;
    final dy = delta.dy / _maxDistance;
    widget.game.setJoystick(dx, dy);
  }

  void _reset() {
    setState(() {
      _knobOffset = Offset.zero;
      _active = false;
    });
    widget.game.setJoystick(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        _active = true;
        _update(details.localPosition);
      },
      onPanUpdate: (details) {
        if (_active) _update(details.localPosition);
      },
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: SizedBox(
        width: _baseRadius * 2,
        height: _baseRadius * 2,
        child: Stack(
          children: [
            // دایره‌ی بزرگ (پایه)
            Container(
              width: _baseRadius * 2,
              height: _baseRadius * 2,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white54, width: 2),
              ),
            ),
            // دایره‌ی کوچیک (دسته)
            Positioned(
              left: _baseRadius + _knobOffset.dx - _knobRadius,
              top: _baseRadius + _knobOffset.dy - _knobRadius,
              child: Container(
                width: _knobRadius * 2,
                height: _knobRadius * 2,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}