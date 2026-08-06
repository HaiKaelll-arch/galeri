import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/media_item.dart';
import '../bloc/media_bloc.dart';
import '../widgets/square_grid_view.dart';
import 'media_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  List<MediaItem> _searchResults = [];
  bool _isSearching = false;

  Future<void> _performSearch(String query) async {
    final trimmed = query.trim();
    setState(() {
      _query = trimmed;
    });

    if (trimmed.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final repository = context.read<MediaBloc>().repository;
      final results = await repository.searchMedia(trimmed);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  void _applyCategory(String label) {
    _searchController.text = label;
    _performSearch(label);
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: GaleriSearchBar(
              controller: _searchController,
              hintText: 'Cari foto, lokasi (Bandung, Jakarta), kamera...',
              onChanged: _performSearch,
            ),
          ),
        ),
      ),
      body: _isSearching
          ? const GaleriLoadingGrid()
          : _query.isNotEmpty
              ? (_searchResults.isEmpty
                  ? GaleriEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Hasil Tidak Ditemukan',
                      subtitle: 'Tidak ada media yang cocok dengan "$_query" di database SQLite.',
                    )
                  : SquareGridView(
                      items: _searchResults,
                      selectedIds: const {},
                      onItemTap: (item) {
                        final idx = _searchResults.indexOf(item);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MediaDetailScreen(
                              items: _searchResults,
                              initialIndex: idx,
                            ),
                          ),
                        );
                      },
                      onItemLongPress: (_) {},
                    ))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kategori & Filter Cepat',
                        style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: Icon(Icons.photo_rounded, color: cs.primary, size: 18),
                            label: const Text('Foto'),
                            onPressed: () => _applyCategory('jpg'),
                          ),
                          ActionChip(
                            avatar: Icon(Icons.videocam_rounded, color: cs.tertiary, size: 18),
                            label: const Text('Video'),
                            onPressed: () => _applyCategory('mp4'),
                          ),
                          ActionChip(
                            avatar: Icon(Icons.location_on_rounded, color: cs.secondary, size: 18),
                            label: const Text('Bandung'),
                            onPressed: () => _applyCategory('Bandung'),
                          ),
                          ActionChip(
                            avatar: Icon(Icons.camera_alt_rounded, color: cs.error, size: 18),
                            label: const Text('Samsung'),
                            onPressed: () => _applyCategory('Samsung'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Jelajahi Berdasarkan Lokasi',
                        style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildLocationCard(context, 'Bandung', 'Jawa Barat', Icons.location_city_rounded),
                          _buildLocationCard(context, 'Jakarta', 'DKI Jakarta', Icons.apartment_rounded),
                          _buildLocationCard(context, 'Bali', 'Indonesia', Icons.beach_access_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildLocationCard(BuildContext context, String city, String province, IconData icon) {
    final cs = context.cs;
    final tt = context.tt;

    return InkWell(
      onTap: () => _applyCategory(city),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: (MediaQuery.of(context).size.width - 52) / 2,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: cs.onPrimaryContainer, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(city, style: tt.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                  Text(province, style: tt.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
