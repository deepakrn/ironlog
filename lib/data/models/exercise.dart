import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/tag.dart';

class Exercise extends Equatable {
  final int? id;
  final String name;
  final String? videoUrl;
  final List<Tag> tags;
  final bool isPreloaded;

  const Exercise({
    this.id,
    required this.name,
    this.videoUrl,
    this.tags = const [],
    this.isPreloaded = false,
  });

  Exercise copyWith({
    int? id,
    String? name,
    String? videoUrl,
    List<Tag>? tags,
    bool? isPreloaded,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      videoUrl: videoUrl ?? this.videoUrl,
      tags: tags ?? this.tags,
      isPreloaded: isPreloaded ?? this.isPreloaded,
    );
  }

  @override
  List<Object?> get props => [id, name, videoUrl, tags, isPreloaded];

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as int,
      name: map['name'] as String,
      videoUrl: map['videoUrl'] as String?,
      tags: [], // Tags are loaded separately
      isPreloaded: map['is_preloaded'] == 1,
    );
  }
}