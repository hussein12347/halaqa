import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_font.dart';
import 'app_palette.dart';

/// يبني ThemeData لأي لوحة ألوان في الوضعين الفاتح والداكن
/// من دالة واحدة، بدون تكرار الكود.
abstract final class AppTheme {
  static const double _radiusSmall = 16;
  static const double _radiusMedium = 18;
  static const double _radiusLarge = 22;

  static ThemeData light(
    AppPalette palette, {
    AppFont font = AppFonts.defaultFont,
  }) => _build(palette, font, Brightness.light);

  /// [amoled] يجعل الخلفية سوداء تماماً (يوفر البطارية على شاشات OLED).
  static ThemeData dark(
    AppPalette palette, {
    AppFont font = AppFonts.defaultFont,
    bool amoled = false,
  }) => _build(palette, font, Brightness.dark, amoled: amoled);

  static ThemeData _build(
    AppPalette palette,
    AppFont font,
    Brightness brightness, {
    bool amoled = false,
  }) {
    final isDark = brightness == Brightness.dark;

    var scheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );

    if (isDark) {
      if (amoled) {
        scheme = scheme.copyWith(
          surface: Colors.black,
          surfaceContainerLowest: Colors.black,
          surfaceContainerLow: const Color(0xFF0A0A0A),
          surfaceContainer: const Color(0xFF111111),
          surfaceContainerHigh: const Color(0xFF181818),
          surfaceContainerHighest: const Color(0xFF202020),
        );
      } else {
        scheme = scheme.copyWith(
          surface: const Color(0xFF0E1116),
          surfaceContainerLowest: const Color(0xFF090B0E),
          surfaceContainerLow: const Color(0xFF151922),
          surfaceContainer: const Color(0xFF1B202B),
          surfaceContainerHigh: const Color(0xFF222836),
          surfaceContainerHighest: const Color(0xFF2A3142),
          outlineVariant: const Color(0xFF2F3748),
        );
      }
    } else {
      scheme = scheme.copyWith(
        surface: const Color(0xFFF6F7FA),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: Colors.white,
        surfaceContainer: const Color(0xFFEEF1F6),
        surfaceContainerHigh: const Color(0xFFE6EAF2),
        surfaceContainerHighest: const Color(0xFFDDE3EE),
      );
    }

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );

    // 1) نص عادي (أحجام + ألوان + أوزان) بدون أي خط.
    final plain = _plainTextTheme(base.textTheme, scheme);

    // 2) نطبق خط جوجل على كل TextStyle على حدة.
    //    لا نمرر TextTheme لـ google_fonts لأن النسخة 9 تستخدم TextTheme
    //    من material_ui وهو نوع مختلف عن TextTheme الخاص بـ flutter/material.
    TextStyle? gf(TextStyle? style) => style == null
        ? null
        : GoogleFonts.getFont(font.family, textStyle: style);

    final textTheme = _applyGoogleFont(plain, gf);

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radiusMedium),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radiusSmall),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 18, vertical: 12);
    final buttonText = gf(
      plain.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      disabledColor: scheme.onSurface.withValues(alpha: 0.38),
      splashFactory: InkSparkle.splashFactory,

      // ---------- AppBar ----------
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface.withValues(alpha: isDark ? 0.72 : 0.84),
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: gf(
          plain.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
        actionsIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 24,
        ),
      ),

      // ---------- Buttons ----------
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: buttonPadding,
          shape: buttonShape,
          elevation: 0,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: buttonShape,
          textStyle: buttonText?.copyWith(fontSize: 14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary.withValues(alpha: isDark ? 0.28 : 0.16),
        foregroundColor: scheme.primary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.primary.withValues(alpha: 0.32),
            width: 1.15,
          ),
        ),
      ),

      // ---------- Navigation ----------
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        surfaceTintColor: Colors.transparent,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return gf(
            plain.labelMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        elevation: 0,
        selectedLabelStyle: gf(
          plain.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        unselectedLabelStyle: textTheme.labelMedium,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: gf(
          plain.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        unselectedLabelStyle: textTheme.labelLarge,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: scheme.outlineVariant,
      ),

      // ---------- Inputs ----------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.5 : 0.6,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: gf(
          plain.bodyMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ---------- Surfaces ----------
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow.withValues(
          alpha: isDark ? 0.68 : 0.82,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusLarge),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.14)
                : scheme.primary.withValues(alpha: 0.16),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh.withValues(
          alpha: isDark ? 0.88 : 0.94,
        ),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusLarge + 4),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.16)
                : scheme.primary.withValues(alpha: 0.20),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow.withValues(
          alpha: isDark ? 0.86 : 0.94,
        ),
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSmall),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 0,
      ),

      // ---------- Lists / Chips / Data ----------
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        iconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusSmall),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh.withValues(
          alpha: isDark ? 0.55 : 0.72,
        ),
        selectedColor: scheme.primary.withValues(alpha: isDark ? 0.24 : 0.15),
        labelStyle: textTheme.labelLarge?.copyWith(fontSize: 12.5),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(fontSize: 12),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.14)
              : scheme.primary.withValues(alpha: 0.18),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(
          scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        ),
        dividerThickness: 1,
        dataTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurface,
        ),
        headingTextStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),

      // ---------- Controls ----------
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primary.withValues(alpha: 0.2),
        circularTrackColor: scheme.primary.withValues(alpha: 0.2),
      ),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 24),
    );
  }

  /// نص عادي بدون خط: ألوان + أحجام + أوزان.
  static TextTheme _plainTextTheme(TextTheme base, ColorScheme scheme) {
    final t = base.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return t.copyWith(
      displayLarge: t.displayLarge?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w800,
      ),
      displayMedium: t.displayMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: t.headlineLarge?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: t.headlineMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: t.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.4,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: t.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
      ),
      bodySmall: t.bodySmall?.copyWith(fontSize: 12),
    );
  }

  /// يطبق [gf] (خط جوجل) على كل أنماط النصوص.
  static TextTheme _applyGoogleFont(
    TextTheme t,
    TextStyle? Function(TextStyle?) gf,
  ) {
    return TextTheme(
      displayLarge: gf(t.displayLarge),
      displayMedium: gf(t.displayMedium),
      displaySmall: gf(t.displaySmall),
      headlineLarge: gf(t.headlineLarge),
      headlineMedium: gf(t.headlineMedium),
      headlineSmall: gf(t.headlineSmall),
      titleLarge: gf(t.titleLarge),
      titleMedium: gf(t.titleMedium),
      titleSmall: gf(t.titleSmall),
      bodyLarge: gf(t.bodyLarge),
      bodyMedium: gf(t.bodyMedium),
      bodySmall: gf(t.bodySmall),
      labelLarge: gf(t.labelLarge),
      labelMedium: gf(t.labelMedium),
      labelSmall: gf(t.labelSmall),
    );
  }
}