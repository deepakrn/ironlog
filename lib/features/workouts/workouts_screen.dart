import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/blocs/workout/workout_state.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:ironlog/features/workouts/edit_workout_screen.dart';
import 'package:ironlog/features/workouts/start_workout_screen.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';
import 'package:ironlog/utils/csv_exporter.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _exportWorkouts(context),
            tooltip: 'Export Workouts',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.6),
              BlendMode.dstATop,
            ),
          ),
        ),
        child: BlocBuilder<WorkoutBloc, WorkoutState>(
          builder: (context, state) {
            if (state is WorkoutLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is WorkoutLoaded) {
              return ListView.builder(
                itemCount: state.workouts.length,
                itemBuilder: (context, index) {
                  final workout = state.workouts[index];
                  return Dismissible(
                    key: Key(workout.id.toString()),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (direction) async {
                      return await _showDeleteConfirmationDialog(context, workout);
                    },
                    onDismissed: (direction) {
                      context.read<WorkoutBloc>().add(DeleteWorkout(workout));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Workout on ${DateFormat.yMMMd().format(workout.date)} deleted'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                    child: Card(
                      color: Colors.white.withOpacity(0.8),
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: ListTile(
                        title: Text(DateFormat.yMMMd().format(workout.date)),
                        subtitle: Text(workout.notes ?? ''),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditWorkoutScreen(workout: workout),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }
            if (state is WorkoutError) {
              return Center(child: Text(state.message, style: const TextStyle(color: Colors.white)));
            }
            return const Center(child: Text('Something went wrong.', style: TextStyle(color: Colors.white)));
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StartWorkoutScreen()),
        ),
        child: const Icon(Icons.add_circle_outline),
      ),
    );
  }

  void _exportWorkouts(BuildContext context) async {
    final exporter = CsvExporter(
      exerciseRepository: context.read<ExerciseRepository>(),
      workoutRepository: context.read<WorkoutRepository>(),
    );
    final csv = await exporter.generateWorkoutsCsv();
    final bytes = Uint8List.fromList(csv.codeUnits);

    await FileSaver.instance.saveFile(
      name: 'ironlog_workouts_export',
      bytes: bytes,
      ext: 'csv',
      mimeType: MimeType.csv,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Workouts exported successfully!')),
    );
  }

  Future<bool?> _showDeleteConfirmationDialog(BuildContext context, Workout workout) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Workout'),
          content: const Text('Are you sure you want to delete this logged workout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
