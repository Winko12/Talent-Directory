import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:isar/isar.dart';
import 'package:lottie/lottie.dart';

import 'main_shell.dart';

class AnimatedSplashScreen extends StatefulWidget {
  final Isar isar;
  const AnimatedSplashScreen({super.key, required this.isar});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _startSequence();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startSequence() async {
    FlutterNativeSplash.remove();

    // 1. STATIC START: Pause on the first frame for a "premium" hold
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    // 2. PLAY ANIMATION
    _controller.forward();

    // 3. TRANSITION TO APP: Wait for animation to finish
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim, secAnim) => MainShell(isar: widget.isar),
        transitionsBuilder: (context, anim, secAnim, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 1000), // Smooth fade
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // The Premium Gradient Decoration
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2E1A47), // Deep Night Purple
              Color(0xFF4B2C82), // Royal Violet
              Color(0xFF6A4FB1), // Soft Lavender-Purple
            ],
            stops: [0.1, 0.5, 0.9],
          ),
        ),
        child: SizedBox.expand(
          child: Lottie.asset(
            'assets/animations/splash_logo.json',
            controller: _controller,
            fit: BoxFit.contain, // Ensures full-screen coverage
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            onLoaded: (composition) {
              _controller.duration = composition.duration;
            },
          ),
        ),
      ),
    );
  }
}
