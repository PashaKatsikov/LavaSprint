import 'package:shared_preferences/shared_preferences.dart';

/// Persists long-term player progress across sessions.
class ProgressService {
  static const _kLevel = 'current_level';
  static const _kScore = 'total_score';
  static const _kLevelsCompleted = 'levels_completed';
  static const _kStreak = 'current_streak';
  static const _kBestStreak = 'best_streak';
  static const _kBestMoves = 'best_moves_level_'; // + level
  static const _kMineralsSorted = 'minerals_sorted';

  final SharedPreferences _prefs;
  ProgressService._(this._prefs);

  static Future<ProgressService> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ProgressService._(prefs);
  }

  int get currentLevel => _prefs.getInt(_kLevel) ?? 1;
  set currentLevel(int value) => _prefs.setInt(_kLevel, value);

  int get totalScore => _prefs.getInt(_kScore) ?? 0;
  set totalScore(int value) => _prefs.setInt(_kScore, value);

  int get levelsCompleted => _prefs.getInt(_kLevelsCompleted) ?? 0;
  set levelsCompleted(int value) => _prefs.setInt(_kLevelsCompleted, value);

  int get currentStreak => _prefs.getInt(_kStreak) ?? 0;
  set currentStreak(int value) => _prefs.setInt(_kStreak, value);

  int get bestStreak => _prefs.getInt(_kBestStreak) ?? 0;
  set bestStreak(int value) => _prefs.setInt(_kBestStreak, value);

  int get mineralsSorted => _prefs.getInt(_kMineralsSorted) ?? 0;
  set mineralsSorted(int value) => _prefs.setInt(_kMineralsSorted, value);

  int? bestMovesFor(int level) => _prefs.getInt('$_kBestMoves$level');
  void setBestMovesFor(int level, int moves) =>
      _prefs.setInt('$_kBestMoves$level', moves);

  void addScore(int amount) => totalScore = totalScore + amount;

  void registerLevelWin({required int level, required int moves, required int mineralsMoved}) {
    levelsCompleted = levelsCompleted + 1;
    currentStreak = currentStreak + 1;
    if (currentStreak > bestStreak) bestStreak = currentStreak;
    mineralsSorted = mineralsSorted + mineralsMoved;
    final best = bestMovesFor(level);
    if (best == null || moves < best) setBestMovesFor(level, moves);
    if (level >= currentLevel) currentLevel = level + 1;
  }

  void registerLevelFail() {
    currentStreak = 0;
  }
}
