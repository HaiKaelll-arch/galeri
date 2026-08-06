import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/design_tokens.dart';
import '../../features/media/domain/entities/media_item.dart';

/// PhotoCard: Reusable thumbnail card for photos in grid views.
/// Supports selection state, favorite badge, long-press selection,
/// and shimmer loading placeholder.
class PhotoCard extends StatelessWidget {
  final MediaItem item;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;

  const PhotoCard({
    super.key,
    required this.item,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onLongPress,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tokens = context.tokens;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: AppMotion.short4,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: isSelected
              ? Border.all(color: cs.primary, width: 3)
              : Border.all(color: Colors.transparent, width: 3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            (borderRadius - 3).clamp(0, double.infinity),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ─── Thumbnail Image ─────────────────────────────────────
              _MediaImage(item: item),

              // ─── Bottom Gradient for Metadata ────────────────────────
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        tokens.thumbnailGradientStart,
                        tokens.thumbnailGradientEnd,
                      ],
                      stops: const [0.55, 1.0],
                    ),
                  ),
                ),
              ),

              // ─── Favorite Badge ──────────────────────────────────────
              if (item.isFavorite)
                Positioned(
                  top: 6,
                  right: 6,
                  child: _FavoriteBadge(),
                ),

              // ─── Motion Photo Badge ──────────────────────────────────
              if (item.mediaType == MediaType.motionPhoto)
                Positioned(
                  top: 6,
                  left: 6,
                  child: _MotionPhotoBadge(),
                ),

              // ─── Selection Overlay ───────────────────────────────────
              if (isSelectionMode)
                Positioned.fill(
                  child: AnimatedOpacity(
                    duration: AppMotion.short3,
                    opacity: isSelected ? 1.0 : 0.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.selectionOverlay,
                      ),
                    ),
                  ),
                ),

              // ─── Selection Checkmark ─────────────────────────────────
              if (isSelectionMode)
                Positioned(
                  top: 8,
                  right: 8,
                  child: AnimatedScale(
                    duration: AppMotion.short4,
                    curve: AppMotion.emphasized,
                    scale: isSelected ? 1.0 : 0.6,
                    child: AnimatedOpacity(
                      duration: AppMotion.short3,
                      opacity: isSelected ? 1.0 : 0.5,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? cs.primary : cs.surface.withValues(alpha: 0.8),
                          border: Border.all(
                            color: isSelected ? cs.primary : cs.outline,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? Icon(Icons.check_rounded, color: cs.onPrimary, size: 14)
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// VideoCard: Reusable thumbnail card for videos with duration badge.
class VideoCard extends StatelessWidget {
  final MediaItem item;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;

  const VideoCard({
    super.key,
    required this.item,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onLongPress,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final tokens = context.tokens;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: AppMotion.short4,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          border: isSelected
              ? Border.all(color: cs.primary, width: 3)
              : Border.all(color: Colors.transparent, width: 3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            (borderRadius - 3).clamp(0, double.infinity),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ─── Thumbnail ────────────────────────────────────────────
              _MediaImage(item: item),

              // ─── Gradient ────────────────────────────────────────────
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        tokens.thumbnailGradientStart,
                        tokens.thumbnailGradientEnd,
                      ],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
              ),

              // ─── Video Play Icon ──────────────────────────────────────
              Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cs.surface.withValues(alpha: 0.75),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: cs.onSurface,
                    size: 26,
                  ),
                ),
              ),

              // ─── Duration Badge ───────────────────────────────────────
              if (item.duration > 0)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: cs.scrim.withValues(alpha: 0.65),
                      borderRadius: AppRadius.xsBR,
                    ),
                    child: Text(
                      _formatDuration(item.duration),
                      style: tt.labelSmall?.copyWith(color: cs.onPrimary),
                    ),
                  ),
                ),

              // ─── Video Type Badge ─────────────────────────────────────
              Positioned(
                top: 8,
                left: 8,
                child: _VideoBadge(),
              ),

              // ─── Selection Overlay ────────────────────────────────────
              if (isSelectionMode)
                Positioned.fill(
                  child: AnimatedOpacity(
                    duration: AppMotion.short3,
                    opacity: isSelected ? 1.0 : 0.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: tokens.selectionOverlay),
                    ),
                  ),
                ),

              if (isSelectionMode)
                Positioned(
                  top: 8,
                  right: 8,
                  child: AnimatedScale(
                    duration: AppMotion.short4,
                    curve: AppMotion.emphasized,
                    scale: isSelected ? 1.0 : 0.6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? cs.primary
                            : cs.surface.withValues(alpha: 0.8),
                        border: Border.all(
                          color: isSelected ? cs.primary : cs.outline,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Icon(Icons.check_rounded, color: cs.onPrimary, size: 14)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

// ─── Private Sub-Widgets ──────────────────────────────────────────────────────

class _MediaImage extends StatelessWidget {
  final MediaItem item;
  const _MediaImage({required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;

    // Fallback placeholder widget
    final placeholder = Container(
      color: cs.surfaceContainerHighest,
      child: Icon(
        item.mediaType == MediaType.video
            ? Icons.videocam_rounded
            : Icons.image_rounded,
        color: cs.onSurfaceVariant.withValues(alpha: 0.4),
        size: 32,
      ),
    );

    if (item.thumbnailPath == null) return placeholder;

    if (kIsWeb) {
      return Image.network(
        item.thumbnailPath!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }

    return Image.file(
      File(item.thumbnailPath!),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
      cacheWidth: 360,
    );
  }
}

class _FavoriteBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.scrim.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.favorite_rounded, color: cs.error, size: 14),
    );
  }
}

class _MotionPhotoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.scrim.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.motion_photos_on_rounded, color: cs.secondary, size: 14),
    );
  }
}

class _VideoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.scrim.withValues(alpha: 0.5),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.videocam_rounded, color: cs.tertiary, size: 14),
    );
  }
}
