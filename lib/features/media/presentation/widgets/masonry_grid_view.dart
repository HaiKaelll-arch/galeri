import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../domain/entities/media_item.dart';
import 'media_card.dart';

/// MasonryGridViewWidget: Responsive staggered masonry grid layout.
/// Dynamically calculates column count using LayoutBuilder to prevent layout stretch.
class MasonryGridViewWidget extends StatelessWidget {
  final List<MediaItem> items;
  final Set<String> selectedIds;
  final Function(MediaItem) onItemTap;
  final Function(MediaItem) onItemLongPress;

  const MasonryGridViewWidget({
    super.key,
    required this.items,
    required this.selectedIds,
    required this.onItemTap,
    required this.onItemLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int crossAxisCount = (width / 180).clamp(2, 10).toInt();

        return MasonryGridView.count(
          padding: const EdgeInsets.all(8),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = selectedIds.contains(item.id);
            final aspectRatio = (item.width > 0 && item.height > 0)
                ? item.width / item.height
                : 1.0;

            return AspectRatio(
              aspectRatio: aspectRatio.clamp(0.6, 1.8),
              child: MediaCard(
                item: item,
                isSelected: isSelected,
                isSelectionMode: selectedIds.isNotEmpty,
                onTap: () => onItemTap(item),
                onLongPress: () => onItemLongPress(item),
              ),
            );
          },
        );
      },
    );
  }
}
