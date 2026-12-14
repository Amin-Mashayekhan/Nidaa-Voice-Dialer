import 'package:dialer_lib/src/ui/brand.dart';
import 'package:flutter/material.dart';

/// The app's look. The font is bundled (Vazirmatn covers Persian, Arabic and
/// Latin), so no screen fetches anything from the network.
abstract final class AppTheme {
  static const String fontFamily = 'Vazirmatn';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(BrandColors.indigo),
      brightness: brightness,
      tertiary: const Color(BrandColors.amber),
      // The generated colour is too pale on amber (the stop icon of the
      // listening button); ink reads at more than 7:1.
      onTertiary: const Color(BrandColors.ink),
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      // The font is declared in this package's pubspec.
      package: 'dialer_lib',
      visualDensity: VisualDensity.standard,
      // Touch targets at least 48 x 48 (plan, step 6).
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// The favourite star: at least 3:1 against the surface in both themes.
Color starColor(Brightness brightness) => Color(
  brightness == Brightness.light
      ? BrandColors.amberOnLight
      : BrandColors.amberOnDark,
);

/// Widths at which the layout changes, in logical pixels at normal text
/// size. Multiplied by the text scale where used, because large text makes
/// a screen narrower in effect.
abstract final class Breakpoints {
  /// Content wider than this is centred with margins.
  static const double maxContent = 600;
}
