import 'dart:math' show cos, pi, sin;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/arete_colors.dart';

/// A small coin-like emblem: bronze ring, gold diamond, and laurel leaves.
///
/// It is drawn in code, so it stays sharp at every size and adds no assets.
class AreteEmblem extends StatelessWidget {
  const AreteEmblem({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: const _AreteEmblemPainter(),
      ),
    );
  }
}

class _AreteEmblemPainter extends CustomPainter {
  const _AreteEmblemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    final bronzeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.09
      ..color = AreteColors.darkBronze
      ..isAntiAlias = true;
    final goldStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.035
      ..color = AreteColors.imperialGold
      ..isAntiAlias = true;
    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.03
      ..strokeCap = StrokeCap.round
      ..color = AreteColors.imperialGold.withValues(alpha: 0.5)
      ..isAntiAlias = true;
    final goldFill = Paint()
      ..style = PaintingStyle.fill
      ..color = AreteColors.imperialGold
      ..isAntiAlias = true;
    final obsidianFill = Paint()
      ..style = PaintingStyle.fill
      ..color = AreteColors.obsidian
      ..isAntiAlias = true;
    final leafPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AreteColors.imperialGold.withValues(alpha: 0.72)
      ..isAntiAlias = true;

    // Outer coin rings.
    canvas.drawCircle(center, radius * 0.94, bronzeStroke);
    canvas.drawCircle(center, radius * 0.76, goldStroke);

    // Central diamond with a dark cut-out.
    Path diamond(double halfWidth, double halfHeight) {
      return Path()
        ..moveTo(center.dx, center.dy - halfHeight)
        ..lineTo(center.dx + halfWidth, center.dy)
        ..lineTo(center.dx, center.dy + halfHeight)
        ..lineTo(center.dx - halfWidth, center.dy)
        ..close();
    }

    canvas.drawPath(diamond(radius * 0.34, radius * 0.46), goldFill);
    canvas.drawPath(diamond(radius * 0.21, radius * 0.29), obsidianFill);
    canvas.drawPath(diamond(radius * 0.08, radius * 0.12), goldFill);

    // Two laurel branches. Each leaf is a small oval on a curved stem.
    for (final side in <double>[-1, 1]) {
      final stemStart = side < 0 ? 0.75 * pi : -0.25 * pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.62),
        stemStart,
        pi / 2,
        false,
        stemPaint,
      );

      for (var i = 0; i < 4; i++) {
        final angle = side < 0
            ? (0.82 + i * 0.13) * pi
            : (0.18 - i * 0.13) * pi;
        final point = center + Offset(cos(angle), sin(angle)) * radius * 0.56;

        canvas.save();
        canvas.translate(point.dx, point.dy);
        canvas.rotate(angle + pi / 2);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: radius * 0.20,
            height: radius * 0.085,
          ),
          leafPaint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AreteEmblemPainter oldDelegate) => false;
}
