import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_state.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:intl/intl.dart';

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  DateTime _selectedDate = DateTime.now();
  final _notesController = TextEditingController();
  final List<Exercise> _selectedExercises = [];
  final Map<int, List<ExerciseSet>> _sets = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan Workout'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveWorkout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: Text('Date: ${DateFormat.yMMMEd().format(_selectedDate)}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showAddExerciseDialog,
              child: const Text('Add Exercise'),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _selectedExercises.length,
                itemBuilder: (context, index) {
                  final exercise = _selectedExercises[index];
                  return Column(
                    children: [
                      ListTile(
                        title: Text(exercise.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => _addSet(exercise.id!),
                        ),
                      ),
                      ..._sets[exercise.id!]!.map((set) {
                        return ListTile(
                          title: Text('Set ${set.setNumber}: ${set.weight} kg x ${set.reps} reps'),
                          subtitle: Text('Rest: ${set.restTime}s'),
                        );
                      }).toList(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  void _showAddExerciseDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return BlocBuilder<ExerciseBloc, ExerciseState>(
          builder: (context, state) {
            if (state is ExercisesLoaded) {
              return AlertDialog(
                title: const Text('Select Exercise'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: state.exercises.length,
                    itemBuilder: (context, index) {
                      final exercise = state.exercises[index];
                      return ListTile(
                        title: Text(exercise.name),
                        onTap: () {
                          setState(() {
                            _selectedExercises.add(exercise);
                            _sets[exercise.id!] = [];
                          });
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        );
      },
    );
  }

  void _addSet(int exerciseId) {
    final weightController = TextEditingController();
    final repsController = TextEditingController();
    final restController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Set'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: repsController,
                decoration: const InputDecoration(labelText: 'Reps'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: restController,
                decoration: const InputDecoration(labelText: 'Rest (s)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  final set = ExerciseSet(
                    workoutId: 0, // Will be set later
                    exerciseId: exerciseId,
                    setNumber: _sets[exerciseId]!.length + 1,
                    weight: double.parse(weightController.text),
                    reps: int.parse(repsController.text),
                    restTime: int.parse(restController.text),
                  );
                  _sets[exerciseId]!.add(set);
                });
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _saveWorkout() {
    final workout = Workout(
      date: _selectedDate,
      notes: _notesController.text,
    );
    final allSets = _sets.values.expand((sets) => sets).toList();
    context.read<WorkoutBloc>().add(AddWorkout(workout, allSets));
    Navigator.of(context).pop();
  }
}
