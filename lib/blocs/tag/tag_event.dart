import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/tag.dart';

abstract class TagEvent extends Equatable {
  const TagEvent();

  @override
  List<Object> get props => [];
}

class LoadTags extends TagEvent {}

class AddTag extends TagEvent {
  final Tag tag;

  const AddTag(this.tag);

  @override
  List<Object> get props => [tag];
}

class UpdateTag extends TagEvent {
  final Tag tag;

  const UpdateTag(this.tag);

  @override
  List<Object> get props => [tag];
}

class DeleteTag extends TagEvent {
  final Tag tag;

  const DeleteTag(this.tag);

  @override
  List<Object> get props => [tag];
}