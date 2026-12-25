import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF100B20);
  static const Color surface = Color(0xFF211638);
  static const Color surfaceElevated = Color(0xFF2A1C46);
  static const Color surfaceDark = Color(0xFF17102B);

  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color electricBlue = Color(0xFF00B8FF);
  static const Color emeraldSuccess = Color(0xFF22C55E);
  static const Color amberWarning = Color(0xFFF59E0B);
  static const Color crimsonError = Color(0xFFEF4444);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB9B2CC);
  static const Color textMuted = Color(0xFF82799B);

  static const Color borderSubtle = Color(0x338B5CF6);
  static const Color borderBlue = Color(0x3300B8FF);

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF251A3E),
      Color(0xFF19112E),
    ],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF33205C),
      Color(0xFF1B1233),
      Color(0xFF10243C),
    ],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryPurple, electricBlue],
  );
}
