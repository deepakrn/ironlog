import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_event.dart';
import 'package:ironlog/blocs/exercise/exercise_state.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';

class ExerciseBloc extends Bloc<ExerciseEvent, ExerciseState> {
  final ExerciseRepository exerciseRepository;

  ExerciseBloc({required this.exerciseRepository}) : super(ExerciseInitial()) {
    on<LoadExercises>(_onLoadExercises);
    on<AddExercise>(_onAddExercise);
    on<DeleteExercise>(_onDeleteExercise);
    on<UpdateExercise>(_onUpdateExercise);
  }

  void _onLoadExercises(LoadExercises event, Emitter<ExerciseState> emit) async {
    emit(ExerciseLoading());
    try {
      final exercises = await exerciseRepository.getAll();
      emit(ExerciseLoaded(exercises));
    } catch (e) {
      emit(ExerciseError(e.toString()));
    }
  }

  void _onAddExercise(AddExercise event, Emitter<ExerciseState> emit) async {
    try {
      await exerciseRepository.insert(event.exercise);
      final exercises = await exerciseRepository.getAll();
      emit(ExerciseLoaded(exercises));
    } catch (e) {
      emit(ExerciseError(e.toString()));
    }
  }

  void _onDeleteExercise(DeleteExercise event, Emitter<ExerciseState> emit) async {
    try {
      await exerciseRepository.delete(event.exercise.id!);
      final exercises = await exerciseRepository.getAll();
      emit(ExerciseLoaded(exercises));
    } catch (e) {
      emit(ExerciseError(e.toString()));
    }
  }

  void _onUpdateExercise(UpdateExercise event, Emitter<ExerciseState> emit) async {
    try {
      await exerciseRepository.update(event.exercise);
      final exercises = await exerciseRepository.getAll();
      emit(ExerciseLoaded(exercises));
    } catch (e) {
      emit(ExerciseError(e.toString()));
    }
  }
}
