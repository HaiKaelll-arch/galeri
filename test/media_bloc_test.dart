import 'package:flutter_test/flutter_test.dart';

import 'package:galeri_media_premiumm/features/media/domain/entities/media_item.dart';
import 'package:galeri_media_premiumm/features/media/domain/entities/media_metadata.dart';
import 'package:galeri_media_premiumm/features/media/domain/repositories/media_repository.dart';
import 'package:galeri_media_premiumm/features/media/presentation/bloc/media_bloc.dart';
import 'package:galeri_media_premiumm/features/media/presentation/bloc/media_event.dart';
import 'package:galeri_media_premiumm/features/media/presentation/bloc/media_state.dart';

class MockMediaRepository implements MediaRepository {
  final List<MediaItem> _items = [];
  final Map<String, MediaMetadata> _metadata = {};

  @override
  Future<void> addMediaItem(MediaItem item, MediaMetadata metadata) async {
    _items.add(item);
    _metadata[item.id] = metadata;
  }

  @override
  Future<void> bulkSoftDelete(List<String> ids) async {
    for (int i = 0; i < _items.length; i++) {
      if (ids.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(isTrashed: true);
      }
    }
  }

  @override
  Future<void> bulkToggleFavorite(List<String> ids, bool isFavorite) async {
    for (int i = 0; i < _items.length; i++) {
      if (ids.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(isFavorite: isFavorite);
      }
    }
  }

  @override
  Future<void> deletePermanently(String id) async {
    _items.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<MediaItem>> getActiveMediaItems() async {
    return _items.where((item) => !item.isTrashed).toList();
  }

  @override
  Future<List<MediaItem>> getFavoriteMediaItems() async {
    return _items.where((item) => !item.isTrashed && item.isFavorite).toList();
  }

  @override
  Future<MediaMetadata?> getMediaMetadata(String mediaId) async {
    return _metadata[mediaId];
  }

  @override
  Future<List<MediaItem>> getTrashedMediaItems() async {
    return _items.where((item) => item.isTrashed).toList();
  }

  @override
  Future<void> restoreMedia(String id) async {
    final idx = _items.indexWhere((item) => item.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isTrashed: false);
    }
  }

  @override
  Future<List<MediaItem>> searchMedia(String query) async {
    return _items.where((item) => item.fileName.contains(query)).toList();
  }

  @override
  Future<void> softDeleteMedia(String id) async {
    final idx = _items.indexWhere((item) => item.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isTrashed: true);
    }
  }

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final idx = _items.indexWhere((item) => item.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isFavorite: isFavorite);
    }
  }
}

void main() {
  late MockMediaRepository repository;
  late MediaBloc mediaBloc;

  setUp(() {
    repository = MockMediaRepository();
    mediaBloc = MediaBloc(repository: repository);
  });

  tearDown(() {
    mediaBloc.close();
  });

  test('Initial state is MediaInitialState', () {
    expect(mediaBloc.state, isA<MediaInitialState>());
  });

  test('LoadMediaItemsEvent emits MediaLoadedState with active items', () async {
    final now = DateTime.now();
    final testItem = MediaItem(
      id: '1',
      filePath: '/path/test.jpg',
      fileName: 'test.jpg',
      mediaType: MediaType.photo,
      mimeType: 'image/jpeg',
      fileSize: 1024,
      width: 800,
      height: 600,
      createdAt: now,
      updatedAt: now,
    );
    final testMeta = MediaMetadata(
      mediaId: '1',
      dayName: 'Senin',
      dateFormatted: '04 Agustus 2026',
      timeFormatted: '14:00:00',
    );

    await repository.addMediaItem(testItem, testMeta);

    mediaBloc.add(LoadMediaItemsEvent());

    await expectLater(
      mediaBloc.stream,
      emitsInOrder([
        isA<MediaLoadingState>(),
        isA<MediaLoadedState>().having(
          (state) => state.activeItems.length,
          'activeItems length',
          1,
        ),
      ]),
    );
  });

  test('ToggleGridTypeEvent updates gridType in MediaLoadedState', () {
    mediaBloc.emit(const MediaLoadedState(
      activeItems: [],
      favoriteItems: [],
      trashedItems: [],
      gridType: GridType.square,
    ));

    mediaBloc.add(const ToggleGridTypeEvent(GridType.masonry));

    expectLater(
      mediaBloc.stream,
      emits(
        isA<MediaLoadedState>().having(
          (state) => state.gridType,
          'gridType',
          GridType.masonry,
        ),
      ),
    );
  });
}
