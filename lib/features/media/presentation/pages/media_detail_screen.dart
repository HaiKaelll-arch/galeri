import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/media_metadata.dart';
import '../bloc/media_bloc.dart';
import '../bloc/media_event.dart';

class MediaDetailScreen extends StatefulWidget {
  final MediaItem? mediaItem;
  final List<MediaItem>? items;
  final List<MediaItem> playlist;
  final int initialIndex;

  const MediaDetailScreen({
    super.key,
    this.mediaItem,
    this.items,
    this.playlist = const [],
    this.initialIndex = 0,
  });

  @override
  State<MediaDetailScreen> createState() => _MediaDetailScreenState();
}

class _MediaDetailScreenState extends State<MediaDetailScreen> {
  late MediaItem _item;
  VideoPlayerController? _videoController;
  MediaMetadata? _metadata;
  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    if (widget.mediaItem != null) {
      _item = widget.mediaItem!;
    } else if (widget.items != null && widget.items!.isNotEmpty) {
      _item = widget.items![widget.initialIndex.clamp(0, widget.items!.length - 1)];
    } else if (widget.playlist.isNotEmpty) {
      _item = widget.playlist[widget.initialIndex.clamp(0, widget.playlist.length - 1)];
    } else {
      _item = MediaItem(
        id: 'placeholder',
        filePath: '',
        fileName: 'Media',
        mediaType: MediaType.photo,
        mimeType: 'image/jpeg',
        fileSize: 0,
        width: 1920,
        height: 1080,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    _initVideoIfNeeded();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMetadata());
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _initVideoIfNeeded() async {
    if (_item.mediaType == MediaType.video) {
      if (kIsWeb) {
        _videoController =
            VideoPlayerController.networkUrl(Uri.parse(_item.filePath));
      } else {
        _videoController = VideoPlayerController.file(File(_item.filePath));
      }
      await _videoController?.initialize();
      // Listen for position changes to rebuild scrubber
      _videoController?.addListener(() {
        if (mounted) setState(() {});
      });
      if (mounted) setState(() {});
    }
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && (_videoController?.value.isPlaying ?? false)) {
        setState(() => _showControls = false);
      }
    });
  }

  void _togglePlayPause() {
    final ctrl = _videoController!;
    setState(() {
      if (ctrl.value.isPlaying) {
        ctrl.pause();
        _hideTimer?.cancel();
        setState(() => _showControls = true);
      } else {
        ctrl.play();
        _startHideTimer();
      }
    });
  }

  Future<void> _loadMetadata() async {
    try {
      final repo = context.read<MediaBloc>().repository;
      final meta = await repo.getMediaMetadata(_item.id);
      if (mounted) {
        setState(() {
          _metadata = meta;
        });
      }
    } catch (_) {
      // metadata simply stays null
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }


  void _showMoreOptions() {
    final cs = context.cs;
    final tt = context.tt;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MoreOptionsSheet(
        item: _item,
        metadata: _metadata,
        formatSize: _formatSize,
        cs: cs,
        tt: tt,
      ),
    );
  }

  void _confirmDelete() {
    final cs = context.cs;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Media'),
        content: const Text('Foto/video ini akan dipindahkan ke sampah. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              context.read<MediaBloc>().add(SoftDeleteMediaEvent(_item.id));
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    final dateStr = DateFormat('d MMMM yyyy').format(_item.createdAt);
    final timeStr = DateFormat('HH:mm').format(_item.createdAt);

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              dateStr,
              style: tt.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
            Text(
              timeStr,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        centerTitle: false,
        actions: const [],
      ),
      body: Column(
        children: [
          // ── Image / Video Preview ────────────────────────────────────────
          Expanded(
            child: _buildMediaPreview(),
          ),

          // ── Bottom Action Bar ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border(
                top: BorderSide(
                  color: cs.outline.withValues(alpha: 0.12),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Favorite
                _ActionBtn(
                  icon: _item.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _item.isFavorite ? Colors.redAccent : null,
                  onTap: () {
                    context.read<MediaBloc>().add(
                          ToggleFavoriteEvent(_item.id, !_item.isFavorite),
                        );
                    setState(() {
                      _item = _item.copyWith(isFavorite: !_item.isFavorite);
                    });
                  },
                ),
                // Delete / Trash
                _ActionBtn(
                  icon: Icons.delete_outline_rounded,
                  onTap: _confirmDelete,
                ),
                // More / Three Dots
                _ActionBtn(
                  icon: Icons.more_horiz_rounded,
                  onTap: _showMoreOptions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaPreview() {
    final cs = context.cs;

    if (_videoController != null && _videoController!.value.isInitialized) {
      final ctrl = _videoController!;
      final position = ctrl.value.position;
      final duration = ctrl.value.duration;
      final progress = duration.inMilliseconds > 0
          ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
          : 0.0;

      String fmtDuration(Duration d) {
        final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
        final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
        return '$m:$s';
      }

      return GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video fills entire area with correct aspect ratio
            Center(
              child: Hero(
                tag: 'media_${_item.id}',
                child: AspectRatio(
                  aspectRatio: ctrl.value.aspectRatio,
                  child: VideoPlayer(ctrl),
                ),
              ),
            ),

            // Controls overlay (auto-hide)
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !_showControls,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Play / Pause button in center
                    Expanded(
                      child: GestureDetector(
                        onTap: _togglePlayPause,
                        behavior: HitTestBehavior.translucent,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              key: ValueKey(ctrl.value.isPlaying),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(14),
                              child: Icon(
                                ctrl.value.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Scrubber + time at bottom
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Time label
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${fmtDuration(position)}  /  ${fmtDuration(duration)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Seek slider
                          SliderTheme(
                            data: SliderThemeData(
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                              trackHeight: 4,
                              activeTrackColor: Colors.white,
                              inactiveTrackColor: Colors.white30,
                              thumbColor: Colors.white,
                              overlayColor: Colors.white24,
                            ),
                            child: Slider(
                              value: progress,
                              onChanged: (val) {
                                final seekTo = Duration(
                                  milliseconds: (val * duration.inMilliseconds).toInt(),
                                );
                                ctrl.seekTo(seekTo);
                                _startHideTimer();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Hero(
      tag: 'media_${_item.id}',
      child: Image.file(
        File(_item.filePath),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Container(
          color: cs.surfaceContainerHighest,
          child: const Icon(Icons.broken_image_rounded, size: 64),
        ),
      ),
    );
  }
}

// ── More Options Bottom Sheet ─────────────────────────────────────────────────

class _MoreOptionsSheet extends StatelessWidget {
  final MediaItem item;
  final MediaMetadata? metadata;
  final String Function(int) formatSize;
  final ColorScheme cs;
  final TextTheme tt;

  const _MoreOptionsSheet({
    required this.item,
    required this.metadata,
    required this.formatSize,
    required this.cs,
    required this.tt,
  });

  @override
  Widget build(BuildContext context) {
    final hasDescription = item.description.trim().isNotEmpty;
    final hasLocation = metadata != null &&
        (metadata!.latitude != null && metadata!.longitude != null);
    final locationText = metadata?.locationString;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Description ───────────────────────────────────────────────
            _SectionHeader(icon: Icons.notes_rounded, label: 'Deskripsi', cs: cs, tt: tt),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                hasDescription
                    ? item.description
                    : 'Tidak ada deskripsi.',
                style: tt.bodyMedium?.copyWith(
                  color: hasDescription ? cs.onSurface : cs.onSurfaceVariant,
                  fontStyle: hasDescription ? FontStyle.normal : FontStyle.italic,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Location ──────────────────────────────────────────────────
            _SectionHeader(icon: Icons.location_on_rounded, label: 'Lokasi', cs: cs, tt: tt),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    hasLocation ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                    size: 20,
                    color: hasLocation ? const Color(0xFF3D6FE8) : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasLocation || (locationText != null && locationText != 'Lokasi Tidak Tersedia')
                              ? (locationText ?? 'Lokasi tidak tersedia')
                              : 'Lokasi tidak tersedia',
                          style: tt.bodyMedium?.copyWith(
                            color: (hasLocation || (locationText != null && locationText != 'Lokasi Tidak Tersedia'))
                                ? cs.onSurface
                                : cs.onSurfaceVariant,
                            fontStyle: hasLocation ? FontStyle.normal : FontStyle.italic,
                          ),
                        ),
                        if (hasLocation && metadata!.latitude != null)
                          Text(
                            '${metadata!.latitude!.toStringAsFixed(5)}, ${metadata!.longitude!.toStringAsFixed(5)}',
                            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Resolution & Size Row ─────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.aspect_ratio_rounded,
                    label: 'RESOLUSI',
                    value: '${item.width} × ${item.height}',
                    cs: cs,
                    tt: tt,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.folder_outlined,
                    label: 'UKURAN',
                    value: formatSize(item.fileSize),
                    cs: cs,
                    tt: tt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final ColorScheme cs;
  final TextTheme tt;

  const _SectionHeader({
    required this.icon,
    required this.label,
    required this.cs,
    required this.tt,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF3D6FE8)),
        const SizedBox(width: 8),
        Text(
          label,
          style: tt.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final ColorScheme cs;
  final TextTheme tt;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.cs,
    required this.tt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: const Color(0xFF3D6FE8)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF3D6FE8),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 22,
          color: color ?? cs.onSurface,
        ),
      ),
    );
  }
}
