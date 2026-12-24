import 'package:flutter/material.dart';
import 'menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _stage = 0;

  @override
  void initState() {
    super.initState();
    _runSequence();
  }

  Future<void> _runSequence() async {
    // ۵ ثانیه لوگوی تیم
    await Future.delayed(const Duration(seconds: 5));
    if (!mounted) return;
    setState(() => _stage = 1);

    // محو شدن
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _stage = 2);

    // ۳ ثانیه لوگوی بازی
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _stage = 3);

    // محو شدن
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MenuScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showStudio = _stage == 0 || _stage == 1;
    final showGame = _stage == 2 || _stage == 3;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black, // پس‌زمینه مشکی
      body: Stack(
        children: [
          AnimatedOpacity(
            opacity: _stage == 0 ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 800),
            child: Visibility(
              visible: showStudio,
              child: Center(
                child: Image.asset(
                  'assets/images/studio_logo.png',
                  fit: BoxFit.contain,
                  width: width * 0.7,
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: _stage == 2 ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 800),
            child: Visibility(
              visible: showGame,
              child: Center(
                child: Image.asset(
                  'assets/images/game_logo.png',
                  fit: BoxFit.contain,
                  width: width * 0.7,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}