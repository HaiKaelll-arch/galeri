import 'package:flutter/material.dart';
import '../../domain/entities/media_item.dart';
import 'media_card.dart';

/// SquareGridView: Responsive constraints-aware grid layout.
/// Dynamically calculates column count based on available width using LayoutBuilder,
/// preventing items from stretching unnaturally on Desktop/Web.
class SquareGridView extends StatelessWidget {
  final List<MediaItem> items;
  final Set<String> selectedIds;
  final Function(MediaItem) onItemTap;
  final Function(MediaItem) onItemLongPress;

  const SquareGridView({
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
        // Ideal item width is 160dp — calculate dynamic column count
        final double width = constraints.maxWidth;
        final int crossAxisCount = (width / 160).clamp(3, 12).toInt();

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.0,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isSelected = selectedIds.contains(item.id);
            return MediaCard(
              item: item,
              isSelected: isSelected,
              isSelectionMode: selectedIds.isNotEmpty,
              onTap: () => onItemTap(item),
              onLongPress: () => onItemLongPress(item),
            );
          },
        );
      },
    );
  }
}
