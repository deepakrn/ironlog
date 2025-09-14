import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

enum ExerciseFilter { all, stock, custom }

class ExerciseSelectionDialog extends StatefulWidget {
  final List<Exercise> initialValue;
  final Function(List<Exercise>) onConfirm;

  const ExerciseSelectionDialog({
    Key? key,
    required this.initialValue,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<ExerciseSelectionDialog> createState() => _ExerciseSelectionDialogState();
}

class _ExerciseSelectionDialogState extends State<ExerciseSelectionDialog> {
  String _searchQuery = '';
  ExerciseFilter _filter = ExerciseFilter.all;
  late List<Exercise> _allExercises;
  late List<Exercise> _selectedExercises;

  @override
  void initState() {
    super.initState();
    _selectedExercises = List.from(widget.initialValue);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Exercise>>(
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

        return AlertDialog(
          title: const Text('Select Exercises'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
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
                const SizedBox(height: 8),
                Row(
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
                Expanded(
                  child: MultiSelectDialogField<Exercise>(
                    items: filteredExercises.map((e) => MultiSelectItem(e, e.name)).toList(),
                    initialValue: _selectedExercises,
                    listType: MultiSelectListType.LIST,
                    onConfirm: (values) {
                      _selectedExercises = values;
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                widget.onConfirm(_selectedExercises);
                Navigator.pop(context);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}
