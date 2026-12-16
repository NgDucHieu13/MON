import 'package:material_ui/material_ui.dart';

import 'mon_tokens.dart';

abstract final class MonTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: MonColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFF67ACFF) : MonColors.primary,
          onPrimary: dark ? MonColors.darkBackground : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF16365A)
              : const Color(0xFFE3F1FF),
          onPrimaryContainer: dark ? MonColors.darkInk : MonColors.accent,
          secondary: MonColors.mint,
          onSecondary: MonColors.ink,
          secondaryContainer: dark
              ? const Color(0xFF183656)
              : const Color(0xFFEAF4FF),
          onSecondaryContainer: dark ? MonColors.darkInk : MonColors.ink,
          surface: dark ? MonColors.darkSurface : MonColors.white,
          onSurface: dark ? MonColors.darkInk : MonColors.ink,
          onSurfaceVariant: dark ? MonColors.darkMuted : MonColors.muted,
          outline: dark ? MonColors.darkOutline : MonColors.outline,
          outlineVariant: dark ? MonColors.darkOutline : MonColors.outline,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? MonColors.darkBackground
          : MonColors.cream,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );

    // System font fallback for this source-only delivery.
    // Add a properly licensed Be Vietnam Pro asset when UI handoff is approved.
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 16),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 14),
        bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 12),
        labelLarge: base.textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: base.scaffoldBackgroundColor,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, MonSize.minTap),
          padding: const EdgeInsets.symmetric(
            horizontal: MonSpace.lg,
            vertical: MonSpace.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MonRadius.md),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, MonSize.minTap),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MonRadius.md),
          ),
        ),
      ),
    );
  }
}
