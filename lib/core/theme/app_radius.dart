import 'package:flutter/material.dart';

/// AppRadius: Semantic Border Radius Design Tokens (Material Design 3 Shape Scale)
///
/// Token names follow the M3 shape scale:
///   none → extraSmall → small → medium → large → extraLarge → full
///
/// Usage: Container(decoration: BoxDecoration(borderRadius: AppRadius.md))
abstract class AppRadius {
  /// No rounding — used for full-bleed images and dividers
  static const double none = 0;

  /// 4dp — tight, compact elements (chips, small badges)
  static const double xs = 4;

  /// 8dp — small interactive elements (small buttons, tags)
  static const double sm = 8;

  /// 12dp — default cards, input fields, dialogs
  static const double md = 12;

  /// 16dp — prominent cards, bottom sheets, large buttons
  static const double lg = 16;

  /// 24dp — FAB, media thumbnails, hero cards
  static const double xl = 24;

  /// 28dp — large bottom sheets, full-page modals
  static const double xxl = 28;

  /// Pill shape — toggles, tags, avatar containers
  static const double full = 9999;

  // --- BorderRadius Helpers ---

  static const BorderRadius noneBR   = BorderRadius.zero;
  static const BorderRadius xsBR     = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smBR     = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBR     = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBR     = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBR     = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlBR    = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius fullBR   = BorderRadius.all(Radius.circular(full));

  /// Bottom-only rounding — for list tiles anchored to top edge
  static BorderRadius bottomOnly(double r) => BorderRadius.vertical(bottom: Radius.circular(r));

  /// Top-only rounding — for bottom sheets
  static BorderRadius topOnly(double r) => BorderRadius.vertical(top: Radius.circular(r));
}
