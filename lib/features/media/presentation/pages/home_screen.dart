import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/media_item.dart';
import '../bloc/media_bloc.dart';
import '../bloc/media_event.dart';
import '../bloc/media_state.dart';
import '../widgets/masonry_grid_view.dart';
import '../widgets/square_grid_view.dart';
import '../widgets/upload_bottom_sheet.dart';
import 'media_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Set<String> _selectedIds = {};

  void _toggleSelection(String id) {
    HapticHelper.selectionClick();
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() => _selectedIds.clear());
  }

  void _openDetail(List<MediaItem> items, int index) {
    if (_selectedIds.isNotEmpty) {
      _toggleSelection(items[index].id);
      return;
    }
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

  void _showUploadSheet() {
    GaleriBottomSheet.show(
      context,
      child: const UploadBottomSheet(),
    );
  }

  void _showSortDialog(SortOption currentSort) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Urutkan Berdasarkan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: SortOption.values
              .map(
                (opt) => ListTile(
                  title: Text(opt.label),
                  trailing: opt == currentSort
                      ? Icon(Icons.check_circle_rounded,
                          color: Theme.of(context).colorScheme.primary)
                      : null,
                  onTap: () {
                    context.read<MediaBloc>().add(SetSortOptionEvent(opt));
                    Navigator.pop(ctx);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;

    return Scaffold(
      appBar: _selectedIds.isNotEmpty
          ? GaleriSelectionAppBar(
              selectedCount: _selectedIds.length,
              onClose: _clearSelection,
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_rounded),
                  tooltip: 'Bagikan',
                  onPressed: () {
                    final blocState = context.read<MediaBloc>().state;
                    if (blocState is MediaLoadedState) {
                      final paths = blocState.activeItems
                          .where((i) => _selectedIds.contains(i.id))
                          .map((i) => XFile(i.filePath))
                          .toList();
                      if (paths.isNotEmpty) {
                        // ignore: deprecated_member_use
                        Share.shareXFiles(paths);
                      }
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.favorite_rounded),
                  tooltip: 'Tambah ke Favorit',
                  onPressed: () {
                    context.read<MediaBloc>().add(
                          BulkFavoriteEvent(
                            _selectedIds.toList(),
                            true,
                          ),
                        );
                    GaleriSnackbar.success(
                      context,
                      '${_selectedIds.length} media ditambahkan ke favorit',
                    );
                    _clearSelection();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_rounded),
                  tooltip: 'Hapus ke Sampah',
                  onPressed: () {
                    final count = _selectedIds.length;
                    context.read<MediaBloc>().add(
                          BulkSoftDeleteEvent(_selectedIds.toList()),
                        );
                    GaleriSnackbar.undo(
                      context,
                      '$count media dipindahkan ke sampah',
                      () {
                        context.read<MediaBloc>().add(LoadMediaItemsEvent());
                      },
                    );
                    _clearSelection();
                  },
                ),
              ],
            )
          : GaleriAppBar(
              title: 'Galeri Media Premium',
              actions: [
                BlocBuilder<MediaBloc, MediaState>(
                  builder: (context, state) {
                    final gridType = (state is MediaLoadedState)
                        ? state.gridType
                        : GridType.square;
                    final sortOpt = (state is MediaLoadedState)
                        ? state.sortOption
                        : SortOption.dateDesc;
                    final filterOpt = (state is MediaLoadedState)
                        ? state.filterOption
                        : FilterOption.all;

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Sort Button
                        IconButton(
                          icon: const Icon(Icons.sort_rounded),
                          tooltip: 'Urutkan (${sortOpt.label})',
                          onPressed: () => _showSortDialog(sortOpt),
                        ),

                        // Filter Menu
                        PopupMenuButton<FilterOption>(
                          icon: Icon(
                            filterOpt == FilterOption.all
                                ? Icons.filter_list_rounded
                                : Icons.filter_alt_rounded,
                            color: filterOpt != FilterOption.all
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          tooltip: 'Filter Media',
                          initialValue: filterOpt,
                          onSelected: (opt) {
                            context
                                .read<MediaBloc>()
                                .add(SetFilterOptionEvent(opt));
                          },
                          itemBuilder: (ctx) => FilterOption.values
                              .map(
                                (f) => PopupMenuItem(
                                  value: f,
                                  child: Text(f.label),
                                ),
                              )
                              .toList(),
                        ),

                        // Toggle Grid Type Button
                        IconButton(
                          icon: Icon(
                            gridType == GridType.square
                                ? Icons.dashboard_outlined
                                : Icons.grid_view_rounded,
                          ),
                          tooltip: gridType == GridType.square
                              ? 'Ubah ke Masonry Grid'
                              : 'Ubah ke Square Grid',
                          onPressed: () {
                            HapticHelper.mediumImpact();
                            final newType = gridType == GridType.square
                                ? GridType.masonry
                                : GridType.square;
                            context
                                .read<MediaBloc>()
                                .add(ToggleGridTypeEvent(newType));
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
      body: BlocBuilder<MediaBloc, MediaState>(
        builder: (context, state) {
          if (state is MediaLoadingState) {
            return const GaleriLoadingGrid();
          } else if (state is MediaErrorState) {
            return GaleriErrorState(
              message: state.message,
              onRetry: () =>
                  context.read<MediaBloc>().add(LoadMediaItemsEvent()),
            );
          } else if (state is MediaLoadedState) {
            final items = state.processedActiveItems;

            if (items.isEmpty) {
              return GaleriEmptyState(
                icon: Icons.photo_library_outlined,
                title: 'Belum Ada Media',
                subtitle: state.filterOption != FilterOption.all
                    ? 'Tidak ada media dengan filter "${state.filterOption.label}"'
                    : 'Tambahkan foto & video pertama Anda dengan menekan tombol di bawah.',
                actionLabel: 'Tambah Media',
                onAction: _showUploadSheet,
              );
            }

            return Column(
              children: [
                // Active Filter Chip Bar (if filter active)
                if (state.filterOption != FilterOption.all)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: cs.surfaceContainerLow,
                    child: Row(
                      children: [
                        Text(
                          'Filter Aktif: ${state.filterOption.label}',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            context.read<MediaBloc>().add(
                                  const SetFilterOptionEvent(FilterOption.all),
                                );
                          },
                          child: Text(
                            'Reset Filter',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: cs.error),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<MediaBloc>().add(LoadMediaItemsEvent());
                    },
                    child: state.gridType == GridType.square
                        ? SquareGridView(
                            items: items,
                            selectedIds: _selectedIds,
                            onItemTap: (item) {
                              final idx = items.indexOf(item);
                              _openDetail(items, idx);
                            },
                            onItemLongPress: (item) {
                              _toggleSelection(item.id);
                            },
                          )
                        : MasonryGridViewWidget(
                            items: items,
                            selectedIds: _selectedIds,
                            onItemTap: (item) {
                              final idx = items.indexOf(item);
                              _openDetail(items, idx);
                            },
                            onItemLongPress: (item) {
                              _toggleSelection(item.id);
                            },
                          ),
                  ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: _selectedIds.isEmpty
          ? GaleriFAB(
              onPressed: _showUploadSheet,
              label: 'Tambah Media',
            )
          : null,
    );
  }
}
