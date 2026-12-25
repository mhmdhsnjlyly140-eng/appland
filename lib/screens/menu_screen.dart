import 'package:flutter/material.dart';
import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _startPressed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // پس‌زمینه کوچه
          Image.asset(
            'assets/images/menu_bg.png',
            fit: BoxFit.cover,
          ),

          // اسم بازی بالا وسط با فونت درشت کارتونی
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'بازگشت به محله',
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFFFFD54F),
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      offset: const Offset(4, 4),
                      blurRadius: 6,
                    ),
                    Shadow(
                      color: const Color(0xFFE65100),
                      offset: const Offset(2, 2),
                      blurRadius: 2,
                    ),
                  ],
                  letterSpacing: 2,
                ),
              ),
            ),
          ),

          // دکمه تنظیمات (بالا چپ - جای تلویزیون قبلی)
          Positioned(
            top: 20,
            left: 20,
            child: _CartoonCircleButton(
              icon: Icons.settings,
              color: const Color(0xFFe74c3c),
              size: 72,
              onTap: () => _showSettings(context),
            ),
          ),

          // تلویزیون تبلیغ (بالا راست)
          Positioned(
            top: 20,
            right: 20,
            child: _CartoonCircleButton(
              imagePath: 'assets/images/ad_tv.png',
              size: 80,
              onTap: () {},
            ),
          ),

          // دکمه سبز شروع بازی وسط
          Center(
            child: GestureDetector(
              onTapDown: (_) => setState(() => _startPressed = true),
              onTapUp: (_) {
                setState(() => _startPressed = false);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              },
              onTapCancel: () => setState(() => _startPressed = false),
              child: AnimatedScale(
                scale: _startPressed ? 0.92 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 22,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ecc71),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.7),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'شروع بازی',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              offset: Offset(2, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // منوی پایین (کارتونی)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BottomMenuItem(
                      icon: Icons.people,
                      label: 'قهرمانان',
                      color: const Color(0xFF6a4cff),
                      onTap: () {},
                    ),
                    const SizedBox(width: 20),
                    _BottomMenuItem(
                      icon: Icons.shopping_cart,
                      label: 'فروشگاه',
                      color: const Color(0xFFff8c42),
                      onTap: () {},
                    ),
                    const SizedBox(width: 20),
                    _BottomMenuItem(
                      icon: Icons.card_giftcard,
                      label: 'جایزه روزانه',
                      color: const Color(0xFFe91e63),
                      onTap: () {},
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

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'تنظیمات',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'تنظیمات فعلاً خالی است.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'بستن',
              style: TextStyle(color: Colors.greenAccent, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// دکمه دایره‌ای کارتونی
class _CartoonCircleButton extends StatefulWidget {
  final String? imagePath;
  final IconData? icon;
  final Color color;
  final double size;
  final VoidCallback onTap;

  const _CartoonCircleButton({
    this.imagePath,
    this.icon,
    this.color = Colors.white,
    required this.size,
    required this.onTap,
  });

  @override
  State<_CartoonCircleButton> createState() => _CartoonCircleButtonState();
}

class _CartoonCircleButtonState extends State<_CartoonCircleButton> {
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
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.imagePath != null
              ? ClipOval(
                  child: Image.asset(
                    widget.imagePath!,
                    fit: BoxFit.cover,
                  ),
                )
              : Icon(
                  widget.icon,
                  color: Colors.white,
                  size: widget.size * 0.55,
                ),
        ),
      ),
    );
  }
}

// آیتم‌های منوی پایین
class _BottomMenuItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BottomMenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_BottomMenuItem> createState() => _BottomMenuItemState();
}

class _BottomMenuItemState extends State<_BottomMenuItem> {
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
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              alignment: Alignment.center,
              child: Icon(
                widget.icon,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}