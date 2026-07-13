import 'package:flutter/material.dart';

import '../game/mineral_color.dart';
import '../game/vessel.dart';

/// Pure-Flutter geometry + rendering for a vessel. Drawing the glass and the
/// minerals with a single [CustomPainter] guarantees the minerals can never
/// visually escape the glass, regardless of asset proportions.
class VesselGeometry {
  final Size size;
  late final RRect neckRect;
  late final RRect bodyRect;
  late final Path outerPath;
  late final RRect cavity;

  VesselGeometry(this.size) {
    final w = size.width;
    final h = size.height;

    final neckWidth = w * 0.44;
    final neckHeight = h * 0.20;
    neckRect = RRect.fromRectAndCorners(
      Rect.fromLTWH((w - neckWidth) / 2, 0, neckWidth, neckHeight),
      topLeft: Radius.circular(w * 0.05),
      topRight: Radius.circular(w * 0.05),
    );

    final bodyWidth = w * 0.9;
    final bodyTop = h * 0.15;
    final bodyHeight = h - bodyTop;
    bodyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH((w - bodyWidth) / 2, bodyTop, bodyWidth, bodyHeight),
      topLeft: Radius.circular(w * 0.11),
      topRight: Radius.circular(w * 0.11),
      bottomLeft: Radius.circular(w * 0.24),
      bottomRight: Radius.circular(w * 0.24),
    );

    outerPath = Path.combine(
      PathOperation.union,
      Path()..addRRect(neckRect),
      Path()..addRRect(bodyRect),
    );

    final wallInset = w * 0.018;
    final bodyOuter = bodyRect.outerRect;
    cavity = RRect.fromRectAndCorners(
      Rect.fromLTRB(
        bodyOuter.left + wallInset,
        bodyTop + h * 0.035,
        bodyOuter.right - wallInset,
        bodyOuter.bottom - wallInset,
      ),
      topLeft: Radius.circular(w * 0.07),
      topRight: Radius.circular(w * 0.07),
      bottomLeft: Radius.circular(w * 0.20),
      bottomRight: Radius.circular(w * 0.20),
    );
  }
}

class VesselPainter extends CustomPainter {
  final Vessel vessel;
  final bool isSelected;

  VesselPainter({required this.vessel, required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final geo = VesselGeometry(size);
    _paintMinerals(canvas, geo);
    _paintGlass(canvas, geo);
  }

  void _paintMinerals(Canvas canvas, VesselGeometry geo) {
    canvas.save();
    canvas.clipRRect(geo.cavity);

    final cavityRect = geo.cavity.outerRect;
    final slotHeight = cavityRect.height / vessel.capacity;

    for (var i = 0; i < vessel.minerals.length; i++) {
      final color = vessel.minerals[i];
      // i = 0 is the bottom of the vessel.
      final bottom = cavityRect.bottom - i * slotHeight;
      final top = bottom - slotHeight;
      final isTopMost = i == vessel.minerals.length - 1;
      final rect = Rect.fromLTRB(cavityRect.left, top, cavityRect.right, bottom);

      final light = Color.lerp(color.uiColor, Colors.white, 0.32)!;
      final dark = Color.lerp(color.uiColor, Colors.black, 0.28)!;

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, color.uiColor, dark],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect);

      if (isTopMost) {
        final path = Path()
          ..moveTo(rect.left, rect.top + rect.height * 0.22)
          ..quadraticBezierTo(
            rect.left + rect.width * 0.5,
            rect.top - rect.height * 0.16,
            rect.right,
            rect.top + rect.height * 0.22,
          )
          ..lineTo(rect.right, rect.bottom)
          ..lineTo(rect.left, rect.bottom)
          ..close();
        canvas.drawPath(path, paint);

        // Subtle glossy highlight on the meniscus.
        final highlight = Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = geo.size.width * 0.012;
        canvas.drawPath(path, highlight);
      } else {
        canvas.drawRect(rect, paint);
      }

      // Divider line so distinct color bands read clearly.
      if (i > 0 && vessel.minerals[i - 1] != color) {
        final dividerPaint = Paint()
          ..color = Colors.black.withValues(alpha: 0.35)
          ..strokeWidth = geo.size.height * 0.006;
        canvas.drawLine(Offset(rect.left, bottom), Offset(rect.right, bottom), dividerPaint);
      }
    }

    canvas.restore();
  }

  void _paintGlass(Canvas canvas, VesselGeometry geo) {
    final bodyRect = geo.outerPath.getBounds();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.10),
          const Color(0xFF3A2116).withValues(alpha: 0.32),
          const Color(0xFF1C0E08).withValues(alpha: 0.5),
        ],
      ).createShader(bodyRect);
    canvas.drawPath(geo.outerPath, fillPaint);

    final rimGlow = isSelected ? const Color(0xFFFFD37A) : const Color(0xFFCB8A4A);
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = geo.size.width * (isSelected ? 0.045 : 0.032)
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [rimGlow, const Color(0xFF6B3A16)],
      ).createShader(bodyRect);
    canvas.drawPath(geo.outerPath, strokePaint);

    // Left-side glass shine streak.
    canvas.save();
    canvas.clipPath(geo.outerPath);
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = geo.size.width * 0.10
      ..strokeCap = StrokeCap.round;
    final shineX = bodyRect.left + bodyRect.width * 0.26;
    canvas.drawLine(
      Offset(shineX, bodyRect.top + bodyRect.height * 0.28),
      Offset(shineX, bodyRect.bottom - bodyRect.height * 0.10),
      shinePaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant VesselPainter oldDelegate) {
    // The game controller mutates Vessel contents in place (pours happen on
    // the same List instance), so comparing object identity or "contents"
    // between the old and new painter is meaningless — by the time this
    // runs they already point at the same, already-mutated data. Repainting
    // this small canvas is cheap, so just always do it.
    return true;
  }
}
