import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';
import 'media_event.dart';

abstract class MediaState extends Equatable {
  const MediaState();

  @override
  List<Object?> get props => [];
}

class MediaInitialState extends MediaState {}

class MediaLoadingState extends MediaState {}

class MediaLoadedState extends MediaState {
  final List<MediaItem> activeItems;
  final List<MediaItem> favoriteItems;
  final List<MediaItem> trashedItems;
  final GridType gridType;
  final SortOption sortOption;
  final FilterOption filterOption;

  const MediaLoadedState({
    required this.activeItems,
    required this.favoriteItems,
    required this.trashedItems,
    this.gridType = GridType.square,
    this.sortOption = SortOption.dateDesc,
    this.filterOption = FilterOption.all,
  });

  /// Filtered and sorted active media list
  List<MediaItem> get processedActiveItems {
    var items = List<MediaItem>.from(activeItems);

    // Apply Filter
    switch (filterOption) {
      case FilterOption.photos:
        items = items.where((i) => i.mediaType == MediaType.photo).toList();
        break;
      case FilterOption.videos:
        items = items.where((i) => i.mediaType == MediaType.video).toList();
        break;
      case FilterOption.favorites:
        items = items.where((i) => i.isFavorite).toList();
        break;
      case FilterOption.all:
        break;
    }

    // Apply Sort
    switch (sortOption) {
      case SortOption.dateDesc:
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case SortOption.dateAsc:
        items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case SortOption.nameAsc:
        items.sort((a, b) => a.fileName.toLowerCase().compareTo(b.fileName.toLowerCase()));
        break;
      case SortOption.nameDesc:
        items.sort((a, b) => b.fileName.toLowerCase().compareTo(a.fileName.toLowerCase()));
        break;
      case SortOption.sizeDesc:
        items.sort((a, b) => b.fileSize.compareTo(a.fileSize));
        break;
      case SortOption.sizeAsc:
        items.sort((a, b) => a.fileSize.compareTo(b.fileSize));
        break;
    }

    return items;
  }

  MediaLoadedState copyWith({
    List<MediaItem>? activeItems,
    List<MediaItem>? favoriteItems,
    List<MediaItem>? trashedItems,
    GridType? gridType,
    SortOption? sortOption,
    FilterOption? filterOption,
  }) {
    return MediaLoadedState(
      activeItems: activeItems ?? this.activeItems,
      favoriteItems: favoriteItems ?? this.favoriteItems,
      trashedItems: trashedItems ?? this.trashedItems,
      gridType: gridType ?? this.gridType,
      sortOption: sortOption ?? this.sortOption,
      filterOption: filterOption ?? this.filterOption,
    );
  }

  @override
  List<Object?> get props => [
        activeItems,
        favoriteItems,
        trashedItems,
        gridType,
        sortOption,
        filterOption,
      ];
}

class MediaErrorState extends MediaState {
  final String message;
  const MediaErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
