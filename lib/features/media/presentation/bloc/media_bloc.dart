import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/media_repository.dart';
import 'media_event.dart';
import 'media_state.dart';

class MediaBloc extends Bloc<MediaEvent, MediaState> {
  final MediaRepository repository;

  MediaBloc({required this.repository}) : super(MediaInitialState()) {
    on<LoadMediaItemsEvent>(_onLoadMediaItems);
    on<ToggleGridTypeEvent>(_onToggleGridType);
    on<SetSortOptionEvent>(_onSetSortOption);
    on<SetFilterOptionEvent>(_onSetFilterOption);
    on<AddMediaItemEvent>(_onAddMediaItem);
    on<ToggleFavoriteEvent>(_onToggleFavorite);
    on<SoftDeleteMediaEvent>(_onSoftDeleteMedia);
    on<RestoreMediaEvent>(_onRestoreMedia);
    on<DeletePermanentlyEvent>(_onDeletePermanently);
    on<BulkSoftDeleteEvent>(_onBulkSoftDelete);
    on<BulkFavoriteEvent>(_onBulkFavorite);
  }

  Future<void> _onLoadMediaItems(
      LoadMediaItemsEvent event, Emitter<MediaState> emit) async {
    GridType currentGrid = GridType.square;
    SortOption currentSort = SortOption.dateDesc;
    FilterOption currentFilter = FilterOption.all;

    if (state is MediaLoadedState) {
      final s = state as MediaLoadedState;
      currentGrid = s.gridType;
      currentSort = s.sortOption;
      currentFilter = s.filterOption;
    }
    emit(MediaLoadingState());
    try {
      final active = await repository.getActiveMediaItems();
      final favorites = await repository.getFavoriteMediaItems();
      final trashed = await repository.getTrashedMediaItems();

      emit(MediaLoadedState(
        activeItems: active,
        favoriteItems: favorites,
        trashedItems: trashed,
        gridType: currentGrid,
        sortOption: currentSort,
        filterOption: currentFilter,
      ));
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  void _onToggleGridType(
      ToggleGridTypeEvent event, Emitter<MediaState> emit) {
    if (state is MediaLoadedState) {
      final current = state as MediaLoadedState;
      emit(current.copyWith(gridType: event.gridType));
    }
  }

  void _onSetSortOption(
      SetSortOptionEvent event, Emitter<MediaState> emit) {
    if (state is MediaLoadedState) {
      final current = state as MediaLoadedState;
      emit(current.copyWith(sortOption: event.sortOption));
    }
  }

  void _onSetFilterOption(
      SetFilterOptionEvent event, Emitter<MediaState> emit) {
    if (state is MediaLoadedState) {
      final current = state as MediaLoadedState;
      emit(current.copyWith(filterOption: event.filterOption));
    }
  }

  Future<void> _onAddMediaItem(
      AddMediaItemEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.addMediaItem(event.item, event.metadata);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  Future<void> _onToggleFavorite(
      ToggleFavoriteEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.toggleFavorite(event.id, event.isFavorite);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  Future<void> _onSoftDeleteMedia(
      SoftDeleteMediaEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.softDeleteMedia(event.id);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  Future<void> _onRestoreMedia(
      RestoreMediaEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.restoreMedia(event.id);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  Future<void> _onDeletePermanently(
      DeletePermanentlyEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.deletePermanently(event.id);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  Future<void> _onBulkSoftDelete(
      BulkSoftDeleteEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.bulkSoftDelete(event.ids);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }

  Future<void> _onBulkFavorite(
      BulkFavoriteEvent event, Emitter<MediaState> emit) async {
    try {
      await repository.bulkToggleFavorite(event.ids, event.isFavorite);
      add(LoadMediaItemsEvent());
    } catch (e) {
      emit(MediaErrorState(e.toString()));
    }
  }
}
