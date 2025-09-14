import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/blocs/workout_details/workout_details_bloc.dart';
import 'package:ironlog/blocs/workout_details/workout_details_event.dart';
import 'package:ironlog/blocs/workout_details/workout_details_state.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:intl/intl.dart';

class WorkoutDetailsScreen extends StatefulWidget {
  final Workout workout;

  const WorkoutDetailsScreen({Key? key, required this.workout}) : super(key: key);

  @override
  State<WorkoutDetailsScreen> createState() => _WorkoutDetailsScreenState();
}

class _WorkoutDetailsScreenState extends State<WorkoutDetailsScreen> {
  late Workout _currentWorkout;

  @override
  void initState() {
    super.initState();
    _currentWorkout = widget.workout;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WorkoutDetailsBloc(
        workoutRepository: context.read(),
        exerciseRepository: context.read<ExerciseRepository>(),
      )..add(LoadWorkoutDetails(_currentWorkout.id!)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(DateFormat.yMMMd().format(_currentWorkout.date)),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditWorkoutDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteConfirmationDialog(context),
            ),
          ],
        ),
        body: BlocBuilder<WorkoutDetailsBloc, WorkoutDetailsState>(
          builder: (context, state) {
            if (state is WorkoutDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is WorkoutDetailsLoaded) {
              final exercises = state.exercises;
              final setsByExercise = <int, List<ExerciseSet>>{};
              for (var set in state.sets) {
                setsByExercise.putIfAbsent(set.exerciseId, () => []).add(set);
              }

              return ListView.builder(
                itemCount: setsByExercise.length,
                itemBuilder: (context, index) {
                  final exerciseId = setsByExercise.keys.elementAt(index);
                  final exerciseSets = setsByExercise[exerciseId]!;
                  final exerciseName = exercises[exerciseId]?.name ?? '[Deleted Exercise]';

                  return Card(
                    margin: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            exerciseName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        ...exerciseSets.map((set) {
                          return Dismissible(
                            key: Key(set.id.toString()),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) {
                              context.read<WorkoutDetailsBloc>().add(DeleteSet(set));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Set ${set.setNumber} deleted')),
                              );
                            },
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            child: ListTile(
                              title: Text('Set ${set.setNumber}'),
                              subtitle: Text('Weight: ${set.weight}, Reps: ${set.reps}, Rest: ${set.restTime}s'),
                              onTap: () => _showEditSetDialog(context, set),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              );
            }
            if (state is WorkoutDetailsError) {
              return Center(child: Text(state.message));
            }
            return const Center(child: Text('Something went wrong.'));
          },
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Workout'),
          content: const Text('Are you sure you want to delete this workout? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<WorkoutBloc>().add(DeleteWorkout(_currentWorkout));
                Navigator.pop(dialogContext); // Close the dialog
                Navigator.pop(context); // Go back to the workout list
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showEditWorkoutDialog(BuildContext context) {
    final notesController = TextEditingController(text: _currentWorkout.notes);
    DateTime selectedDate = _currentWorkout.date;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Workout'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: notesController,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Date: ${DateFormat.yMMMd().format(selectedDate)}'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2101),
                          );
                          if (picked != null && picked != selectedDate) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final updatedWorkout = _currentWorkout.copyWith(
                  notes: notesController.text,
                  date: selectedDate,
                );
                // Use the root context to find the WorkoutBloc
                context.read<WorkoutBloc>().add(UpdateWorkout(updatedWorkout, []));
                setState(() {
                  _currentWorkout = updatedWorkout;
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showEditSetDialog(BuildContext context, ExerciseSet set) {
    final weightController = TextEditingController(text: set.weight.toString());
    final repsController = TextEditingController(text: set.reps.toString());
    final restController = TextEditingController(text: set.restTime.toString());

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Set'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                decoration: const InputDecoration(labelText: 'Weight'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: repsController,
                decoration: const InputDecoration(labelText: 'Reps'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: restController,
                decoration: const InputDecoration(labelText: 'Rest (seconds)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final updatedSet = set.copyWith(
                  weight: double.tryParse(weightController.text) ?? set.weight,
                  reps: int.tryParse(repsController.text) ?? set.reps,
                  restTime: int.tryParse(restController.text) ?? set.restTime,
                );
                context.read<WorkoutDetailsBloc>().add(UpdateSet(updatedSet));
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
