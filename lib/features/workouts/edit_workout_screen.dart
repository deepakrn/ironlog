import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:intl/intl.dart';

class EditWorkoutScreen extends StatefulWidget {
  final Workout workout;

  const EditWorkoutScreen({Key? key, required this.workout}) : super(key: key);

  @override
  State<EditWorkoutScreen> createState() => _EditWorkoutScreenState();
}

class _EditWorkoutScreenState extends State<EditWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _selectedDate;
  late TextEditingController _notesController;
  List<Exercise> _selectedExercises = [];
  final Map<int, List<ExerciseSet>> _sets = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.workout.date;
    _notesController = TextEditingController(text: widget.workout.notes);
    _loadWorkoutDetails();
  }

  Future<void> _loadWorkoutDetails() async {
    final workoutRepo = context.read<WorkoutRepository>();
    final exerciseRepo = context.read<ExerciseRepository>();
    final sets = await workoutRepo.getSetsForWorkout(widget.workout.id!);
    final exerciseIds = sets.map((s) => s.exerciseId).toSet();

    for (var id in exerciseIds) {
      final exercise = await exerciseRepo.getExerciseById(id);
      if (exercise != null) {
        _selectedExercises.add(exercise);
        _sets[id] = sets.where((s) => s.exerciseId == id).toList();
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Workout'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildDatePicker(),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(labelText: 'Workout Notes'),
                    ),
                    const SizedBox(height: 16),
                    _buildExerciseSelector(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _buildExerciseList(),
                    ),
                    ElevatedButton(
                      onPressed: _updateWorkout,
                      child: const Text('Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDatePicker() {
    return Row(
      children: [
        Expanded(
          child: Text('Date: ${DateFormat.yMMMd().format(_selectedDate)}'),
        ),
        IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
            );
            if (picked != null && picked != _selectedDate) {
              setState(() {
                _selectedDate = picked;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildExerciseSelector() {
    return FutureBuilder<List<Exercise>>(
      future: context.read<ExerciseRepository>().getAll(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }
        final exercises = snapshot.data!;
        return MultiSelectDialogField<Exercise>(
          items: exercises.map((exercise) => MultiSelectItem<Exercise>(exercise, exercise.name)).toList(),
          title: const Text('Exercises'),
          buttonText: const Text('Select Exercises'),
          selectedColor: Colors.blue,
          initialValue: _selectedExercises,
          onConfirm: (values) {
            setState(() {
              _selectedExercises = values;
              for (var exercise in _selectedExercises) {
                if (!_sets.containsKey(exercise.id)) {
                  _sets[exercise.id!] = [
                    ExerciseSet(
                      workoutId: widget.workout.id!,
                      exerciseId: exercise.id!,
                      setNumber: 1,
                      weight: 0,
                      reps: 0,
                      restTime: 0,
                    )
                  ];
                }
              }
              _sets.removeWhere((key, value) => !_selectedExercises.any((ex) => ex.id == key));
            });
          },
        );
      },
    );
  }

  Widget _buildExerciseList() {
    return ListView.builder(
      itemCount: _selectedExercises.length,
      itemBuilder: (context, index) {
        final exercise = _selectedExercises[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                ..._buildSetRows(exercise),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _sets[exercise.id!]!.add(
                        ExerciseSet(
                          workoutId: widget.workout.id!,
                          exerciseId: exercise.id!,
                          setNumber: _sets[exercise.id!]!.length + 1,
                          weight: 0,
                          reps: 0,
                          restTime: 0,
                        ),
                      );
                    });
                  },
                  child: const Text('Add Set'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildSetRows(Exercise exercise) {
    return _sets[exercise.id!]!.asMap().entries.map((entry) {
      int setIndex = entry.key;
      ExerciseSet set = entry.value;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: set.weight.toString(),
                decoration: const InputDecoration(labelText: 'Weight'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _sets[exercise.id!]![setIndex] = set.copyWith(weight: double.tryParse(value) ?? 0);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                initialValue: set.reps.toString(),
                decoration: const InputDecoration(labelText: 'Reps'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _sets[exercise.id!]![setIndex] = set.copyWith(reps: int.tryParse(value) ?? 0);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                initialValue: set.restTime.toString(),
                decoration: const InputDecoration(labelText: 'Rest (s)'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _sets[exercise.id!]![setIndex] = set.copyWith(restTime: int.tryParse(value) ?? 0);
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () {
                setState(() {
                  _sets[exercise.id!]!.removeAt(setIndex);
                });
              },
            ),
          ],
        ),
      );
    }).toList();
  }

  void _updateWorkout() {
    if (_formKey.currentState!.validate()) {
      final updatedWorkout = widget.workout.copyWith(
        date: _selectedDate,
        notes: _notesController.text,
      );
      final allSets = _sets.values.expand((sets) => sets).toList();
      context.read<WorkoutBloc>().add(UpdateWorkout(updatedWorkout, allSets));
      Navigator.pop(context);
    }
  }
}
