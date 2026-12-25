import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mindtrace/core/theme/app_colors.dart';

/// Original geometric academy emblem representing perception and focus.
class AcademyEmblem extends StatelessWidget {
  const AcademyEmblem({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _AcademyEmblemPainter(),
    );
  }
}

class _AcademyEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;

    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..shader = const LinearGradient(
        colors: [AppColors.primaryPurple, AppColors.electricBlue],
      ).createShader(Rect.fromCircle(center: center, radius: r));

    // Outer hexagonal frame
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 2;
      final p = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        hex.moveTo(p.dx, p.dy);
      } else {
        hex.lineTo(p.dx, p.dy);
      }
    }
    hex.close();
    canvas.drawPath(hex, outerPaint);

    // Inner lens / iris curves
    final lensPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.032
      ..color = AppColors.electricBlue;

    final lensPath = Path()
      ..moveTo(center.dx - r * 0.62, center.dy)
      ..quadraticBezierTo(
        center.dx,
        center.dy - r * 0.56,
        center.dx + r * 0.62,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + r * 0.56,
        center.dx - r * 0.62,
        center.dy,
      );
    canvas.drawPath(lensPath, lensPaint);

    // Core focus diamond
    final coreR = r * 0.22;
    final corePath = Path()
      ..moveTo(center.dx, center.dy - coreR)
      ..lineTo(center.dx + coreR, center.dy)
      ..lineTo(center.dx, center.dy + coreR)
      ..lineTo(center.dx - coreR, center.dy)
      ..close();

    final corePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.primaryPurple;
    canvas.drawPath(corePath, corePaint);

    canvas.drawCircle(
      center,
      r * 0.07,
      Paint()..color = AppColors.textPrimary,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
