import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../services/progress_service.dart';
import '../widgets/vessel_widget.dart';

class GameScreen extends StatefulWidget {
  final int? startLevel;

  const GameScreen({super.key, this.startLevel});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameController? _controller;
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    ProgressService.load().then((progress) {
      if (!mounted) return;
      final controller = GameController(progress, startLevel: widget.startLevel);
      controller.addListener(_onGameChanged);
      setState(() => _controller = controller);
    });
  }

  void _onGameChanged() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {});
    if (controller.isWon && !_dialogShown) {
      _dialogShown = true;
      Future.delayed(const Duration(milliseconds: 350), _showWinDialog);
    } else if (controller.isStuck && !_dialogShown) {
      _dialogShown = true;
      Future.delayed(const Duration(milliseconds: 200), _showStuckDialog);
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onGameChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _showWinDialog() {
    final controller = _controller!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ResultDialog(
        title: 'Level Complete!',
        color: const Color(0xFF2ECC71),
        icon: Icons.emoji_events_rounded,
        message: 'Score +${controller.sessionScore}   •   Moves ${controller.moves}',
        primaryLabel: 'Next Level',
        onPrimary: () {
          Navigator.of(context).pop();
          _dialogShown = false;
          controller.goToNextLevel();
        },
        secondaryLabel: 'Menu',
        onSecondary: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showStuckDialog() {
    final controller = _controller!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ResultDialog(
        title: 'No Moves Left',
        color: const Color(0xFFE8342A),
        icon: Icons.block_rounded,
        message: 'This arrangement can\'t be solved further. Restart the level?',
        primaryLabel: 'Restart',
        onPrimary: () {
          Navigator.of(context).pop();
          _dialogShown = false;
          controller.restartLevel();
        },
        secondaryLabel: 'Menu',
        onSecondary: () {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: const Color(0xFF160A07),
      body: controller == null
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF7A29)))
          : Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/Lava_Sprint_gameplay_assets/bg1_asset.webp',
                  fit: BoxFit.cover,
                ),
                Container(color: Colors.black.withValues(alpha: 0.35)),
                SafeArea(
                  child: Column(
                    children: [
                      _TopBar(controller: controller, onExit: () => Navigator.of(context).pop()),
                      _HudRow(controller: controller),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          child: _VesselGrid(controller: controller),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18, top: 4),
                        child: _RestartButton(controller: controller),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final GameController controller;
  final VoidCallback onExit;
  const _TopBar({required this.controller, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: onExit,
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          ),
          Expanded(
            child: Text(
              'Level ${controller.level}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _HudRow extends StatelessWidget {
  final GameController controller;
  const _HudRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    final m = controller.elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = controller.elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _HudItem(
              icon: Icons.stars_rounded,
              label: 'Score',
              value: '${controller.progress.totalScore + (controller.isWon ? 0 : controller.sessionScore)}',
            ),
            _HudItem(icon: Icons.swap_vert_rounded, label: 'Moves', value: '${controller.moves}'),
            _HudItem(icon: Icons.timer_outlined, label: 'Time', value: '$m:$s'),
            _HudItem(icon: Icons.local_fire_department_rounded, label: 'Streak', value: '${controller.progress.currentStreak}'),
          ],
        ),
      ),
    );
  }
}

class _HudItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _HudItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFFC93C), size: 18),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
      ],
    );
  }
}

class _VesselGrid extends StatelessWidget {
  final GameController controller;
  const _VesselGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    final vessels = controller.vessels;
    final crossAxisCount = vessels.length <= 6 ? 3 : 3;
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vessels.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.62,
        crossAxisSpacing: 10,
        mainAxisSpacing: 14,
      ),
      itemBuilder: (context, index) {
        return VesselWidget(
          vessel: vessels[index],
          isSelected: controller.selectedIndex == index,
          isStuck: controller.isStuck,
          onTap: () => controller.tapVessel(index),
        );
      },
    );
  }
}

class _RestartButton extends StatelessWidget {
  final GameController controller;
  const _RestartButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: controller.restartLevel,
      style: TextButton.styleFrom(
        backgroundColor: Colors.black.withValues(alpha: 0.45),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.refresh_rounded, color: Colors.white),
      label: const Text('Restart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  final String title;
  final String message;
  final Color color;
  final IconData icon;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  const _ResultDialog({
    required this.title,
    required this.message,
    required this.color,
    required this.icon,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF20120B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 56),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSecondary,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(secondaryLabel, style: const TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onPrimary,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(primaryLabel, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
