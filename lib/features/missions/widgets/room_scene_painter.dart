import 'package:flutter/material.dart';
import 'package:mindtrace/core/theme/app_colors.dart';

/// Original vector room illustrations rendered natively via CustomPainter
/// so observation missions stay crisp across screen sizes with zero asset risk.
class RoomSceneIllustration extends StatelessWidget {
  const RoomSceneIllustration({super.key, required this.sceneKey});

  final String sceneKey;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderBlue),
            borderRadius: BorderRadius.circular(16),
          ),
          child: CustomPaint(
            painter: _RoomScenePainter(sceneKey),
          ),
        ),
      ),
    );
  }
}

class _RoomScenePainter extends CustomPainter {
  _RoomScenePainter(this.sceneKey);

  final String sceneKey;

  @override
  void paint(Canvas canvas, Size size) {
    switch (sceneKey) {
      case 'night_lobby':
        _paintNightLobby(canvas, size);
      case 'transit_desk':
        _paintTransitDesk(canvas, size);
      default:
        _paintDetectiveStudy(canvas, size);
    }
  }

  void _paintDetectiveStudy(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Wall background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.72),
      Paint()..color = const Color(0xFF1A1330),
    );
    // Floor
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.72, w, h * 0.28),
      Paint()..color = const Color(0xFF120C22),
    );

    // Window with cool moonlight
    final winRect = Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.26, h * 0.36);
    canvas.drawRect(winRect, Paint()..color = const Color(0xFF0E2A47));
    canvas.drawRect(
      winRect,
      Paint()
        ..color = AppColors.electricBlue.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(winRect.center.dx, winRect.top),
      Offset(winRect.center.dx, winRect.bottom),
      Paint()
        ..color = const Color(0xFF281C48)
        ..strokeWidth = 2.5,
    );
    canvas.drawLine(
      Offset(winRect.left, winRect.center.dy),
      Offset(winRect.right, winRect.center.dy),
      Paint()
        ..color = const Color(0xFF281C48)
        ..strokeWidth = 2.5,
    );

    // Wall clock showing 10:10
    final clockCenter = Offset(w * 0.76, h * 0.24);
    final clockR = h * 0.12;
    canvas.drawCircle(
      clockCenter,
      clockR,
      Paint()..color = const Color(0xFFEDE9FE),
    );
    canvas.drawCircle(
      clockCenter,
      clockR,
      Paint()
        ..color = AppColors.primaryPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // Hour hand (~10)
    canvas.drawLine(
      clockCenter,
      Offset(clockCenter.dx - clockR * 0.45, clockCenter.dy - clockR * 0.28),
      Paint()
        ..color = const Color(0xFF1A1330)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    // Minute hand (~2 / 10 min)
    canvas.drawLine(
      clockCenter,
      Offset(clockCenter.dx + clockR * 0.62, clockCenter.dy - clockR * 0.34),
      Paint()
        ..color = const Color(0xFF1A1330)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      clockCenter,
      3,
      Paint()..color = AppColors.primaryPurple,
    );

    // Desk
    final deskTop = Rect.fromLTWH(w * 0.16, h * 0.58, w * 0.68, h * 0.08);
    canvas.drawRect(deskTop, Paint()..color = const Color(0xFF3E2B5F));
    canvas.drawRect(
      Rect.fromLTWH(w * 0.2, h * 0.66, w * 0.05, h * 0.22),
      Paint()..color = const Color(0xFF2B1D46),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.75, h * 0.66, w * 0.05, h * 0.22),
      Paint()..color = const Color(0xFF2B1D46),
    );

    // Red mug on left side of desk
    final mugRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.25, h * 0.48, w * 0.07, h * 0.1),
      const Radius.circular(4),
    );
    canvas.drawRRect(mugRect, Paint()..color = const Color(0xFFEF4444));
    canvas.drawArc(
      Rect.fromLTWH(w * 0.305, h * 0.5, w * 0.03, h * 0.055),
      -1.5,
      3.1,
      false,
      Paint()
        ..color = const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Desk lamp in center
    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, h * 0.54, w * 0.09, h * 0.04),
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawLine(
      Offset(w * 0.505, h * 0.54),
      Offset(w * 0.505, h * 0.41),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 3,
    );
    final shade = Path()
      ..moveTo(w * 0.43, h * 0.43)
      ..lineTo(w * 0.58, h * 0.43)
      ..lineTo(w * 0.55, h * 0.35)
      ..lineTo(w * 0.46, h * 0.35)
      ..close();
    canvas.drawPath(shade, Paint()..color = AppColors.amberWarning);

    // Three stacked books on right side of desk
    final bookColors = [
      const Color(0xFF0EA5E9),
      const Color(0xFF8B5CF6),
      const Color(0xFF22C55E),
    ];
    for (var i = 0; i < 3; i++) {
      final y = h * 0.535 - (i * h * 0.045);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.62 + (i * 3), y, w * 0.16 - (i * 4), h * 0.04),
          const Radius.circular(3),
        ),
        Paint()..color = bookColors[i],
      );
    }
  }

  void _paintNightLobby(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.7),
      Paint()..color = const Color(0xFF161029),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.7, w, h * 0.3),
      Paint()..color = const Color(0xFF0F0B1D),
    );

    // Balcony railing
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.42, w, h * 0.04),
      Paint()..color = const Color(0xFF2F2152),
    );

    // Four glowing vertical windows on upper gallery
    for (var i = 0; i < 4; i++) {
      final x = w * (0.12 + i * 0.21);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, h * 0.1, w * 0.12, h * 0.28),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = AppColors.electricBlue.withValues(alpha: 0.75),
      );
    }

    // Lobby bench
    canvas.drawRect(
      Rect.fromLTWH(w * 0.22, h * 0.64, w * 0.56, h * 0.08),
      Paint()..color = const Color(0xFF43306E),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.25, h * 0.72, w * 0.04, h * 0.15),
      Paint()..color = const Color(0xFF261A44),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.71, h * 0.72, w * 0.04, h * 0.15),
      Paint()..color = const Color(0xFF261A44),
    );

    // Briefcase on left side of bench with electric blue clasp
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.29, h * 0.52, w * 0.15, h * 0.12),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.35, h * 0.56, w * 0.03, h * 0.025),
      Paint()..color = AppColors.electricBlue,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.335, h * 0.49, w * 0.06, h * 0.03),
      Paint()
        ..color = const Color(0xFF475569)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  void _paintTransitDesk(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF150F26),
    );

    // Four vertical lockers on left wall
    for (var i = 0; i < 4; i++) {
      final x = w * (0.06 + i * 0.095);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, h * 0.18, w * 0.08, h * 0.54),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF281C46),
      );
      canvas.drawCircle(
        Offset(x + w * 0.06, h * 0.46),
        2.5,
        Paint()..color = AppColors.textSecondary,
      );
    }

    // Departure board on right side
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, h * 0.14, w * 0.4, h * 0.28),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF0D0A1A),
    );
    // Departure bars
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.56, h * (0.2 + i * 0.07), w * 0.24, h * 0.028),
        Paint()..color = AppColors.electricBlue.withValues(alpha: 0.7),
      );
    }
    // Amber status light on right of board
    canvas.drawCircle(
      Offset(w * 0.86, h * 0.28),
      h * 0.042,
      Paint()..color = AppColors.amberWarning,
    );

    // Transit counter
    canvas.drawRect(
      Rect.fromLTWH(w * 0.48, h * 0.62, w * 0.46, h * 0.22),
      Paint()..color = const Color(0xFF332356),
    );
  }

  @override
  bool shouldRepaint(covariant _RoomScenePainter oldDelegate) =>
      oldDelegate.sceneKey != sceneKey;
}
