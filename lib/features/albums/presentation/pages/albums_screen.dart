import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_state.dart';
import '../../data/album_repository.dart';
import '../../domain/entities/album.dart';
import 'album_detail_screen.dart';
import 'smart_album_detail_screen.dart';

class AlbumsScreen extends StatefulWidget {
  const AlbumsScreen({super.key});

  @override
  State<AlbumsScreen> createState() => _AlbumsScreenState();
}

class _AlbumsScreenState extends State<AlbumsScreen> with TickerProviderStateMixin {
  final AlbumRepository _albumRepo = AlbumRepository();
  List<Album> _customAlbums = [];

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late AnimationController _searchAnimController;
  late Animation<double> _searchAnim;

  @override
  void initState() {
    super.initState();
    _loadCustomAlbums();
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

  Future<void> _loadCustomAlbums() async {
    final albums = await _albumRepo.getAlbums();
    if (mounted) {
      setState(() => _customAlbums = albums);
    }
  }

  void _openSearch() {
    setState(() => _isSearching = true);
    _searchAnimController.forward();
  }

  void _closeSearch() {
    _searchAnimController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchQuery = '';
          _searchController.clear();
        });
      }
    });
  }

  void _showCreateAlbumDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Album Baru'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nama Album',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                final nav = Navigator.of(ctx);
                await _albumRepo.createAlbum(controller.text.trim());
                if (mounted) {
                  nav.pop();
                  _loadCustomAlbums();
                }
              }
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAlbumDialog(Album album) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Album'),
        content: Text('Apakah Anda yakin ingin menghapus album "${album.name}"? File di dalamnya tidak akan terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              final nav = Navigator.of(ctx);
              await _albumRepo.deleteAlbum(album.id);
              if (mounted) {
                nav.pop();
                _loadCustomAlbums();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Album berhasil dihapus')),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _navigateToAlbum(Album album) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AlbumDetailScreen(album: album),
      ),
    ).then((_) => _loadCustomAlbums());
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    final filteredAlbums = _searchQuery.isEmpty
        ? _customAlbums
        : _customAlbums
            .where((a) => a.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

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
                    child: const Text('G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                    hintText: 'Cari album...',
                    hintStyle: TextStyle(color: cs.onSurfaceVariant),
                    border: InputBorder.none,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              )
            : Text(
                'Albums',
                style: tt.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
        centerTitle: !_isSearching,
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: _closeSearch,
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: _openSearch,
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28),
              onPressed: _showCreateAlbumDialog,
            ),
          ]
        ],
      ),
      body: BlocBuilder<MediaBloc, MediaState>(
        builder: (context, state) {
          int favCount = 0;
          String? favCover;
          String? recentCover;

          if (state is MediaLoadedState) {
            final activeItems = state.processedActiveItems;
            final favs = activeItems.where((e) => e.isFavorite).toList();
            favCount = favs.length;
            if (favs.isNotEmpty) favCover = favs.first.filePath;
            if (activeItems.isNotEmpty) recentCover = activeItems.first.filePath;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_isSearching) ...[
                  // Top System Albums Row (Favorites & Recent)
                  Row(
                    children: [
                      Expanded(
                        child: _buildSystemAlbumCard(
                          title: 'Favorites',
                          subtitle: '$favCount photos',
                          icon: Icons.favorite_rounded,
                          imagePath: favCover,
                          color: Colors.green.shade700,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SmartAlbumDetailScreen(
                                  title: 'Favorites',
                                  filter: (item) => item.isFavorite,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSystemAlbumCard(
                          title: 'Recent',
                          subtitle: 'Added today',
                          icon: Icons.access_time_rounded,
                          imagePath: recentCover,
                          color: Colors.grey.shade800,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SmartAlbumDetailScreen(
                                  title: 'Recent',
                                  filter: (item) {
                                    final now = DateTime.now();
                                    final itemDate = DateTime(item.createdAt.year, item.createdAt.month, item.createdAt.day);
                                    final today = DateTime(now.year, now.month, now.day);
                                    return itemDate.isAtSameMomentAs(today);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // My Albums Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Albums',
                      style: tt.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      onPressed: _showCreateAlbumDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (filteredAlbums.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        _isSearching ? 'Tidak ditemukan album' : 'Belum ada album kustom',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  // Grid of Albums
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: filteredAlbums.length,
                    itemBuilder: (context, index) {
                      final album = filteredAlbums[index];
                      return _buildAlbumCard(
                        title: album.name,
                        subtitle: '${album.count} photos',
                        coverPaths: album.coverPaths,
                        onTap: () => _navigateToAlbum(album),
                        onLongPress: () => _showDeleteAlbumDialog(album),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSystemAlbumCard({
    required String title,
    required String subtitle,
    required IconData icon,
    String? imagePath,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: imagePath != null
              ? DecorationImage(
                  image: FileImage(File(imagePath)),
                  fit: BoxFit.cover,
                )
              : null,
          color: imagePath == null ? color : null,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlbumCard({
    required String title,
    required String subtitle,
    required List<String> coverPaths,
    required VoidCallback onTap,
    required VoidCallback onLongPress,
  }) {
    Widget coverWidget;

    if (coverPaths.isEmpty) {
      coverWidget = Container(
        color: Colors.grey.shade300,
        child: const Center(
          child: Icon(Icons.photo_album_outlined, size: 40, color: Colors.grey),
        ),
      );
    } else if (coverPaths.length == 1) {
      coverWidget = Image.file(
        File(coverPaths[0]),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (coverPaths.length == 2) {
      coverWidget = Row(
        children: [
          Expanded(child: Image.file(File(coverPaths[0]), fit: BoxFit.cover, height: double.infinity)),
          const SizedBox(width: 2),
          Expanded(child: Image.file(File(coverPaths[1]), fit: BoxFit.cover, height: double.infinity)),
        ],
      );
    } else if (coverPaths.length == 3) {
      coverWidget = Row(
        children: [
          Expanded(child: Image.file(File(coverPaths[0]), fit: BoxFit.cover, height: double.infinity)),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [
                Expanded(child: Image.file(File(coverPaths[1]), fit: BoxFit.cover, width: double.infinity)),
                const SizedBox(height: 2),
                Expanded(child: Image.file(File(coverPaths[2]), fit: BoxFit.cover, width: double.infinity)),
              ],
            ),
          ),
        ],
      );
    } else {
      // 4 or more
      coverWidget = Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: Image.file(File(coverPaths[0]), fit: BoxFit.cover, height: double.infinity)),
                const SizedBox(width: 2),
                Expanded(child: Image.file(File(coverPaths[1]), fit: BoxFit.cover, height: double.infinity)),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Row(
              children: [
                Expanded(child: Image.file(File(coverPaths[2]), fit: BoxFit.cover, height: double.infinity)),
                const SizedBox(width: 2),
                Expanded(child: Image.file(File(coverPaths[3]), fit: BoxFit.cover, height: double.infinity)),
              ],
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.grey.shade300,
              ),
              clipBehavior: Clip.antiAlias,
              child: coverWidget,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
