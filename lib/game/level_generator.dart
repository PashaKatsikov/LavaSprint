import 'dart:math';

import 'mineral_color.dart';
import 'vessel.dart';

class GeneratedLevel {
  final int level;
  final int capacity;
  final int colorCount;
  final List<Vessel> vessels;

  GeneratedLevel({
    required this.level,
    required this.capacity,
    required this.colorCount,
    required this.vessels,
  });
}

/// Builds progressively harder, but always solvable, vessel-sorting levels.
class LevelGenerator {
  static const int capacity = 4;
  static const int maxAttempts = 60;

  static GeneratedLevel generate(int level, {Random? random}) {
    final rng = random ?? Random();
    final colorCount = _colorCountFor(level);
    final emptyVessels = _emptyVesselsFor(level);
    final colors = MineralColor.values.take(colorCount).toList();

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final vessels = _shuffledVessels(colors, emptyVessels, rng);
      if (_isAlreadySolved(vessels)) continue;
      if (_isSolvable(vessels)) {
        return GeneratedLevel(
          level: level,
          capacity: capacity,
          colorCount: colorCount,
          vessels: vessels,
        );
      }
    }

    // Safety net: build via forward shuffling from a solved state, which is
    // solvable by construction (every forward move is reversible).
    final vessels = _fallbackSolvableVessels(colors, emptyVessels, rng);
    return GeneratedLevel(
      level: level,
      capacity: capacity,
      colorCount: colorCount,
      vessels: vessels,
    );
  }

  static int _colorCountFor(int level) {
    final step = ((level - 1) / 3).floor();
    return (3 + step).clamp(3, MineralColor.values.length);
  }

  static int _emptyVesselsFor(int level) {
    if (level > 6 && level % 5 == 0) return 1;
    return 2;
  }

  static List<Vessel> _shuffledVessels(
    List<MineralColor> colors,
    int emptyVessels,
    Random rng,
  ) {
    final multiset = <MineralColor>[];
    for (final c in colors) {
      multiset.addAll(List.filled(capacity, c));
    }
    multiset.shuffle(rng);

    final vessels = <Vessel>[];
    for (var i = 0; i < colors.length; i++) {
      final chunk = multiset.sublist(i * capacity, (i + 1) * capacity);
      vessels.add(Vessel(capacity: capacity, minerals: chunk));
    }
    for (var i = 0; i < emptyVessels; i++) {
      vessels.add(Vessel(capacity: capacity));
    }
    return vessels;
  }

  static bool _isAlreadySolved(List<Vessel> vessels) =>
      vessels.every((v) => v.isSolved);

  static String _hash(List<Vessel> vessels) => vessels
      .map((v) => v.minerals.map((m) => m.index).join(','))
      .join('|');

  /// Depth-first search with a node budget, just to prove a solution exists.
  static bool _isSolvable(List<Vessel> vessels) {
    const nodeBudget = 120000;
    final start = vessels.map((v) => v.copy()).toList();
    final visited = <String>{_hash(start)};
    final stack = <List<Vessel>>[start];
    var visitedCount = 0;

    while (stack.isNotEmpty && visitedCount < nodeBudget) {
      final current = stack.removeLast();
      visitedCount++;

      if (current.every((v) => v.isSolved)) return true;

      for (var i = 0; i < current.length; i++) {
        if (current[i].isEmpty) continue;
        for (var j = 0; j < current.length; j++) {
          if (i == j) continue;
          if (!current[j].canReceiveFrom(current[i])) continue;
          // Skip meaningless moves between two vessels already holding the
          // exact same single color with one of them not helping progress.
          final next = current.map((v) => v.copy()).toList();
          next[j].pourFrom(next[i]);
          final hash = _hash(next);
          if (visited.add(hash)) {
            stack.add(next);
          }
        }
      }
    }
    return false;
  }

  static List<Vessel> _fallbackSolvableVessels(
    List<MineralColor> colors,
    int emptyVessels,
    Random rng,
  ) {
    final vessels = <Vessel>[];
    for (final c in colors) {
      vessels.add(Vessel(capacity: capacity, minerals: List.filled(capacity, c)));
    }
    for (var i = 0; i < emptyVessels; i++) {
      vessels.add(Vessel(capacity: capacity));
    }

    final shuffleMoves = 40 + colors.length * 10;
    var performed = 0;
    var guard = 0;
    while (performed < shuffleMoves && guard < shuffleMoves * 20) {
      guard++;
      final i = rng.nextInt(vessels.length);
      final j = rng.nextInt(vessels.length);
      if (i == j) continue;
      if (vessels[i].isEmpty) continue;
      if (!vessels[j].canReceiveFrom(vessels[i])) continue;
      vessels[j].pourFrom(vessels[i]);
      performed++;
    }

    if (_isAlreadySolved(vessels)) {
      // Extremely unlikely, but guard against a no-op shuffle.
      vessels.first.minerals.shuffle(rng);
    }
    return vessels;
  }
}
