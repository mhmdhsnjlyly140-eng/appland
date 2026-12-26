import 'package:flutter/material.dart';
import '../game/my_game.dart';

class Hud extends StatelessWidget {
  final MyGame game;
  const Hud({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // جایگاه سکه و بلیت بالا چپ
        Positioned(
          top: 16,
          left: 16,
          child: Row(
            children: [
              _CurrencySlot(
                slotImage: 'assets/images/coin_slot.png',
                iconImage: 'assets/images/coin.png',
                value: game.coins,
              ),
              const SizedBox(width: 10),
              _CurrencySlot(
                slotImage: 'assets/images/ticket_slot.png',
                iconImage: 'assets/images/blue_ticket.png',
                value: game.blueTickets,
              ),
            ],
          ),
        ),

        // جوی‌استیک چپ
        Positioned(
          left: 40,
          bottom: 40,
          child: _Joystick(game: game),
        ),

        // چیدمان جدید دکمه‌ها (سمت راست)
        Positioned(
          right: 30,
          bottom: 30,
          child: SizedBox(
            width: 300,
            height: 260,
            child: Stack(
              children: [
                // ردیف بالا: VIP ۱ (وسط)
                Positioned(
                  top: 0,
                  left: 115,
                  child: _ActionButton(
                    imagePath: 'assets/images/btn_vip_spin.png',
                    size: 70,
                    onTap: game.vipSpin,
                  ),
                ),

                // ردیف وسط: مشت (چپ)
                Positioned(
                  top: 95,
                  left: 0,
                  child: _ActionButton(
                    imagePath: 'assets/images/btn_punch.png',
                    size: 80,
                    onTap: game.punch,
                  ),
                ),

                // ردیف وسط: لگد (وسط)
                Positioned(
                  top: 95,
                  left: 110,
                  child: _ActionButton(
                    imagePath: 'assets/images/btn_kick.png',
                    size: 80,
                    onTap: game.kick,
                  ),
                ),

                // ردیف وسط: VIP ۲ (راست)
                Positioned(
                  top: 95,
                  right: 0,
                  child: _ActionButton(
                    imagePath: 'assets/images/btn_vip_smash.png',
                    size: 70,
                    onTap: game.vipSmash,
                  ),
                ),

                // ردیف پایین: پرش (وسط)
                Positioned(
                  bottom: 0,
                  left: 110,
                  child: _ActionButton(
                    imagePath: 'assets/images/btn_jump.png',
                    size: 80,
                    onTap: game.jump,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  final String imagePath;
  final double size;
  final VoidCallback onTap;

  const _ActionButton({
    required this.imagePath,
    required this.size,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Opacity(
          opacity: 0.85,
          child: Image.asset(
            widget.imagePath,
            width: widget.size,
            height: widget.size,
          ),
        ),
      ),
    );
  }
}

class _CurrencySlot extends StatelessWidget {
  final String slotImage;
  final String iconImage;
  final int value;

  const _CurrencySlot({
    required this.slotImage,
    required this.iconImage,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 40,
      child: Stack(
        children: [
          Image.asset(
            slotImage,
            width: 120,
            height: 40,
            fit: BoxFit.fill,
          ),
          Positioned(
            left: 4,
            top: 2,
            child: Image.asset(
              iconImage,
              width: 34,
              height: 34,
            ),
          ),
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text(
                '$value',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      offset: Offset(1, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
  static const double _baseRadius = 60;
  static const double _knobRadius = 24;
  static const double _maxDistance = _baseRadius - _knobRadius;

  Offset _knobOffset = Offset.zero;
  bool _active = false;

  void _update(Offset localPosition) {
    const center = Offset(_baseRadius, _baseRadius);
    Offset delta = localPosition - center;

    if (delta.distance > _maxDistance) {
      delta = delta / delta.distance * _maxDistance;
    }

    setState(() => _knobOffset = delta);

    widget.game.setJoystick(
      delta.dx / _maxDistance,
      delta.dy / _maxDistance,
    );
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
            Container(
              width: _baseRadius * 2,
              height: _baseRadius * 2,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white54, width: 2),
              ),
            ),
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