import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/widgets/widgets.dart';
import '../bloc/media_bloc.dart';
import '../bloc/media_state.dart';
import '../widgets/square_grid_view.dart';
import 'media_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GaleriAppBar(
        title: 'Koleksi Favorit',
      ),
      body: BlocBuilder<MediaBloc, MediaState>(
        builder: (context, state) {
          if (state is MediaLoadingState) {
            return const GaleriLoadingGrid();
          } else if (state is MediaErrorState) {
            return GaleriErrorState(message: state.message);
          } else if (state is MediaLoadedState) {
            final favorites = state.favoriteItems;
            if (favorites.isEmpty) {
              return const GaleriEmptyState(
                icon: Icons.favorite_rounded,
                title: 'Belum Ada Media Favorit',
                subtitle: 'Tandai ikon hati pada foto atau video untuk menampilkannya di sini.',
              );
            }

            return SquareGridView(
              items: favorites,
              selectedIds: const {},
              onItemTap: (item) {
                final idx = favorites.indexOf(item);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MediaDetailScreen(
                      mediaItem: item,
                      playlist: favorites,
                      initialIndex: idx,
                    ),
                  ),
                );
              },
              onItemLongPress: (_) {},
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
