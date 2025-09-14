import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/tag/tag_event.dart';
import 'package:ironlog/blocs/tag/tag_state.dart';
import 'package:ironlog/data/repositories/tag_repository.dart';

class TagBloc extends Bloc<TagEvent, TagState> {
  final TagRepository tagRepository;

  TagBloc({required this.tagRepository}) : super(TagInitial()) {
    on<LoadTags>(_onLoadTags);
    on<AddTag>(_onAddTag);
    on<UpdateTag>(_onUpdateTag);
    on<DeleteTag>(_onDeleteTag);
  }

  void _onLoadTags(LoadTags event, Emitter<TagState> emit) async {
    emit(TagLoading());
    try {
      final tags = await tagRepository.getAll();
      emit(TagLoaded(tags));
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  void _onAddTag(AddTag event, Emitter<TagState> emit) async {
    try {
      await tagRepository.insert(event.tag);
      final tags = await tagRepository.getAll();
      emit(TagLoaded(tags));
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  void _onUpdateTag(UpdateTag event, Emitter<TagState> emit) async {
    try {
      await tagRepository.update(event.tag);
      final tags = await tagRepository.getAll();
      emit(TagLoaded(tags));
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  void _onDeleteTag(DeleteTag event, Emitter<TagState> emit) async {
    try {
      await tagRepository.delete(event.tag);
      final tags = await tagRepository.getAll();
      emit(TagLoaded(tags));
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }
}
