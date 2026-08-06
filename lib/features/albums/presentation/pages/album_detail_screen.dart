import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_state.dart';
import '../../../media/presentation/pages/media_detail_screen.dart';
import '../../../media/presentation/widgets/square_grid_view.dart';
import '../../data/album_repository.dart';
import '../../domain/entities/album.dart';
import '../../../media/domain/entities/media_item.dart';
import 'add_media_to_album_screen.dart';

class AlbumDetailScreen extends StatefulWidget {
  final Album album;

  const AlbumDetailScreen({super.key, required this.album});

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  final AlbumRepository _albumRepo = AlbumRepository();
  List<String> _mediaIds = [];
  bool _isLoading = true;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadAlbumMedia();
  }

  Future<void> _loadAlbumMedia() async {
    final ids = await _albumRepo.getMediaIdsForAlbum(widget.album.id);
    if (mounted) {
      setState(() {
        _mediaIds = ids;
        _isLoading = false;
      });
    }
  }

  void _openDetail(List<MediaItem> items, int index) {
    if (_selectedIds.isNotEmpty) return;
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

  void _navigateToAddMedia() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddMediaToAlbumScreen(
          album: widget.album,
          alreadyAddedIds: _mediaIds,
        ),
      ),
    );

    if (result == true) {
      _loadAlbumMedia();
    }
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
          widget.album.name,
          style: tt.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : BlocBuilder<MediaBloc, MediaState>(
              builder: (context, state) {
                if (state is MediaLoadedState) {
                  final albumItems = state.processedActiveItems
                      .where((item) => _mediaIds.contains(item.id))
                      .toList();

                  if (albumItems.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_album_outlined, size: 64, color: cs.onSurfaceVariant),
                          const SizedBox(height: 16),
                          Text('Album kosong', style: tt.titleLarge?.copyWith(color: cs.onSurfaceVariant)),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _navigateToAddMedia,
                            icon: const Icon(Icons.add_photo_alternate_rounded),
                            label: const Text('Tambahkan Foto'),
                          ),
                        ],
                      ),
                    );
                  }

                  return SquareGridView(
                    items: albumItems,
                    selectedIds: _selectedIds,
                    onItemTap: (item) {
                      final idx = albumItems.indexOf(item);
                      _openDetail(albumItems, idx);
                    },
                    onItemLongPress: (item) {}, // No multi-select in album detail for now
                  );
                }
                return const SizedBox();
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddMedia,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
