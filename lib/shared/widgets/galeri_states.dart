import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/design_tokens.dart';

// ─── Empty State ─────────────────────────────────────────────────────────────

/// GaleriEmptyState: Animated empty state with icon, title, and CTA button.
class GaleriEmptyState extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const GaleriEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  State<GaleriEmptyState> createState() => _GaleriEmptyStateState();
}

class _GaleriEmptyStateState extends State<GaleriEmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.medium2);
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: AppMotion.standardDecelerate);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: AppMotion.emphasizedDecelerate));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, size: 48, color: cs.onPrimaryContainer),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.title,
                  style: tt.headlineSmall?.copyWith(color: cs.onSurface),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.subtitle,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                if (widget.actionLabel != null && widget.onAction != null) ...[
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: widget.onAction,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(widget.actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Loading / Shimmer State ─────────────────────────────────────────────────

/// GaleriLoadingGrid: Shimmer placeholder grid shown while media is loading.
class GaleriLoadingGrid extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;

  const GaleriLoadingGrid({
    super.key,
    this.itemCount = 12,
    this.crossAxisCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Shimmer.fromColors(
      baseColor: tokens.shimmerBase,
      highlightColor: tokens.shimmerHighlight,
      period: const Duration(milliseconds: 1200),
      child: GridView.builder(
        padding: const EdgeInsets.all(2),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 2,
          crossAxisSpacing: 2,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) => Container(
          decoration: BoxDecoration(
            color: tokens.shimmerBase,
            borderRadius: AppRadius.smBR,
          ),
        ),
      ),
    );
  }
}

/// GaleriLoadingList: Shimmer placeholder for list views.
class GaleriLoadingList extends StatelessWidget {
  final int itemCount;

  const GaleriLoadingList({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Shimmer.fromColors(
      baseColor: tokens.shimmerBase,
      highlightColor: tokens.shimmerHighlight,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: tokens.shimmerBase,
                borderRadius: AppRadius.mdBR,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: tokens.shimmerBase,
                      borderRadius: AppRadius.xsBR,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 160,
                    decoration: BoxDecoration(
                      color: tokens.shimmerBase,
                      borderRadius: AppRadius.xsBR,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Error State ─────────────────────────────────────────────────────────────

/// GaleriErrorState: Error display with retry action.
class GaleriErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const GaleriErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: cs.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.broken_image_rounded,
                size: 48,
                color: cs.onErrorContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Terjadi Kesalahan',
              style: tt.headlineSmall?.copyWith(color: cs.onSurface),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
