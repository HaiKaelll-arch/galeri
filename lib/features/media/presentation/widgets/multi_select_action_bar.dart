import 'package:flutter/material.dart';

class MultiSelectActionBar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback onClearSelection;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;
  final VoidCallback onShare;

  const MultiSelectActionBar({
    super.key,
    required this.selectedCount,
    required this.onClearSelection,
    required this.onFavorite,
    required this.onDelete,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onClearSelection,
          ),
          const SizedBox(width: 8),
          Text(
            '$selectedCount dipilih',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Bagikan',
            onPressed: onShare,
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Favoritkan',
            onPressed: onFavorite,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Hapus ke Sampah',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
