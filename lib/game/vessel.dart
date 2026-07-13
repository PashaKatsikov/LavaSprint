import 'mineral_color.dart';

/// A single vessel that holds a vertical stack of minerals.
/// Index 0 is the bottom of the vessel, the last index is the top.
class Vessel {
  final int capacity;
  final List<MineralColor> minerals;

  Vessel({required this.capacity, List<MineralColor>? minerals})
      : minerals = minerals ?? <MineralColor>[];

  bool get isEmpty => minerals.isEmpty;
  bool get isFull => minerals.length >= capacity;
  int get freeSpace => capacity - minerals.length;

  MineralColor? get topColor => minerals.isEmpty ? null : minerals.last;

  /// Number of consecutive same-colored minerals counted from the top.
  int get topRunLength {
    if (minerals.isEmpty) return 0;
    final top = minerals.last;
    var count = 0;
    for (var i = minerals.length - 1; i >= 0; i--) {
      if (minerals[i] == top) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  /// A vessel is "solved" when it is either empty or completely full with
  /// a single mineral color.
  bool get isSolved {
    if (minerals.isEmpty) return true;
    if (minerals.length != capacity) return false;
    final first = minerals.first;
    return minerals.every((m) => m == first);
  }

  bool canReceiveFrom(Vessel other) {
    if (other.isEmpty) return false;
    if (isFull) return false;
    if (isEmpty) return true;
    return topColor == other.topColor;
  }

  /// How many units would move if [other] poured into this vessel.
  int transferAmount(Vessel other) {
    if (!canReceiveFrom(other)) return 0;
    return other.topRunLength < freeSpace ? other.topRunLength : freeSpace;
  }

  /// Pours from [other] into this vessel, mutating both. Returns the number
  /// of units transferred (0 if the move is illegal).
  int pourFrom(Vessel other) {
    final amount = transferAmount(other);
    if (amount == 0) return 0;
    for (var i = 0; i < amount; i++) {
      minerals.add(other.minerals.removeLast());
    }
    return amount;
  }

  Vessel copy() => Vessel(capacity: capacity, minerals: List.of(minerals));
}
