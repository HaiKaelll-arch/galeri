import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_state.dart';
import '../../../media/presentation/pages/media_detail_screen.dart';
import '../../../media/presentation/widgets/square_grid_view.dart';
import '../../../media/domain/entities/media_item.dart';

class SmartAlbumDetailScreen extends StatelessWidget {
  final String title;
  final bool Function(MediaItem) filter;

  const SmartAlbumDetailScreen({
    super.key,
    required this.title,
    required this.filter,
  });

  void _openDetail(BuildContext context, List<MediaItem> items, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MediaDetailScreen(
          mediaItem: items[index],
          playlist: items,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: tt.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
      ),
      body: BlocBuilder<MediaBloc, MediaState>(
        builder: (context, state) {
          if (state is MediaLoadedState) {
            final filteredItems = state.processedActiveItems.where(filter).toList();

            if (filteredItems.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_album_outlined, size: 64, color: cs.onSurfaceVariant),
                    const SizedBox(height: 16),
                    Text('Album kosong', style: tt.titleLarge?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              );
            }

            return SquareGridView(
              items: filteredItems,
              selectedIds: const {},
              onItemTap: (item) {
                final idx = filteredItems.indexOf(item);
                _openDetail(context, filteredItems, idx);
              },
              onItemLongPress: (item) {}, // No selection for now
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
