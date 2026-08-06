import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_state.dart';
import '../../../media/presentation/widgets/media_card.dart';
import '../../data/album_repository.dart';
import '../../domain/entities/album.dart';

class AddMediaToAlbumScreen extends StatefulWidget {
  final Album album;
  final List<String> alreadyAddedIds;

  const AddMediaToAlbumScreen({
    super.key,
    required this.album,
    required this.alreadyAddedIds,
  });

  @override
  State<AddMediaToAlbumScreen> createState() => _AddMediaToAlbumScreenState();
}

class _AddMediaToAlbumScreenState extends State<AddMediaToAlbumScreen> {
  final AlbumRepository _albumRepo = AlbumRepository();
  final Set<String> _selectedIds = {};

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _saveSelection() async {
    if (_selectedIds.isEmpty) return;
    
    await _albumRepo.addMediaToAlbum(widget.album.id, _selectedIds.toList());
    if (mounted) {
      Navigator.pop(context, true); // true indicates changes were made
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
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tambah Foto/Video',
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: cs.onSurface),
        ),
        actions: [
          if (_selectedIds.isNotEmpty)
            TextButton(
              onPressed: _saveSelection,
              child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: BlocBuilder<MediaBloc, MediaState>(
        builder: (context, state) {
          if (state is MediaLoadedState) {
            final availableItems = state.processedActiveItems
                .where((item) => !widget.alreadyAddedIds.contains(item.id))
                .toList();

            if (availableItems.isEmpty) {
              return const Center(child: Text('Tidak ada media baru untuk ditambahkan.'));
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: availableItems.length,
              itemBuilder: (context, index) {
                final item = availableItems[index];
                final isSelected = _selectedIds.contains(item.id);

                return MediaCard(
                  item: item,
                  isSelected: isSelected,
                  isSelectionMode: true,
                  onTap: () => _toggleSelect(item.id),
                  onLongPress: () => _toggleSelect(item.id),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
