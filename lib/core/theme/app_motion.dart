import 'package:flutter/material.dart';

/// AppMotion: Material Design 3 Motion System Design Tokens
///
/// M3 defines 4 easing families and 4 duration tokens.
/// Usage: AnimatedContainer(duration: AppMotion.short2, curve: AppMotion.emphasized)
abstract class AppMotion {
  // ─── Duration Tokens ──────────────────────────────────────────────────────
  /// 50ms — immediate micro-interactions (ripples, icon swaps)
  static const Duration short1 = Duration(milliseconds: 50);

  /// 100ms — small component transitions (checkboxes, chips)
  static const Duration short2 = Duration(milliseconds: 100);

  /// 150ms — medium component transitions (tooltips, badges)
  static const Duration short3 = Duration(milliseconds: 150);

  /// 200ms — component enter/exit animations
  static const Duration short4 = Duration(milliseconds: 200);

  /// 250ms — standard UI transitions (navigation, tab switch)
  static const Duration medium1 = Duration(milliseconds: 250);

  /// 300ms — page-level transitions, bottom sheets
  static const Duration medium2 = Duration(milliseconds: 300);

  /// 350ms — complex layout shifts
  static const Duration medium3 = Duration(milliseconds: 350);

  /// 400ms — large element transitions (FAB expand, hero)
  static const Duration medium4 = Duration(milliseconds: 400);

  /// 450ms — deliberate, prominent transitions
  static const Duration long1 = Duration(milliseconds: 450);

  /// 500ms — full-screen transitions, route changes
  static const Duration long2 = Duration(milliseconds: 500);

  /// 550ms — slow, expressive transitions
  static const Duration long3 = Duration(milliseconds: 550);

  /// 600ms — slowest, most expressive transitions
  static const Duration long4 = Duration(milliseconds: 600);

  // ─── Curve Tokens (M3 Easing) ─────────────────────────────────────────────

  /// Emphasized — large spatial changes (page enter, FAB morph)
  /// Equivalent to M3 emphasized easing
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;

  /// Emphasized Decelerate — element entering screen
  static const Curve emphasizedDecelerate = Curves.easeOutCubic;

  /// Emphasized Accelerate — element leaving screen
  static const Curve emphasizedAccelerate = Curves.easeInCubic;

  /// Standard — most component transitions
  static const Curve standard = Curves.easeInOutCubic;

  /// Standard Decelerate — element entering at rest
  static const Curve standardDecelerate = Curves.easeOut;

  /// Standard Accelerate — element departing from rest
  static const Curve standardAccelerate = Curves.easeIn;

  /// Linear — continuous motion (progress indicators, sliders)
  static const Curve linear = Curves.linear;

  // ─── Semantic Shortcuts ───────────────────────────────────────────────────

  /// Quick fade-in for images and thumbnails
  static const Duration imageFade = medium1;

  /// Bottom sheet slide-up animation
  static const Duration sheetEnter = medium2;

  /// Grid/list item stagger base delay
  static const Duration staggerBase = short3;

  /// Multi-select action bar slide animation
  static const Duration actionBarSlide = short4;
}
