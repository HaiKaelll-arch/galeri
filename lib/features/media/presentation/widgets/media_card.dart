import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../domain/entities/media_item.dart';
import 'media_badges.dart';

class MediaCard extends StatefulWidget {
  final MediaItem item;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const MediaCard({
    super.key,
    required this.item,
    this.isSelected = false,
    this.isSelectionMode = false,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  bool _isHovered = false;
  String? _generatedThumbPath;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _checkOrGenerateVideoThumbnail();
  }

  @override
  void didUpdateWidget(MediaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id || oldWidget.item.filePath != widget.item.filePath) {
      _videoController?.dispose();
      _videoController = null;
      _generatedThumbPath = null;
      _checkOrGenerateVideoThumbnail();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _checkOrGenerateVideoThumbnail() async {
    if (widget.item.mediaType != MediaType.video || kIsWeb) return;

    final thumbPath = widget.item.thumbnailPath;
    if (thumbPath != null && File(thumbPath).existsSync() && widget.item.duration > 0) {
      return;
    }

    try {
      final controller = VideoPlayerController.file(File(widget.item.filePath));
      await controller.initialize();
      if (mounted) {
        setState(() {
          _videoController = controller;
        });
      } else {
        controller.dispose();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroTag = 'media_${widget.item.id}';

    Widget imageWidget;
    if (kIsWeb || widget.item.filePath.startsWith('http')) {
      imageWidget = Image.network(
        widget.item.filePath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildPlaceholder(),
      );
    } else {
      final thumbPath = _generatedThumbPath ?? widget.item.thumbnailPath;
      final isVideo = widget.item.mediaType == MediaType.video;

      if (thumbPath != null && File(thumbPath).existsSync()) {
        imageWidget = Image.file(
          File(thumbPath),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              isVideo ? _buildVideoPlaceholder() : _buildPlaceholder(),
        );
      } else if (isVideo && _videoController != null && _videoController!.value.isInitialized) {
        imageWidget = FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: _videoController!.value.size.width,
            height: _videoController!.value.size.height,
            child: VideoPlayer(_videoController!),
          ),
        );
      } else if (isVideo) {
        imageWidget = _buildVideoPlaceholder();
      } else {
        imageWidget = Image.file(
          File(widget.item.filePath),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPlaceholder(),
        );
      }
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _isHovered ? Matrix4.diagonal3Values(1.02, 1.02, 1.0) : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: widget.isSelected
                ? Border.all(color: theme.colorScheme.primary, width: 3)
                : null,
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: heroTag,
                  child: imageWidget,
                ),
                MediaBadges(
                  item: (widget.item.mediaType == MediaType.video &&
                          _videoController != null &&
                          _videoController!.value.isInitialized)
                      ? widget.item.copyWith(
                          duration: _videoController!.value.duration.inMilliseconds)
                      : widget.item,
                ),
                if (widget.isSelected)
                  Container(
                    color: theme.colorScheme.primary.withValues(alpha: 0.35),
                    child: const Center(
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.check_circle, color: Colors.blue, size: 28),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade800,
      child: const Center(
        child: Icon(Icons.image, color: Colors.white54, size: 36),
      ),
    );
  }

  Widget _buildVideoPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey.shade900, Colors.grey.shade800],
        ),
      ),
      child: const Center(
        child: Icon(Icons.play_circle_outline_rounded, color: Colors.white70, size: 44),
      ),
    );
  }
}
