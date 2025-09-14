import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';

enum ExerciseFilter { all, stock, custom }

class ExerciseSelectionScreen extends StatefulWidget {
  final List<Exercise> initialSelection;

  const ExerciseSelectionScreen({Key? key, required this.initialSelection}) : super(key: key);

  @override
  State<ExerciseSelectionScreen> createState() => _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends State<ExerciseSelectionScreen> {
  String _searchQuery = '';
  ExerciseFilter _filter = ExerciseFilter.all;
  late List<Exercise> _allExercises;
  late List<Exercise> _selectedExercises;

  @override
  void initState() {
    super.initState();
    _selectedExercises = List.from(widget.initialSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Exercises'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () => Navigator.pop(context, _selectedExercises),
          )
        ],
      ),
      body: FutureBuilder<List<Exercise>>(
        future: context.read<ExerciseRepository>().getAll(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          _allExercises = snapshot.data!;
          final filteredExercises = _allExercises.where((exercise) {
            final searchMatch = exercise.name.toLowerCase().contains(_searchQuery.toLowerCase());
            if (_filter == ExerciseFilter.stock) {
              return searchMatch && exercise.isPreloaded;
            } else if (_filter == ExerciseFilter.custom) {
              return searchMatch && !exercise.isPreloaded;
            }
            return searchMatch;
          }).toList();

          return Column(
            children: [
              _buildSearchBar(),
              _buildFilterChips(),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredExercises.length,
                  itemBuilder: (context, index) {
                    final exercise = filteredExercises[index];
                    final isSelected = _selectedExercises.any((e) => e.id == exercise.id);
                    return CheckboxListTile(
                      title: Text(exercise.name),
                      value: isSelected,
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedExercises.add(exercise);
                          } else {
                            _selectedExercises.removeWhere((e) => e.id == exercise.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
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
        decoration: const InputDecoration(
          labelText: 'Search...',
          prefixIcon: Icon(Icons.search),
        ),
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
}
