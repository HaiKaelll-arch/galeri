import 'package:equatable/equatable.dart';

class Album extends Equatable {
  final String id;
  final String name;
  final String category; // 'system', 'people', 'places', 'custom'
  final String? coverPath;
  final List<String> coverPaths;
  final int count;
  final DateTime createdAt;

  const Album({
    required this.id,
    required this.name,
    this.category = 'custom',
    this.coverPath,
    this.coverPaths = const [],
    this.count = 0,
    required this.createdAt,
  });

  Album copyWith({
    String? id,
    String? name,
    String? category,
    String? coverPath,
    List<String>? coverPaths,
    int? count,
    DateTime? createdAt,
  }) {
    return Album(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      coverPath: coverPath ?? this.coverPath,
      coverPaths: coverPaths ?? this.coverPaths,
      count: count ?? this.count,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, category, coverPath, coverPaths, count, createdAt];
}
