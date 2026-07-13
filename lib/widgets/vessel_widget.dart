import 'package:flutter/material.dart';

import '../game/mineral_color.dart';
import '../game/vessel.dart';
import 'vessel_painter.dart';

/// A vessel drawn entirely with Flutter's Canvas API (no bitmap art), so the
/// minerals are mathematically guaranteed to stay inside the glass shape.
class VesselWidget extends StatelessWidget {
  final Vessel vessel;
  final bool isSelected;
  final bool isStuck;
  final VoidCallback onTap;

  const VesselWidget({
    super.key,
    required this.vessel,
    required this.isSelected,
    required this.isStuck,
    required this.onTap,
  });

  bool get _isCompleted => vessel.isSolved && vessel.minerals.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final completedColor = _isCompleted ? vessel.minerals.first : null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: AspectRatio(
          aspectRatio: 0.62,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (isSelected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (vessel.topColor?.uiColor ?? const Color(0xFFFFB144))
                              .withValues(alpha: 0.55),
                          blurRadius: 26,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned.fill(
                child: CustomPaint(
                  painter: VesselPainter(vessel: vessel, isSelected: isSelected),
                ),
              ),
              // A vessel that is fully sorted (one color, completely full)
              // gets its matching mineral art stamped on top as a reward.
              Align(
                alignment: const Alignment(0, 0.15),
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: AnimatedScale(
                      scale: completedColor != null ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.elasticOut,
                      child: AnimatedOpacity(
                        opacity: completedColor != null ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        child: completedColor == null
                            ? const SizedBox.shrink()
                            : DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: completedColor.uiColor.withValues(alpha: 0.65),
                                      blurRadius: 18,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Image.asset(completedColor.asset, fit: BoxFit.contain),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  top: -18,
                  child: Icon(
                    Icons.arrow_drop_down_circle,
                    color: vessel.topColor?.uiColor ?? Colors.white,
                    size: 26,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
