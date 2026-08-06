import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radius.dart';

/// GaleriSnackbar: Centralized SnackBar factory methods.
/// All colors sourced from ThemeData — no hardcoded colors.
abstract class GaleriSnackbar {
  /// Standard info snackbar
  static void show(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      message: message,
      icon: Icons.info_outline_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  /// Success snackbar (green tint via tertiary container)
  static void success(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.check_circle_outline_rounded,
    );
  }

  /// Error snackbar
  static void error(BuildContext context, String message, {VoidCallback? onRetry}) {
    _show(
      context,
      message: message,
      icon: Icons.error_outline_rounded,
      actionLabel: onRetry != null ? 'Coba Lagi' : null,
      onAction: onRetry,
    );
  }

  /// Undo snackbar for delete actions
  static void undo(
    BuildContext context,
    String message,
    VoidCallback onUndo,
  ) {
    _show(
      context,
      message: message,
      icon: Icons.delete_outline_rounded,
      actionLabel: 'Urungkan',
      onAction: onUndo,
      duration: const Duration(seconds: 5),
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, size: 18, color: Theme.of(context).colorScheme.onInverseSurface),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          duration: duration,
          action: actionLabel != null
              ? SnackBarAction(
                  label: actionLabel,
                  onPressed: onAction ?? () {},
                )
              : null,
        ),
      );
  }
}

// ─── Dialog ──────────────────────────────────────────────────────────────────

/// GaleriDialog: Reusable Material 3 dialog factory methods.
abstract class GaleriDialog {
  /// Standard confirmation dialog
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String content,
    String confirmLabel = 'Konfirmasi',
    String cancelLabel = 'Batal',
    bool destructive = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: cs.error,
                    foregroundColor: cs.onError,
                  )
                : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  /// Delete confirmation dialog
  static Future<bool?> confirmDelete(
    BuildContext context, {
    required String itemName,
    bool permanent = false,
  }) {
    return confirm(
      context,
      title: permanent ? 'Hapus Permanen?' : 'Pindah ke Sampah?',
      content: permanent
          ? '"$itemName" akan dihapus secara permanen dan tidak dapat dipulihkan.'
          : '"$itemName" akan dipindahkan ke Tempat Sampah.',
      confirmLabel: permanent ? 'Hapus Permanen' : 'Pindah ke Sampah',
      destructive: true,
    );
  }
}

// ─── Bottom Sheet ─────────────────────────────────────────────────────────────

/// GaleriBottomSheet: Reusable bottom sheet factory methods.
abstract class GaleriBottomSheet {
  /// Show a modal bottom sheet with standard Galeri styling
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    bool isScrollControlled = true,
    bool useSafeArea = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      builder: (_) => child,
    );
  }

  /// Show a menu-style action sheet
  static Future<T?> showActions<T>(
    BuildContext context, {
    required String title,
    required List<GaleriSheetAction<T>> actions,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(
              title,
              style: tt.titleMedium?.copyWith(color: cs.onSurface),
            ),
          ),
          const Divider(height: 1),
          ...actions.map(
            (action) => ListTile(
              leading: Icon(
                action.icon,
                color: action.destructive ? cs.error : cs.onSurfaceVariant,
              ),
              title: Text(
                action.label,
                style: tt.bodyLarge?.copyWith(
                  color: action.destructive ? cs.error : cs.onSurface,
                ),
              ),
              onTap: () => Navigator.pop(ctx, action.value),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBR),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Data class for GaleriBottomSheet action items
class GaleriSheetAction<T> {
  final IconData icon;
  final String label;
  final T value;
  final bool destructive;

  const GaleriSheetAction({
    required this.icon,
    required this.label,
    required this.value,
    this.destructive = false,
  });
}

// ─── FAB ─────────────────────────────────────────────────────────────────────

/// GaleriFAB: Animated FAB that collapses/expands based on scroll position.
class GaleriFAB extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final bool extended;

  const GaleriFAB({
    super.key,
    required this.onPressed,
    this.icon = Icons.add_photo_alternate_rounded,
    this.label = 'Tambah Media',
    this.extended = true,
  });

  @override
  State<GaleriFAB> createState() => _GaleriFABState();
}

class _GaleriFABState extends State<GaleriFAB>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.medium1);
    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: AppMotion.emphasizedDecelerate);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: widget.extended
          ? FloatingActionButton.extended(
              onPressed: widget.onPressed,
              icon: Icon(widget.icon),
              label: Text(widget.label),
            )
          : FloatingActionButton(
              onPressed: widget.onPressed,
              child: Icon(widget.icon),
            ),
    );
  }
}
