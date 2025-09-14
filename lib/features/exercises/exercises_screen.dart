import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_event.dart';
import 'package:ironlog/blocs/exercise/exercise_state.dart';
import 'package:ironlog/features/exercises/add_exercise_screen.dart';
import 'package:ironlog/features/exercises/edit_exercise_screen.dart';
import 'package:url_launcher/url_launcher.dart';

enum ExerciseFilter { all, stock, custom }

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({Key? key}) : super(key: key);

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String _searchQuery = '';
  ExerciseFilter _filter = ExerciseFilter.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercises'),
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
        child: Column(
          children: [
            _buildSearchBar(),
            _buildFilterChips(),
            _buildExerciseList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExerciseScreen()),
        ),
        child: const Icon(Icons.fitness_center),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search Exercises...',
          hintStyle: TextStyle(color: Colors.white70),
          prefixIcon: Icon(Icons.search, color: Colors.white70),
          filled: true,
          fillColor: Colors.black.withOpacity(0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide.none,
          ),
        ),
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FilterChip(
            label: const Text('All'),
            selected: _filter == ExerciseFilter.all,
            onSelected: (selected) {
              setState(() {
                _filter = ExerciseFilter.all;
              });
            },
          ),
          FilterChip(
            label: const Text('Stock'),
            selected: _filter == ExerciseFilter.stock,
            onSelected: (selected) {
              setState(() {
                _filter = ExerciseFilter.stock;
              });
            },
          ),
          FilterChip(
            label: const Text('Custom'),
            selected: _filter == ExerciseFilter.custom,
            onSelected: (selected) {
              setState(() {
                _filter = ExerciseFilter.custom;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList() {
    return Expanded(
      child: BlocBuilder<ExerciseBloc, ExerciseState>(
        builder: (context, state) {
          if (state is ExerciseLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ExerciseLoaded) {
            final filteredExercises = state.exercises.where((exercise) {
              final searchMatch = exercise.name.toLowerCase().contains(_searchQuery.toLowerCase());
              if (_filter == ExerciseFilter.stock) {
                return searchMatch && exercise.isPreloaded;
              } else if (_filter == ExerciseFilter.custom) {
                return searchMatch && !exercise.isPreloaded;
              }
              return searchMatch;
            }).toList();

            return ListView.builder(
              itemCount: filteredExercises.length,
              itemBuilder: (context, index) {
                final exercise = filteredExercises[index];
                return Card(
                  color: Colors.white.withOpacity(0.8),
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(child: Text(exercise.name)),
                        if (exercise.isPreloaded)
                          const Chip(
                            label: Text('Stock'),
                            backgroundColor: Colors.blueGrey,
                            labelStyle: TextStyle(color: Colors.white),
                            padding: EdgeInsets.all(2.0),
                          ),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditExerciseScreen(exercise: exercise),
                      ),
                    ),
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
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          if (state is ExerciseError) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.white)));
          }
          return const Center(child: Text('Something went wrong.', style: TextStyle(color: Colors.white)));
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
