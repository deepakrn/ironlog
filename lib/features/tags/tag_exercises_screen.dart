import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/tag.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/features/exercises/edit_exercise_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class TagExercisesScreen extends StatelessWidget {
  final Tag tag;

  const TagExercisesScreen({Key? key, required this.tag}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tag.name),
      ),
      body: FutureBuilder<List<Exercise>>(
        future: context.read<ExerciseRepository>().getExercisesByTag(tag.id!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading exercises.'));
          }
          final exercises = snapshot.data!;
          return ListView.builder(
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              return Card(
                color: Colors.white.withOpacity(0.8),
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: ListTile(
                  title: Text(exercise.name),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditExerciseScreen(exercise: exercise),
                    ),
                  ).then((_) {
                    // Refresh the list when returning from the edit screen
                    // This is a simple way to ensure the list is up-to-date
                    // A more robust solution would use a BLoC for this screen as well
                    (context as Element).reassemble();
                  }),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (exercise.videoUrl != null && exercise.videoUrl!.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.link),
                          onPressed: () => _launchURL(exercise.videoUrl!),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          context.read<ExerciseBloc>().add(DeleteExercise(exercise));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${exercise.name} deleted')),
                          );
                          // A simple way to refresh the list after deletion
                          (context as Element).reassemble();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!await launchUrl(uri, mode: LaunchMode.inAppWebView)) {
        throw 'Could not launch $url';
      }
    }
  }
}
