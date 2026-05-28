import 'package:flutter/material.dart';

class AppColors {
  // === Primary Brand (premium coral-red) ===
  static const Color primary = Color(0xFFFF4520);
  static const Color primaryLight = Color(0xFFFF7050);
  static const Color primaryDark = Color(0xFFE03010);

  // === Purple / AI accent (lavender — premium feel) ===
  static const Color secondary = Color(0xFF7C6FE0);
  static const Color secondaryLight = Color(0xFF9D92F0);
  static const Color secondaryDark = Color(0xFF5B50C0);

  // === Mint / Green ===
  static const Color green = Color(0xFF00C4A1);
  static const Color greenLight = Color(0xFF22D9BB);

  // === Gold / Streak ===
  static const Color gold = Color(0xFFFFA62B);

  // === Backgrounds (warm cream — not cold gray) ===
  static const Color background = Color(0xFFF8F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFF2F0EC);

  // Card colors (legacy compat)
  static const Color cardOrange = primary;
  static const Color cardBlue = secondary;
  static const Color cardGreen = green;

  // === Text ===
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF8E8EA0);
  static const Color textLight = Color(0xFFB8B8C8);
  static const Color textWhite = Color(0xFFFFFFFF);

  // === Gradients ===
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFF4520), Color(0xFFFF7050)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF7C6FE0), Color(0xFF9D92F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF00C4A1), Color(0xFF22D9BB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF7C6FE0), Color(0xFF9D92F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient mintGradient = LinearGradient(
    colors: [Color(0xFF00C4A1), Color(0xFF22D9BB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFA62B), Color(0xFFFFCA6E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF2D2050)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF2D1A3A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFFFF9F6), Color(0xFFF8F6F2)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // === Shadows ===
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF1A1A2E).withValues(alpha: 0.06),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF1A1A2E).withValues(alpha: 0.08),
          blurRadius: 24,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> primaryGlow(double alpha) => [
        BoxShadow(
          color: const Color(0xFFFF4520).withValues(alpha: alpha),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
}
