import 'package:flutter/material.dart';
import 'game_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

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

          // لوگوی بازی بالا وسط
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset(
                'assets/images/game_logo.png',
                height: 130,
              ),
            ),
          ),

          // آیکون دایره‌ای تلویزیون - بالا چپ
          Positioned(
            top: 20,
            left: 20,
            child: _CircleIconButton(
              imagePath: 'assets/images/ad_tv.png',
              size: 70,
              onTap: () {
                // فعلاً کاری نمی‌کنه
              },
            ),
          ),

          // آیکون دایره‌ای تلویزیون - بالا راست
          Positioned(
            top: 20,
            right: 20,
            child: _CircleIconButton(
              imagePath: 'assets/images/ad_tv.png',
              size: 70,
              onTap: () {
                // فعلاً کاری نمی‌کنه
              },
            ),
          ),

          // دکمه سبز شروع بازی وسط
          Center(
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 44,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ecc71),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.6),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'شروع بازی',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // دکمه قرمز تنظیمات (پایین راست)
          Positioned(
            bottom: 20,
            right: 20,
            child: GestureDetector(
              onTap: () {
                _showSettings(context);
              },
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFe74c3c),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.5),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.settings,
                  color: Colors.white,
                  size: 34,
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

// آیکون دایره‌ای با عکس
class _CircleIconButton extends StatelessWidget {
  final String imagePath;
  final double size;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.imagePath,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}