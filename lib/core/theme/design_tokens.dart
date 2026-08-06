import 'package:flutter/material.dart';

/// GaleriDesignTokens: ThemeExtension that exposes all semantic design tokens
/// accessible from BuildContext via Theme.of(context).extension[GaleriDesignTokens]().
///
/// All color values are derived from the ambient ColorScheme — no hardcoded colors.
@immutable
class GaleriDesignTokens extends ThemeExtension<GaleriDesignTokens> {
  // ─── Surface Hierarchy ────────────────────────────────────────────────────
  final Color surface;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;

  // ─── Semantic Media UI Colors ─────────────────────────────────────────────
  final Color scrim;
  final Color favoriteColor;
  final Color videoBadgeColor;
  final Color motionPhotoBadgeColor;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Color selectionOverlay;
  final Color thumbnailGradientStart;
  final Color thumbnailGradientEnd;

  const GaleriDesignTokens({
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.scrim,
    required this.favoriteColor,
    required this.videoBadgeColor,
    required this.motionPhotoBadgeColor,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.selectionOverlay,
    required this.thumbnailGradientStart,
    required this.thumbnailGradientEnd,
  });

  factory GaleriDesignTokens.light(ColorScheme cs) => GaleriDesignTokens(
        surface: cs.surface,
        surfaceContainer: cs.surfaceContainerLow,
        surfaceContainerHigh: cs.surfaceContainerHigh,
        surfaceContainerHighest: cs.surfaceContainerHighest,
        scrim: cs.scrim.withValues(alpha: 0.85),
        favoriteColor: cs.error,
        videoBadgeColor: cs.tertiary,
        motionPhotoBadgeColor: cs.secondary,
        shimmerBase: cs.surfaceContainerHighest,
        shimmerHighlight: cs.surfaceContainerLow,
        selectionOverlay: cs.primaryContainer.withValues(alpha: 0.55),
        thumbnailGradientStart: cs.surface.withValues(alpha: 0.0),
        thumbnailGradientEnd: cs.surface.withValues(alpha: 0.72),
      );

  factory GaleriDesignTokens.dark(ColorScheme cs) => GaleriDesignTokens(
        surface: cs.surface,
        surfaceContainer: cs.surfaceContainerLow,
        surfaceContainerHigh: cs.surfaceContainerHigh,
        surfaceContainerHighest: cs.surfaceContainerHighest,
        scrim: cs.scrim.withValues(alpha: 0.92),
        favoriteColor: cs.error,
        videoBadgeColor: cs.tertiary,
        motionPhotoBadgeColor: cs.secondary,
        shimmerBase: cs.surfaceContainer,
        shimmerHighlight: cs.surfaceContainerHigh,
        selectionOverlay: cs.primaryContainer.withValues(alpha: 0.65),
        thumbnailGradientStart: cs.surface.withValues(alpha: 0.0),
        thumbnailGradientEnd: cs.surface.withValues(alpha: 0.88),
      );

  @override
  GaleriDesignTokens copyWith({
    Color? surface,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? scrim,
    Color? favoriteColor,
    Color? videoBadgeColor,
    Color? motionPhotoBadgeColor,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? selectionOverlay,
    Color? thumbnailGradientStart,
    Color? thumbnailGradientEnd,
  }) {
    return GaleriDesignTokens(
      surface: surface ?? this.surface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest: surfaceContainerHighest ?? this.surfaceContainerHighest,
      scrim: scrim ?? this.scrim,
      favoriteColor: favoriteColor ?? this.favoriteColor,
      videoBadgeColor: videoBadgeColor ?? this.videoBadgeColor,
      motionPhotoBadgeColor: motionPhotoBadgeColor ?? this.motionPhotoBadgeColor,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      selectionOverlay: selectionOverlay ?? this.selectionOverlay,
      thumbnailGradientStart: thumbnailGradientStart ?? this.thumbnailGradientStart,
      thumbnailGradientEnd: thumbnailGradientEnd ?? this.thumbnailGradientEnd,
    );
  }

  @override
  GaleriDesignTokens lerp(GaleriDesignTokens? other, double t) {
    if (other is! GaleriDesignTokens) return this;
    return GaleriDesignTokens(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh: Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      surfaceContainerHighest: Color.lerp(surfaceContainerHighest, other.surfaceContainerHighest, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      favoriteColor: Color.lerp(favoriteColor, other.favoriteColor, t)!,
      videoBadgeColor: Color.lerp(videoBadgeColor, other.videoBadgeColor, t)!,
      motionPhotoBadgeColor: Color.lerp(motionPhotoBadgeColor, other.motionPhotoBadgeColor, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
      selectionOverlay: Color.lerp(selectionOverlay, other.selectionOverlay, t)!,
      thumbnailGradientStart: Color.lerp(thumbnailGradientStart, other.thumbnailGradientStart, t)!,
      thumbnailGradientEnd: Color.lerp(thumbnailGradientEnd, other.thumbnailGradientEnd, t)!,
    );
  }
}

/// Convenience extension on BuildContext for accessing design tokens
extension GaleriThemeX on BuildContext {
  GaleriDesignTokens get tokens =>
      Theme.of(this).extension<GaleriDesignTokens>()!;

  ColorScheme get cs => Theme.of(this).colorScheme;

  TextTheme get tt => Theme.of(this).textTheme;
}
