import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../albums/data/album_repository.dart';
import '../../../media/domain/entities/media_item.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_event.dart';
import '../../../media/presentation/bloc/media_state.dart';
import '../../../media/presentation/pages/media_detail_screen.dart';
import '../../../media/presentation/widgets/media_card.dart';
import '../../../media/presentation/widgets/upload_bottom_sheet.dart';

class PhotosScreen extends StatefulWidget {
  const PhotosScreen({super.key});

  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen> with TickerProviderStateMixin {
  final Set<String> _selectedIds = {};
  bool _isMultiSelect = false;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late AnimationController _searchAnimController;
  late Animation<double> _searchAnim;

  @override
  void initState() {
    super.initState();
    _searchAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _searchAnim = CurvedAnimation(
      parent: _searchAnimController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchAnimController.dispose();
    super.dispose();
  }

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isMultiSelect = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _isMultiSelect = false;
    });
  }

  void _openSearch() {
    setState(() => _isSearching = true);
    _searchAnimController.forward();
  }

  void _closeSearch() {
    _searchAnimController.reverse().then((_) {
      setState(() {
        _isSearching = false;
        _searchQuery = '';
        _searchController.clear();
      });
    });
  }

  Map<String, List<MediaItem>> _groupMediaByDate(List<MediaItem> items) {
    final Map<String, List<MediaItem>> groups = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final item in items) {
      final itemDate =
          DateTime(item.createdAt.year, item.createdAt.month, item.createdAt.day);
      String key;
      if (itemDate == today) {
        key = 'Today';
      } else if (itemDate == yesterday) {
        key = 'Yesterday';
      } else {
        key = DateFormat('EEE, MMM d').format(item.createdAt);
      }

      groups.putIfAbsent(key, () => []).add(item);
    }
    return groups;
  }

  void _openUploadSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const UploadBottomSheet(),
    );
  }

  void _showAddToAlbumDialog() async {
    final repo = AlbumRepository();
    final albums = await repo.getAlbums();
    if (!mounted) return;

    if (albums.isEmpty) {
      GaleriSnackbar.show(context, 'Belum ada album kustom. Buat album dulu di menu Albums.');
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambahkan ke Album'),
        content: SizedBox(
          width: double.maxFinite,
          height: 250,
          child: ListView.builder(
            itemCount: albums.length,
            itemBuilder: (listCtx, index) {
              final album = albums[index];
              return ListTile(
                leading: const Icon(Icons.photo_album_rounded),
                title: Text(album.name),
                onTap: () async {
                  final nav = Navigator.of(ctx);
                  await repo.addMediaToAlbum(album.id, _selectedIds.toList());
                  if (ctx.mounted) {
                    nav.pop();
                    _clearSelection();
                    GaleriSnackbar.success(ctx, 'Berhasil ditambahkan ke album ${album.name}');
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  List<MediaItem> _applySearchFilter(List<MediaItem> items) {
    if (_searchQuery.trim().isEmpty) return items;
    final q = _searchQuery.trim().toLowerCase();
    return items.where((item) {
      return item.fileName.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();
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
        leading: _isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _closeSearch,
              )
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset(
                  'assets/icons/app_icon.png',
                  width: 32,
                  height: 32,
                  errorBuilder: (_, _, _) => CircleAvatar(
                    backgroundColor: cs.primary,
                    child: const Text('G',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
        title: _isSearching
            ? FadeTransition(
                opacity: _searchAnim,
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: tt.bodyLarge?.copyWith(color: cs.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Cari foto atau video...',
                    hintStyle: TextStyle(color: cs.onSurfaceVariant),
                    border: InputBorder.none,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              )
            : Text(
                _isMultiSelect ? '${_selectedIds.length} terpilih' : 'Photos',
                style: tt.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
        centerTitle: !_isSearching,
        actions: [
          if (_isMultiSelect) ...[
            IconButton(
              icon: const Icon(Icons.add_to_photos_rounded),
              tooltip: 'Tambahkan ke Album',
              onPressed: _showAddToAlbumDialog,
            ),
            IconButton(
              icon: const Icon(Icons.favorite_rounded),
              tooltip: 'Favorit',
              onPressed: () {
                context.read<MediaBloc>().add(BulkFavoriteEvent(_selectedIds.toList(), true));
                _clearSelection();
                GaleriSnackbar.success(context, 'Ditambahkan ke favorit');
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_rounded),
              tooltip: 'Hapus',
              onPressed: () {
                context.read<MediaBloc>().add(BulkSoftDeleteEvent(_selectedIds.toList()));
                _clearSelection();
                GaleriSnackbar.success(context, 'Dipindahkan ke sampah');
              },
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _clearSelection,
            ),
          ] else if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: _closeSearch,
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: _openSearch,
            ),
          ]
        ],
      ),
      body: BlocBuilder<MediaBloc, MediaState>(
        builder: (context, state) {
          if (state is MediaLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MediaLoadedState) {
            final activeItems = state.processedActiveItems;
            final filteredItems = _applySearchFilter(activeItems);

            if (activeItems.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library_outlined,
                        size: 64, color: cs.primary.withValues(alpha: 0.4)),
                    const SizedBox(height: 16),
                    Text('Belum ada foto atau video',
                        style: tt.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                        'Ketuk tombol kamera di bawah untuk menambah media',
                        style: tt.bodySmall),
                  ],
                ),
              );
            }

            if (_isSearching && _searchQuery.isNotEmpty && filteredItems.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 64, color: cs.onSurfaceVariant.withValues(alpha: 0.4)),
                    const SizedBox(height: 16),
                    Text('Tidak ada hasil untuk "$_searchQuery"',
                        style: tt.titleMedium?.copyWith(color: cs.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    Text('Coba dengan nama file yang berbeda',
                        style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              );
            }

            final grouped = _groupMediaByDate(filteredItems);

            return RefreshIndicator(
              onRefresh: () async {
                context.read<MediaBloc>().add(LoadMediaItemsEvent());
              },
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 90),
                itemCount: grouped.keys.length,
                itemBuilder: (context, index) {
                  final dateKey = grouped.keys.elementAt(index);
                  final items = grouped[dateKey]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Date Header (no location label) ──
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12.0),
                        child: Text(
                          dateKey,
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      // ── Grid ──
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, itemIdx) {
                          final item = items[itemIdx];
                          final isSelected = _selectedIds.contains(item.id);

                          return MediaCard(
                            item: item,
                            isSelected: isSelected,
                            isSelectionMode: _isMultiSelect,
                            onTap: () {
                              if (_isMultiSelect) {
                                _toggleSelect(item.id);
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MediaDetailScreen(
                                      mediaItem: item,
                                      playlist: activeItems,
                                      initialIndex:
                                          activeItems.indexOf(item),
                                    ),
                                  ),
                                );
                              }
                            },
                            onLongPress: () {
                              setState(() {
                                _isMultiSelect = true;
                                _toggleSelect(item.id);
                              });
                            },
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openUploadSheet,
        backgroundColor: const Color(0xFF3D6FE8),
        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
