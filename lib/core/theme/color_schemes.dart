import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

/// AppColorSeeds: Material Design 3 seed colors for ColorScheme generation.
/// All runtime colors are derived from these seeds via ColorScheme.fromSeed().
abstract class AppColorSeeds {
  /// Brand primary — indigo-violet. Fallback when Dynamic Color unavailable.
  static const Color primary = Color(0xFF635BFF);
}

/// AppColorSchemes: Factory methods for Material Design 3 ColorScheme.
abstract class AppColorSchemes {
  /// Builds a [ColorScheme] from dynamic color when available on Android 12+/iOS,
  /// or falls back to the brand seed color.
  static ColorScheme buildScheme({
    required Brightness brightness,
    ColorScheme? dynamicScheme,
  }) {
    if (dynamicScheme != null) {
      // .harmonized() blends the dynamic palette with the brand primary color
      return dynamicScheme.harmonized();
    }
    return ColorScheme.fromSeed(
      seedColor: AppColorSeeds.primary,
      brightness: brightness,
    );
  }
}
