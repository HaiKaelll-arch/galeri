import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, String>> _people = [
    {'name': 'Elena', 'url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200'},
    {'name': 'Dad', 'url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200'},
    {'name': 'Buster', 'url': 'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=200'},
    {'name': 'Leo', 'url': 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200'},
  ];

  final List<Map<String, String>> _places = [
    {'name': 'Beach', 'url': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400'},
    {'name': 'Mountains', 'url': 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=400'},
    {'name': 'City', 'url': 'https://images.unsplash.com/photo-1519501025264-65ba15a82390?w=400'},
    {'name': 'Forest', 'url': 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=400'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        leading: Padding(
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
        title: Text(
          'Search',
          style: tt.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rounded Search Pill Input
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  setState(() {
                    _searchQuery = query;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search your memories',
                  hintStyle: TextStyle(color: cs.onSurfaceVariant),
                  prefixIcon: Icon(Icons.search_rounded, color: cs.onSurfaceVariant),
                  border: InputBorder.none,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Search Results or Categories
            BlocBuilder<MediaBloc, MediaState>(
              builder: (context, state) {
                if (state is MediaLoadedState && _searchQuery.isNotEmpty) {
                  final results = state.processedActiveItems.where(
                    (item) => item.fileName.toLowerCase().contains(_searchQuery.toLowerCase()),
                  ).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hasil Pencarian (${results.length})',
                        style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (results.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text('Tidak ada media yang cocok dengan pencarian.')),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: results.length,
                          itemBuilder: (ctx, idx) {
                            final item = results[idx];
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                io.File(item.filePath),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(color: Colors.grey.shade300),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                }

                // Default Mockup View: People & Pets, Places, Things
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // People & Pets Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'People & Pets',
                          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _people.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 16),
                        itemBuilder: (ctx, idx) {
                          final person = _people[idx];
                          return Column(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundImage: NetworkImage(person['url']!),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                person['name']!,
                                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Places Section
                    Text(
                      'Places',
                      style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.5,
                      ),
                      itemCount: _places.length,
                      itemBuilder: (ctx, idx) {
                        final place = _places[idx];
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            image: DecorationImage(
                              image: NetworkImage(place['url']!),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            alignment: Alignment.bottomLeft,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
                              ),
                            ),
                            child: Text(
                              place['name']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Things Section
                    Text(
                      'Things',
                      style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildCategoryChip('Documents', Icons.description_outlined),
                        _buildCategoryChip('Screenshots', Icons.stay_current_portrait_outlined),
                        _buildCategoryChip('Videos', Icons.videocam_outlined),
                        _buildCategoryChip('Food & Drinks', Icons.restaurant_outlined),
                        _buildCategoryChip('Travel', Icons.flight_takeoff_outlined),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF3D6FE8),
        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData icon) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}
