import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:ironlog/features/widgets/exercise_selection_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({Key? key}) : super(key: key);

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  List<Exercise> _selectedExercises = [];
  final Map<int, List<ExerciseSet>> _sets = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Workout'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Workout Notes'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _showExerciseSelectionDialog,
                icon: const Icon(Icons.add),
                label: const Text('Select Exercises'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildExerciseList(),
              ),
              ElevatedButton(
                onPressed: _saveWorkout,
                child: const Text('Save Workout'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExerciseSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return ExerciseSelectionDialog(
          initialValue: _selectedExercises,
          onConfirm: (values) {
            setState(() {
              _selectedExercises = values;
              for (var exercise in _selectedExercises) {
                if (!_sets.containsKey(exercise.id)) {
                  _sets[exercise.id!] = [
                    ExerciseSet(
                      workoutId: 0, // placeholder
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(exercise.name, style: Theme.of(context).textTheme.titleLarge)),
                    if (exercise.videoUrl != null && exercise.videoUrl!.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.link, color: Colors.blue),
                        onPressed: () => _launchURL(exercise.videoUrl!),
                        tooltip: 'Watch Video',
                      ),
                  ],
                ),
                if (exercise.tags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Wrap(
                      spacing: 6.0,
                      runSpacing: 6.0,
                      children: exercise.tags
                          .map((tag) => Chip(
                                label: Text(tag.name),
                                padding: const EdgeInsets.all(2.0),
                              ))
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 8),
                ..._buildSetRows(exercise),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _sets[exercise.id!]!.add(
                        ExerciseSet(
                          workoutId: 0,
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

  void _saveWorkout() {
    if (_formKey.currentState!.validate()) {
      final workout = Workout(
        date: DateTime.now(),
        notes: _notesController.text,
      );
      final allSets = _sets.values.expand((sets) => sets).toList();
      context.read<WorkoutBloc>().add(AddWorkout(workout, allSets));
      Navigator.pop(context);
    }
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}
