import 'package:flutter/material.dart';

import '../../features/quakes/domain/entities/quake.dart';

/// One place for colour, spacing and radius.
///
/// Widgets never hardcode a hex or a magic padding — that is what makes a
/// later restyle a one-file change instead of a hunt.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const Radius card = Radius.circular(14);
  static const BorderRadius cardAll = BorderRadius.all(card);
}

/// Severity colours are chosen to stay distinguishable in both themes and for
/// the most common forms of colour blindness — hue alone never carries the
/// meaning, the magnitude number is always shown next to it.
abstract final class SeverityColors {
  static const Map<QuakeSeverity, Color> light = {
    QuakeSeverity.minor: Color(0xFF4C8C7B),
    QuakeSeverity.light: Color(0xFF6B8E3D),
    QuakeSeverity.moderate: Color(0xFFB8860B),
    QuakeSeverity.strong: Color(0xFFC25A1F),
    QuakeSeverity.major: Color(0xFFA32B2B),
  };

  static const Map<QuakeSeverity, Color> dark = {
    QuakeSeverity.minor: Color(0xFF67B5A0),
    QuakeSeverity.light: Color(0xFF9DBF63),
    QuakeSeverity.moderate: Color(0xFFE0B341),
    QuakeSeverity.strong: Color(0xFFE8864F),
    QuakeSeverity.major: Color(0xFFE56B6B),
  };

  static Color of(BuildContext context, QuakeSeverity severity) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return (isDark ? dark : light)[severity]!;
  }
}

abstract final class AppTheme {
  static const Color _seed = Color(0xFF2D6A8E);

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
        color: scheme.surfaceContainerLow,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    );
  }
}
