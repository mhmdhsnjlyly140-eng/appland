import 'package:flutter/material.dart';
import 'game_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2b1b4d),
              Color(0xFF1a1a2e),
              Color(0xFF0f0f1a),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // دکمه‌های منو در وسط صفحه
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // سمت چپ: قهرمانان + فروشگاه
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CartoonMenuButton(
                          label: 'قهرمانان',
                          icon: Icons.people,
                          color: const Color(0xFF6a4cff),
                          onTap: () {
                            // بعداً پر می‌شه
                          },
                        ),
                        const SizedBox(height: 20),
                        _CartoonMenuButton(
                          label: 'فروشگاه',
                          icon: Icons.shopping_cart,
                          color: const Color(0xFFff8c42),
                          onTap: () {
                            // بعداً پر می‌شه
                          },
                        ),
                      ],
                    ),

                    const SizedBox(width: 40),

                    // وسط: خانه
                    _HomePanel(
                      onStart: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const GameScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(width: 40),

                    // سمت راست: تبلیغ + جایزه روزانه
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CartoonMenuButton(
                          label: 'تبلیغ',
                          icon: Icons.play_circle_fill,
                          color: const Color(0xFF2ecc71),
                          onTap: () {
                            _showAdDialog(context);
                          },
                        ),
                        const SizedBox(height: 20),
                        _CartoonMenuButton(
                          label: 'جایزه روزانه',
                          icon: Icons.card_giftcard,
                          color: const Color(0xFFe91e63),
                          onTap: () {
                            // بعداً پر می‌شه
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // آیکون بالای صفحه (برای تبلیغ) — بعداً عکسش رو بده
              Positioned(
                top: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54, width: 3),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.star,
                      color: Colors.yellow,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAdDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2b1b4d),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'تبلیغ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'اینجا می‌تونی یه تبلیغ ببینی و جایزه بگیری!',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'نگاه کردن تبلیغ',
              style: TextStyle(color: Colors.greenAccent, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// 🎨 دکمه‌های کارتونی
class _CartoonMenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CartoonMenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🏠 پنل وسط (خانه)
class _HomePanel extends StatelessWidget {
  final VoidCallback onStart;
  const _HomePanel({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3b2a6b),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'خانه',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Icon(
            Icons.home,
            color: Colors.white70,
            size: 60,
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onStart,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF2ecc71),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.5),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'شروع بازی',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}