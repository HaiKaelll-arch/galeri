import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/widgets.dart';
import '../bloc/media_bloc.dart';
import '../bloc/media_event.dart';
import '../bloc/media_state.dart';
import '../widgets/square_grid_view.dart';

class RecycleBinScreen extends StatelessWidget {
  const RecycleBinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return Scaffold(
      appBar: const GaleriAppBar(
        title: 'Tempat Sampah',
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: cs.surfaceContainerHigh,
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Item di Tempat Sampah akan tersimpan aman hingga Anda memulihkan atau menghapusnya secara permanen.',
                    style: tt.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<MediaBloc, MediaState>(
              builder: (context, state) {
                if (state is MediaLoadingState) {
                  return const GaleriLoadingGrid();
                } else if (state is MediaLoadedState) {
                  final trashed = state.trashedItems;
                  if (trashed.isEmpty) {
                    return const GaleriEmptyState(
                      icon: Icons.delete_sweep_rounded,
                      title: 'Tempat Sampah Kosong',
                      subtitle: 'Media yang Anda hapus sementara akan muncul di sini.',
                    );
                  }

                  return SquareGridView(
                    items: trashed,
                    selectedIds: const {},
                    onItemTap: (item) {
                      _showManageOptions(context, item.id, item.fileName);
                    },
                    onItemLongPress: (item) {
                      _showManageOptions(context, item.id, item.fileName);
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showManageOptions(BuildContext context, String id, String fileName) async {
    final bloc = context.read<MediaBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await GaleriBottomSheet.showActions<String>(
      context,
      title: 'Kelola: $fileName',
      actions: const [
        GaleriSheetAction(
          icon: Icons.restore_rounded,
          label: 'Pulihkan (Restore) ke Galeri',
          value: 'restore',
        ),
        GaleriSheetAction(
          icon: Icons.delete_forever_rounded,
          label: 'Hapus Permanen dari Perangkat',
          value: 'delete',
          destructive: true,
        ),
      ],
    );

    if (result == 'restore') {
      bloc.add(RestoreMediaEvent(id));
      messenger.showSnackBar(
        SnackBar(content: Text('"$fileName" berhasil dipulihkan ke galeri')),
      );
    } else if (result == 'delete' && context.mounted) {
      final confirm = await GaleriDialog.confirmDelete(
        context,
        itemName: fileName,
        permanent: true,
      );
      if (confirm == true) {
        bloc.add(DeletePermanentlyEvent(id));
        messenger.showSnackBar(
          SnackBar(content: Text('"$fileName" telah dihapus secara permanen')),
        );
      }
    }
  }
}
