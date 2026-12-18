import 'dart:ui';

import 'package:flutter/material.dart';

/// Centralized frosted-glass styling helpers matching the app's signature
/// translucent glass bars (`QuranGlassesBottomBar` / `TasmeeActiveBar`).
abstract final class AppGlassStyle {
  static Color glassTint(BuildContext context, {double opacity = 1.0}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final base = isDark ? 0.44 : 0.62;
    return theme.colorScheme.surface.withValues(
      alpha: (base * opacity).clamp(0.0, 1.0),
    );
  }

  static Color glassHighlight(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Colors.white.withValues(alpha: isDark ? 0.14 : 0.72);
  }

  static Color glassBorder(BuildContext context, {Color? accentColor}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    return isDark
        ? Colors.white.withValues(alpha: 0.18)
        : (accentColor ?? scheme.primary).withValues(alpha: 0.22);
  }

  /// Multi-stop translucent frosted-glass [BoxDecoration].
  static BoxDecoration decoration(
    BuildContext context, {
    double radius = 24,
    BorderRadiusGeometry? borderRadius,
    double borderWidth = 1.15,
    double tintOpacity = 1.0,
    Color? accentColor,
    bool withShadow = true,
    bool useGradient = true,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = accentColor ?? scheme.primary;
    final resolvedRadius = borderRadius ?? BorderRadius.circular(radius);

    return BoxDecoration(
      borderRadius: resolvedRadius,
      color: useGradient ? null : glassTint(context, opacity: tintOpacity),
      gradient: useGradient
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                glassHighlight(context).withValues(
                  alpha: ((isDark ? 0.14 : 0.68) * tintOpacity).clamp(0.0, 1.0),
                ),
                glassTint(context, opacity: tintOpacity),
                accent.withValues(
                  alpha: ((isDark ? 0.12 : 0.08) * tintOpacity).clamp(0.0, 1.0),
                ),
              ],
            )
          : null,
      border: Border.all(
        color: glassBorder(context, accentColor: accentColor),
        width: borderWidth,
      ),
      boxShadow: withShadow
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.11),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ]
          : null,
    );
  }

  /// Light, uniform frosted card decoration for index list items.
  static BoxDecoration cardDecoration(
    BuildContext context, {
    double radius = 20,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: isDark
          ? theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.68)
          : Colors.white.withValues(alpha: 0.78),
      border: Border.all(
        color: glassBorder(context),
        width: 1.1,
      ),
    );
  }

  /// Translucent inner pill decoration for buttons, chips, and tabs.
  static BoxDecoration pillDecoration(
    BuildContext context, {
    bool active = false,
    Color? accentColor,
    double radius = 20,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = accentColor ?? scheme.primary;

    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: active
            ? [
                accent.withValues(alpha: isDark ? 0.24 : 0.16),
                accent.withValues(alpha: isDark ? 0.12 : 0.07),
              ]
            : [
                Colors.white.withValues(alpha: isDark ? 0.08 : 0.48),
                scheme.surface.withValues(alpha: isDark ? 0.20 : 0.28),
              ],
      ),
      border: Border.all(
        color: active
            ? accent.withValues(alpha: 0.38)
            : (isDark
                ? Colors.white.withValues(alpha: 0.14)
                : scheme.onSurface.withValues(alpha: 0.10)),
      ),
    );
  }
}

/// Reusable frosted-glass surface with [BackdropFilter] blur and specular border.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 24,
    this.borderRadius,
    this.blurSigma = 10,
    this.tintOpacity = 1.0,
    this.padding,
    this.accentColor,
    this.withShadow = true,
    this.useGradient = true,
  });

  final Widget child;
  final double radius;
  final BorderRadiusGeometry? borderRadius;
  final double blurSigma;
  final double tintOpacity;
  final EdgeInsetsGeometry? padding;
  final Color? accentColor;
  final bool withShadow;
  final bool useGradient;

  @override
  Widget build(BuildContext context) {
    final resolvedRadius = borderRadius ?? BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: resolvedRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: AppGlassStyle.decoration(
            context,
            radius: radius,
            borderRadius: resolvedRadius,
            tintOpacity: tintOpacity,
            accentColor: accentColor,
            withShadow: withShadow,
            useGradient: useGradient,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Ambient soft-gradient backdrop so frosted-glass cards and bars have subtle
/// depth behind them in both light and dark modes.
class AppGlassBackground extends StatelessWidget {
  const AppGlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(
                  scheme.surface,
                  scheme.primary,
                  isDark ? 0.08 : 0.045,
                ) ??
                scheme.surface,
            scheme.surface,
            Color.lerp(
                  scheme.surface,
                  scheme.tertiary,
                  isDark ? 0.07 : 0.04,
                ) ??
                scheme.surface,
          ],
        ),
      ),
      child: child,
    );
  }
}

