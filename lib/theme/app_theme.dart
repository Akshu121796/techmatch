import 'package:flutter/material.dart';

class AppColors {
  static const Color bg = Color(0xFFF4FAF7);
  static const Color white = Color(0xFFFFFFFF);
  static const Color green1 = Color(0xFF22C55E);
  static const Color green2 = Color(0xFF16A34A);
  static const Color greenBg = Color(0xFFDCFCE7);
  static const Color greenMid = Color(0xFFBBF7D0);
  static const Color blue1 = Color(0xFF38BDF8);
  static const Color blue2 = Color(0xFF0EA5E9);
  static const Color blueBg = Color(0xFFE0F2FE);
  static const Color blueMid = Color(0xFFBAE6FD);
  static const Color text = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color card = Color(0xFFFFFFFF);
  static const Color red = Color(0xFFEF4444);
  static const Color redBg = Color(0xFFFEF2F2);
  static const Color redBorder = Color(0xFFFECACA);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberBg = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);

  static const Map<String, Color> domain = {
    'AI/ML': Color(0xFF7C3AED),
    'Web Dev': Color(0xFF0EA5E9),
    'Data Science': Color(0xFF22C55E),
  };

  static Color domainColor(String domain) =>
      AppColors.domain[domain] ?? AppColors.green1;
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green1,
          background: AppColors.bg,
        ),
        scaffoldBackgroundColor: AppColors.bg,
        useMaterial3: true,
      );
}
