import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/media_metadata.dart';

enum GridType { square, masonry }

enum SortOption {
  dateDesc('Terbaru'),
  dateAsc('Terlama'),
  nameAsc('Nama A-Z'),
  nameDesc('Nama Z-A'),
  sizeDesc('Ukuran Terbesar'),
  sizeAsc('Ukuran Terkecil');

  final String label;
  const SortOption(this.label);
}

enum FilterOption {
  all('Semua Media'),
  photos('Foto Saja'),
  videos('Video Saja'),
  favorites('Favorit Saja');

  final String label;
  const FilterOption(this.label);
}

abstract class MediaEvent extends Equatable {
  const MediaEvent();

  @override
  List<Object?> get props => [];
}

class LoadMediaItemsEvent extends MediaEvent {}

class ToggleGridTypeEvent extends MediaEvent {
  final GridType gridType;
  const ToggleGridTypeEvent(this.gridType);

  @override
  List<Object?> get props => [gridType];
}

class SetSortOptionEvent extends MediaEvent {
  final SortOption sortOption;
  const SetSortOptionEvent(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class SetFilterOptionEvent extends MediaEvent {
  final FilterOption filterOption;
  const SetFilterOptionEvent(this.filterOption);

  @override
  List<Object?> get props => [filterOption];
}

class AddMediaItemEvent extends MediaEvent {
  final MediaItem item;
  final MediaMetadata metadata;
  const AddMediaItemEvent(this.item, this.metadata);

  @override
  List<Object?> get props => [item, metadata];
}

class ToggleFavoriteEvent extends MediaEvent {
  final String id;
  final bool isFavorite;
  const ToggleFavoriteEvent(this.id, this.isFavorite);

  @override
  List<Object?> get props => [id, isFavorite];
}

class SoftDeleteMediaEvent extends MediaEvent {
  final String id;
  const SoftDeleteMediaEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class RestoreMediaEvent extends MediaEvent {
  final String id;
  const RestoreMediaEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class DeletePermanentlyEvent extends MediaEvent {
  final String id;
  const DeletePermanentlyEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class BulkSoftDeleteEvent extends MediaEvent {
  final List<String> ids;
  const BulkSoftDeleteEvent(this.ids);

  @override
  List<Object?> get props => [ids];
}

class BulkFavoriteEvent extends MediaEvent {
  final List<String> ids;
  final bool isFavorite;
  const BulkFavoriteEvent(this.ids, this.isFavorite);

  @override
  List<Object?> get props => [ids, isFavorite];
}
