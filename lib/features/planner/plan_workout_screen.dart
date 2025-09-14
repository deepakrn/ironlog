import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/planner/planner_bloc.dart';
import 'package:ironlog/blocs/planner/planner_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/plan_exercise.dart';
import 'package:ironlog/data/models/plan_set.dart';
import 'package:ironlog/data/models/workout_plan.dart';
import 'package:ironlog/features/widgets/exercise_selection_dialog.dart';
import 'package:intl/intl.dart';

class PlanWorkoutScreen extends StatefulWidget {
  const PlanWorkoutScreen({Key? key}) : super(key: key);

  @override
  State<PlanWorkoutScreen> createState() => _PlanWorkoutScreenState();
}

class _PlanWorkoutScreenState extends State<PlanWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  final _notesController = TextEditingController();
  List<Exercise> _selectedExercises = [];
  final Map<int, List<PlanSet>> _sets = {};
  final Map<int, TextEditingController> _exerciseNotesControllers = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan a Workout'),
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildDatePicker(),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Workout Notes',
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                  style: const TextStyle(color: Colors.white),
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
                  onPressed: _savePlan,
                  child: const Text('Save Plan'),
                   style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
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
                    PlanSet(planExerciseId: 0, setNumber: 1, targetReps: '8-12', targetWeight: 0)
                  ];
                  _exerciseNotesControllers[exercise.id!] = TextEditingController();
                }
              }
              _sets.removeWhere((key, value) => !_selectedExercises.any((ex) => ex.id == key));
              _exerciseNotesControllers.removeWhere((key, value) => !_selectedExercises.any((ex) => ex.id == key));
            });
          },
        );
      },
    );
  }

  Widget _buildDatePicker() {
    return Card(
      color: Colors.black.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Date: ${DateFormat.yMMMd().format(_selectedDate)}',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.calendar_today, color: Colors.white),
              onPressed: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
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
        ),
      ),
    );
  }

  Widget _buildExerciseList() {
    return ListView.builder(
      itemCount: _selectedExercises.length,
      itemBuilder: (context, index) {
        final exercise = _selectedExercises[index];
        return Card(
          color: Colors.white.withOpacity(0.8),
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: Theme.of(context).textTheme.titleLarge),
                TextFormField(
                  controller: _exerciseNotesControllers[exercise.id!],
                  decoration: const InputDecoration(labelText: 'Exercise Notes (optional)'),
                ),
                const SizedBox(height: 8),
                ..._buildSetRows(exercise),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _sets[exercise.id!]!.add(
                        PlanSet(
                          planExerciseId: 0,
                          setNumber: _sets[exercise.id!]!.length + 1,
                          targetReps: '8-12',
                          targetWeight: 0,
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
      PlanSet set = entry.value;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: set.targetWeight.toString(),
                decoration: const InputDecoration(labelText: 'Weight'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _sets[exercise.id!]![setIndex] = set.copyWith(targetWeight: double.tryParse(value) ?? 0);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                initialValue: set.targetReps,
                decoration: const InputDecoration(labelText: 'Reps'),
                onChanged: (value) {
                  _sets[exercise.id!]![setIndex] = set.copyWith(targetReps: value);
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

  void _savePlan() {
    if (_formKey.currentState!.validate()) {
      final plan = WorkoutPlan(
        date: _selectedDate,
        notes: _notesController.text,
      );
      final planExercises = _selectedExercises.map((ex) => PlanExercise(
        planId: 0, // placeholder
        exerciseId: ex.id!,
        notes: _exerciseNotesControllers[ex.id!]!.text,
      )).toList();

      context.read<PlannerBloc>().add(AddPlan(plan, planExercises, _sets));
      Navigator.pop(context);
    }
  }
}