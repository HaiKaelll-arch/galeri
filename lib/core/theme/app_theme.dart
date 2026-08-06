import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_motion.dart';
import 'app_radius.dart';
import 'app_typography.dart';
import 'color_schemes.dart';
import 'design_tokens.dart';

/// AppTheme: Centralized Material Design 3 ThemeData factory.
/// All colors are sourced from the ambient ColorScheme — zero hardcoded colors.
abstract class AppTheme {
  static ThemeData lightTheme(ColorScheme? dynamicScheme) {
    final cs = AppColorSchemes.buildScheme(
      brightness: Brightness.light,
      dynamicScheme: dynamicScheme,
    );
    return _build(cs);
  }

  static ThemeData darkTheme(ColorScheme? dynamicScheme) {
    final cs = AppColorSchemes.buildScheme(
      brightness: Brightness.dark,
      dynamicScheme: dynamicScheme,
    );
    return _build(cs);
  }

  static ThemeData _build(ColorScheme cs) {
    final bool isDark = cs.brightness == Brightness.dark;
    final textTheme = AppTypography.buildTextTheme(cs);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      brightness: cs.brightness,
      textTheme: textTheme,
      scaffoldBackgroundColor: cs.surface,
      canvasColor: cs.surface,
      cardColor: cs.surfaceContainerLow,

      // ─── AppBar ─────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: cs.shadow,
        surfaceTintColor: cs.surfaceTint,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: cs.onSurface),
        toolbarTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        iconTheme: IconThemeData(color: cs.onSurface, size: 24),
        actionsIconTheme: IconThemeData(color: cs.onSurfaceVariant, size: 24),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: cs.surfaceContainer,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: cs.surfaceContainer,
              ),
      ),

      // ─── Bottom Navigation Bar ──────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cs.surfaceContainer,
        indicatorColor: cs.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelMedium?.copyWith(
              color: cs.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            );
          }
          return textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: cs.onSecondaryContainer, size: 24);
          }
          return IconThemeData(color: cs.onSurfaceVariant, size: 24);
        }),
        elevation: 3,
        shadowColor: cs.shadow,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return cs.onSurface.withValues(alpha: 0.12);
          }
          if (states.contains(WidgetState.hovered)) {
            return cs.onSurface.withValues(alpha: 0.08);
          }
          return Colors.transparent;
        }),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),

      // ─── Navigation Rail (Tablet) ───────────────────────────────────────
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cs.surfaceContainerLow,
        indicatorColor: cs.secondaryContainer,
        selectedIconTheme: IconThemeData(color: cs.onSecondaryContainer, size: 24),
        unselectedIconTheme: IconThemeData(color: cs.onSurfaceVariant, size: 24),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: cs.onSurface,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        elevation: 0,
        useIndicator: true,
        minWidth: 80,
        groupAlignment: -1.0,
      ),

      // ─── Cards ──────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: cs.surfaceContainerLow,
        shadowColor: cs.shadow,
        surfaceTintColor: cs.surfaceTint,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBR),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),

      // ─── Filled Button ──────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          disabledBackgroundColor: cs.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: cs.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBR),
          minimumSize: const Size(64, 40),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          textStyle: textTheme.labelLarge,
          animationDuration: AppMotion.short4,
        ),
      ),

      // ─── Outlined Button ─────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          disabledForegroundColor: cs.onSurface.withValues(alpha: 0.38),
          side: BorderSide(color: cs.outline),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBR),
          minimumSize: const Size(64, 40),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          textStyle: textTheme.labelLarge,
          animationDuration: AppMotion.short4,
        ),
      ),

      // ─── Text Button ─────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          disabledForegroundColor: cs.onSurface.withValues(alpha: 0.38),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBR),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle: textTheme.labelLarge,
          animationDuration: AppMotion.short4,
        ),
      ),

      // ─── Icon Button ────────────────────────────────────────────────────
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: cs.onSurfaceVariant,
          highlightColor: cs.onSurface.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          minimumSize: const Size(40, 40),
        ),
      ),

      // ─── FAB ────────────────────────────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.onPrimaryContainer,
        elevation: 6,
        focusElevation: 8,
        hoverElevation: 8,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBR),
        extendedTextStyle: textTheme.labelLarge,
      ),

      // ─── Chips ──────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceContainerLow,
        selectedColor: cs.secondaryContainer,
        labelStyle: textTheme.labelMedium,
        side: BorderSide(color: cs.outline),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smBR),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        elevation: 0,
        pressElevation: 0,
      ),

      // ─── Input Fields ───────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: AppRadius.fullBR,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.fullBR,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.fullBR,
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.fullBR,
          borderSide: BorderSide(color: cs.error),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        labelStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        prefixIconColor: cs.onSurfaceVariant,
        suffixIconColor: cs.onSurfaceVariant,
      ),

      // ─── Bottom Sheet ───────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surfaceContainerLow,
        surfaceTintColor: cs.surfaceTint,
        modalBackgroundColor: cs.surfaceContainerLow,
        modalBarrierColor: cs.scrim.withValues(alpha: 0.32),
        elevation: 1,
        modalElevation: 1,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.topOnly(AppRadius.xxl)),
        showDragHandle: true,
        dragHandleColor: cs.onSurfaceVariant.withValues(alpha: 0.4),
        dragHandleSize: const Size(32, 4),
        clipBehavior: Clip.antiAlias,
      ),

      // ─── Dialog ─────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        surfaceTintColor: cs.surfaceTint,
        elevation: 6,
        shadowColor: cs.shadow,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xxlBR),
        titleTextStyle: textTheme.headlineSmall?.copyWith(color: cs.onSurface),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),

      // ─── SnackBar ───────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cs.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onInverseSurface),
        actionTextColor: cs.inversePrimary,
        elevation: 6,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
        width: 360,
      ),

      // ─── List Tile ──────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        selectedTileColor: cs.secondaryContainer.withValues(alpha: 0.5),
        iconColor: cs.onSurfaceVariant,
        textColor: cs.onSurface,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        titleTextStyle: textTheme.bodyLarge?.copyWith(color: cs.onSurface),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
      ),

      // ─── Divider ────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      // ─── Popup Menu ─────────────────────────────────────────────────────
      popupMenuTheme: PopupMenuThemeData(
        color: cs.surfaceContainerHigh,
        surfaceTintColor: cs.surfaceTint,
        elevation: 3,
        shadowColor: cs.shadow,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBR),
        textStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(color: cs.onSurface),
        ),
      ),

      // ─── Tooltip ────────────────────────────────────────────────────────
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: cs.inverseSurface,
          borderRadius: AppRadius.xsBR,
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: cs.onInverseSurface),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        waitDuration: const Duration(milliseconds: 500),
      ),

      // ─── Slider ─────────────────────────────────────────────────────────
      sliderTheme: SliderThemeData(
        activeTrackColor: cs.primary,
        inactiveTrackColor: cs.primaryContainer,
        thumbColor: cs.primary,
        overlayColor: cs.primary.withValues(alpha: 0.12),
        valueIndicatorColor: cs.primary,
        valueIndicatorTextStyle: textTheme.labelMedium?.copyWith(color: cs.onPrimary),
      ),

      // ─── Progress Indicator ─────────────────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: cs.primaryContainer,
        circularTrackColor: cs.primaryContainer,
      ),

      // ─── Switch ─────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? cs.onPrimary : cs.outline),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? cs.primary
                : cs.surfaceContainerHighest),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? Colors.transparent
                : cs.outline),
      ),

      // ─── Icon Theme ─────────────────────────────────────────────────────
      iconTheme: IconThemeData(color: cs.onSurface, size: 24),
      primaryIconTheme: IconThemeData(color: cs.onPrimary, size: 24),

      // ─── Page Transition Animations ─────────────────────────────────────
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),

      // ─── Custom Design Token ThemeExtension ─────────────────────────────
      extensions: [
        cs.brightness == Brightness.light
            ? GaleriDesignTokens.light(cs)
            : GaleriDesignTokens.dark(cs),
      ],
    );
  }
}
