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

          // اسم بازی بالا وسط
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'بازگشت به محله',
                style: TextStyle(
                  fontSize: 48,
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

          // دکمه تنظیمات بالا چپ
          Positioned(
            top: 16,
            left: 16,
            child: _CircleIconButton(
              icon: Icons.settings,
              color: const Color(0xFFe74c3c),
              size: 70,
              onTap: () => _showSettings(context),
            ),
          ),

          // آیکون تبلیغ بالا راست
          Positioned(
            top: 10,
            right: 10,
            child: _ImageCircleButton(
              imagePath: 'assets/images/icon_ad.png',
              size: 90,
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
                    horizontal: 46,
                    vertical: 18,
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
                          fontSize: 28,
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

          // منوی پایین کارتونی
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white24, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _BottomIconItem(
                      imagePath: 'assets/images/icon_home.png',
                      label: 'خانه',
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _BottomIconItem(
                      imagePath: 'assets/images/icon_heroes.png',
                      label: 'قهرمانان',
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _BottomIconItem(
                      imagePath: 'assets/images/icon_shop.png',
                      label: 'فروشگاه',
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _BottomIconItem(
                      imagePath: 'assets/images/icon_ad.png',
                      label: 'تبلیغ',
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _BottomIconItem(
                      imagePath: 'assets/images/icon_daily.png',
                      label: 'جایزه روزانه',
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

// دکمه دایره‌ای با آیکون (تنظیمات)
class _CircleIconButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.onTap,
  });

  @override
  State<_CircleIconButton> createState() => _CircleIconButtonState();
}

class _CircleIconButtonState extends State<_CircleIconButton> {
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
          alignment: Alignment.center,
          child: Icon(
            widget.icon,
            color: Colors.white,
            size: widget.size * 0.55,
          ),
        ),
      ),
    );
  }
}

// دکمه دایره‌ای با عکس (آیکون‌های کارتونی)
class _ImageCircleButton extends StatefulWidget {
  final String imagePath;
  final double size;
  final VoidCallback onTap;

  const _ImageCircleButton({
    required this.imagePath,
    required this.size,
    required this.onTap,
  });

  @override
  State<_ImageCircleButton> createState() => _ImageCircleButtonState();
}

class _ImageCircleButtonState extends State<_ImageCircleButton> {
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
        child: Image.asset(
          widget.imagePath,
          width: widget.size,
          height: widget.size,
        ),
      ),
    );
  }
}

// آیتم‌های منوی پایین با عکس
class _BottomIconItem extends StatefulWidget {
  final String imagePath;
  final String label;
  final VoidCallback onTap;

  const _BottomIconItem({
    required this.imagePath,
    required this.label,
    required this.onTap,
  });

  @override
  State<_BottomIconItem> createState() => _BottomIconItemState();
}

class _BottomIconItemState extends State<_BottomIconItem> {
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
            Image.asset(
              widget.imagePath,
              width: 56,
              height: 56,
            ),
            const SizedBox(height: 2),
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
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
          ],
        ),
      ),
    );
  }
}