import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import 'game_screen.dart';

/// Grid of levels the player can jump into directly. Anything up to and
/// including the current level is unlocked; a short preview of upcoming
/// locked levels is shown below that for context.
class LevelSelectScreen extends StatefulWidget {
  final ProgressService progress;

  const LevelSelectScreen({super.key, required this.progress});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  late ProgressService _progress;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  Future<void> _playLevel(int level) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(startLevel: level)),
    );
    final refreshed = await ProgressService.load();
    if (mounted) setState(() => _progress = refreshed);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final unlockedUpTo = progress.currentLevel;
    final totalShown = unlockedUpTo + 20;

    return Scaffold(
      backgroundColor: const Color(0xFF160A07),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/Lava_Sprint_gameplay_assets/bg3_asset.webp',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withValues(alpha: 0.45)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      ),
                      const Expanded(
                        child: Text(
                          'Select Level',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: totalShown,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      final level = index + 1;
                      final isUnlocked = level <= unlockedUpTo;
                      final isNext = level == unlockedUpTo;
                      final best = progress.bestMovesFor(level);
                      return _LevelTile(
                        level: level,
                        isUnlocked: isUnlocked,
                        isNext: isNext,
                        bestMoves: best,
                        onTap: isUnlocked ? () => _playLevel(level) : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  final int level;
  final bool isUnlocked;
  final bool isNext;
  final int? bestMoves;
  final VoidCallback? onTap;

  const _LevelTile({
    required this.level,
    required this.isUnlocked,
    required this.isNext,
    required this.bestMoves,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: isNext
                ? const LinearGradient(colors: [Color(0xFFFFC93C), Color(0xFFFF5A1F)])
                : null,
            color: isNext ? null : (isUnlocked ? Colors.black.withValues(alpha: 0.45) : Colors.black.withValues(alpha: 0.25)),
            border: Border.all(
              color: isNext ? Colors.transparent : Colors.white.withValues(alpha: isUnlocked ? 0.25 : 0.08),
            ),
          ),
          child: Center(
            child: isUnlocked
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$level',
                        style: TextStyle(
                          color: isNext ? Colors.black : Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (bestMoves != null)
                        Text(
                          '★ $bestMoves',
                          style: TextStyle(
                            color: isNext ? Colors.black87 : const Color(0xFFFFC93C),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  )
                : Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: 0.35), size: 20),
          ),
        ),
      ),
    );
  }
}
