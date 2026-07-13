import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'home_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  static const String _vertical =
      'assets/Lava_Sprint_additional_assets/Vertical_Loading_Screen.webp';
  static const String _horizontal =
      'assets/Lava_Sprint_additional_assets/Horizontal_Loading_Screen.webp';
  static const String _logo =
      'assets/Lava_Sprint_additional_assets/Game_Name.webp';

  late final AnimationController _barController;
  bool _finishing = false;
  int _dots = 0;
  Timer? _dotsTimer;

  @override
  void initState() {
    super.initState();
    // Allow both orientations while the splash/loading screen is visible.
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Keep the controller's own bounds at the default 0.0-1.0 so the later
    // animateTo(1.0) isn't silently clamped — only the repeating "shimmer"
    // phase is restricted, via repeat()'s own min/max, not the
    // constructor's lowerBound/upperBound.
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(min: 0.05, max: 0.28, reverse: true);

    _dotsTimer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      setState(() => _dots = (_dots + 1) % 4);
    });

    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final started = DateTime.now();
    await _precacheAssets();
    // Keep the loading screen visible for a minimum, comfortable duration.
    final elapsed = DateTime.now().difference(started);
    final minDuration = const Duration(milliseconds: 1400);
    if (elapsed < minDuration) {
      await Future.delayed(minDuration - elapsed);
    }
    if (!mounted) return;

    setState(() => _finishing = true);
    _barController.stop();
    await _barController.animateTo(
      1.0,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
    );
    if (!mounted) return;

    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondary) => const HomeScreen(),
        transitionsBuilder: (context, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<void> _precacheAssets() async {
    final assets = <String>[
      _vertical,
      _horizontal,
      _logo,
      'assets/Lava_Sprint_gameplay_assets/platform_asset.webp',
      'assets/Lava_Sprint_gameplay_assets/bg1_asset.webp',
      'assets/Lava_Sprint_gameplay_assets/bg2_asset.webp',
      'assets/Lava_Sprint_gameplay_assets/bg3_asset.webp',
    ];
    if (!mounted) return;
    for (final asset in assets) {
      if (!mounted) return;
      try {
        await precacheImage(AssetImage(asset), context);
      } catch (_) {
        // Ignore individual asset failures; the app can still run.
      }
    }
  }

  @override
  void dispose() {
    _dotsTimer?.cancel();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF160A07),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final bg = orientation == Orientation.portrait ? _vertical : _horizontal;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(bg, fit: BoxFit.cover),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Loading${'.' * _dots}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _ProgressBar(controller: _barController, finishing: _finishing),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final AnimationController controller;
  final bool finishing;

  const _ProgressBar({required this.controller, required this.finishing});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 14,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: controller.value.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFC93C), Color(0xFFFF5A1F)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF7A29).withValues(alpha: 0.7),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
