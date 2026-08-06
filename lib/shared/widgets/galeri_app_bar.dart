import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/design_tokens.dart';

/// GaleriAppBar: Reusable adaptive app bar with optional search, selection mode,
/// and contextual actions. Extends SliverAppBar for scroll-aware behavior.
class GaleriAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final bool showBack;
  final PreferredSizeWidget? bottom;

  const GaleriAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = false,
    this.showBack = false,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return AppBar(
      title: Text(title, style: tt.titleLarge),
      centerTitle: centerTitle,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      surfaceTintColor: cs.surfaceTint,
      scrolledUnderElevation: 3,
      automaticallyImplyLeading: showBack,
      leading: leading,
      actions: actions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );
}

/// GaleriSliverAppBar: Collapsible sliver app bar for scrollable screens
class GaleriSliverAppBar extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final bool pinned;
  final bool floating;
  final double expandedHeight;
  final Widget? flexibleSpace;

  const GaleriSliverAppBar({
    super.key,
    required this.title,
    this.actions,
    this.pinned = true,
    this.floating = false,
    this.expandedHeight = 120,
    this.flexibleSpace,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return SliverAppBar(
      title: Text(title, style: tt.titleLarge),
      pinned: pinned,
      floating: floating,
      snap: floating,
      expandedHeight: expandedHeight,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      surfaceTintColor: cs.surfaceTint,
      scrolledUnderElevation: 3,
      actions: actions,
      flexibleSpace: flexibleSpace ??
          FlexibleSpaceBar(
            titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            collapseMode: CollapseMode.parallax,
          ),
    );
  }
}

/// GaleriSelectionAppBar: App bar shown when media items are selected (multi-select mode)
class GaleriSelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int selectedCount;
  final VoidCallback onClose;
  final List<Widget> actions;

  const GaleriSelectionAppBar({
    super.key,
    required this.selectedCount,
    required this.onClose,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return AnimatedContainer(
      duration: AppMotion.short4,
      curve: AppMotion.emphasized,
      child: AppBar(
        backgroundColor: cs.secondaryContainer,
        foregroundColor: cs.onSecondaryContainer,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: onClose,
          color: cs.onSecondaryContainer,
        ),
        title: Text(
          '$selectedCount dipilih',
          style: tt.titleMedium?.copyWith(color: cs.onSecondaryContainer),
        ),
        actions: actions,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
