import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/planner/planner_bloc.dart';
import 'package:ironlog/blocs/planner/planner_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/plan_exercise.dart';
import 'package:ironlog/data/models/plan_set.dart';
import 'package:ironlog/data/models/workout_plan.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/planner_repository.dart';
import 'package:ironlog/features/widgets/exercise_selection_dialog.dart';
import 'package:intl/intl.dart';

class EditPlanScreen extends StatefulWidget {
  final WorkoutPlan plan;

  const EditPlanScreen({Key? key, required this.plan}) : super(key: key);

  @override
  State<EditPlanScreen> createState() => _EditPlanScreenState();
}

class _EditPlanScreenState extends State<EditPlanScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _selectedDate;
  late TextEditingController _notesController;
  List<Exercise> _selectedExercises = [];
  final Map<int, List<PlanSet>> _sets = {};
  final Map<int, TextEditingController> _exerciseNotesControllers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.plan.date;
    _notesController = TextEditingController(text: widget.plan.notes);
    _loadPlanDetails();
  }

  Future<void> _loadPlanDetails() async {
    final plannerRepo = context.read<PlannerRepository>();
    final exerciseRepo = context.read<ExerciseRepository>();
    final planExercises = await plannerRepo.getPlanExercisesForPlan(widget.plan.id!);

    for (var pe in planExercises) {
      final exercise = await exerciseRepo.getExerciseById(pe.exerciseId);
      if (exercise != null) {
        _selectedExercises.add(exercise);
        _exerciseNotesControllers[exercise.id!] = TextEditingController(text: pe.notes);
        _sets[exercise.id!] = await plannerRepo.getPlanSetsForPlanExercise(pe.id!);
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
        title: const Text('Edit Plan'),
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
                      onPressed: _updatePlan,
                      child: const Text('Save Changes'),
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

  void _updatePlan() {
    if (_formKey.currentState!.validate()) {
      final updatedPlan = widget.plan.copyWith(
        date: _selectedDate,
        notes: _notesController.text,
      );
      final planExercises = _selectedExercises.map((ex) => PlanExercise(
        planId: updatedPlan.id!,
        exerciseId: ex.id!,
        notes: _exerciseNotesControllers[ex.id!]!.text,
      )).toList();

      context.read<PlannerBloc>().add(UpdatePlan(updatedPlan, planExercises, _sets));
      Navigator.pop(context);
    }
  }
}