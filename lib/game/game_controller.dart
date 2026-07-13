import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import 'level_generator.dart';
import 'vessel.dart';

class PourEvent {
  final int from;
  final int to;
  const PourEvent(this.from, this.to);
}

/// Drives a single play session: level generation, move validation, scoring
/// and persistence.
class GameController extends ChangeNotifier {
  final ProgressService progress;
  final Random _rng = Random();

  late int level;
  late List<Vessel> vessels;
  int? selectedIndex;
  int moves = 0;
  int sessionScore = 0;
  bool isWon = false;
  bool isStuck = false;
  DateTime? _levelStart;
  Duration elapsed = Duration.zero;
  Timer? _ticker;

  PourEvent? lastPour;

  GameController(this.progress, {int? startLevel}) {
    level = startLevel ?? progress.currentLevel;
    _startLevel();
  }

  void _startLevel() {
    final generated = LevelGenerator.generate(level, random: _rng);
    vessels = generated.vessels;
    selectedIndex = null;
    moves = 0;
    isWon = false;
    isStuck = false;
    lastPour = null;
    _levelStart = DateTime.now();
    elapsed = Duration.zero;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_levelStart != null && !isWon) {
        elapsed = DateTime.now().difference(_levelStart!);
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void restartLevel() {
    progress.registerLevelFail();
    _startLevel();
  }

  void goToNextLevel() {
    level += 1;
    _startLevel();
  }

  void tapVessel(int index) {
    if (isWon) return;
    if (selectedIndex == null) {
      if (vessels[index].isEmpty) return;
      selectedIndex = index;
      notifyListeners();
      return;
    }

    if (selectedIndex == index) {
      selectedIndex = null;
      notifyListeners();
      return;
    }

    final from = vessels[selectedIndex!];
    final to = vessels[index];
    if (to.canReceiveFrom(from)) {
      final amount = to.pourFrom(from);
      if (amount > 0) {
        moves += 1;
        sessionScore += amount * 2;
        lastPour = PourEvent(selectedIndex!, index);
      }
      selectedIndex = null;
      _checkWin();
    } else {
      // Selecting a new source vessel instead of an invalid target.
      selectedIndex = vessels[index].isEmpty ? null : index;
    }
    notifyListeners();
  }

  void _checkWin() {
    if (vessels.every((v) => v.isSolved)) {
      isWon = true;
      _ticker?.cancel();
      final movesBonus = max(0, 60 - moves) * 5;
      final timeBonus = max(0, 120 - elapsed.inSeconds) * 2;
      sessionScore += movesBonus + timeBonus + 100;
      progress.addScore(sessionScore);
      progress.registerLevelWin(
        level: level,
        moves: moves,
        mineralsMoved: vessels.fold(0, (sum, v) => sum + v.minerals.length),
      );
    } else {
      isStuck = !_hasAnyLegalMove();
    }
  }

  bool _hasAnyLegalMove() {
    for (var i = 0; i < vessels.length; i++) {
      if (vessels[i].isEmpty) continue;
      for (var j = 0; j < vessels.length; j++) {
        if (i == j) continue;
        if (vessels[j].canReceiveFrom(vessels[i])) return true;
      }
    }
    return false;
  }

  int get bestMoves => progress.bestMovesFor(level) ?? 0;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
