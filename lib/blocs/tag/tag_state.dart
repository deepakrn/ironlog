import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/tag.dart';

abstract class TagState extends Equatable {
  const TagState();

  @override
  List<Object> get props => [];
}

class TagInitial extends TagState {}

class TagLoading extends TagState {}

class TagLoaded extends TagState {
  final List<Tag> tags;

  const TagLoaded(this.tags);

  @override
  List<Object> get props => [tags];
}

class TagError extends TagState {
  final String message;

  const TagError(this.message);

  @override
  List<Object> get props => [message];
}