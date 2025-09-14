import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/plan_exercise.dart';
import 'package:ironlog/data/models/plan_set.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:ironlog/data/models/workout_plan.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/planner_repository.dart';
import 'package:ironlog/features/widgets/exercise_selection_dialog.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ExecutePlanScreen extends StatefulWidget {
  final WorkoutPlan plan;

  const ExecutePlanScreen({Key? key, required this.plan}) : super(key: key);

  @override
  State<ExecutePlanScreen> createState() => _ExecutePlanScreenState();
}

class _ExecutePlanScreenState extends State<ExecutePlanScreen> {
  final Map<int, List<ExerciseSet>> _actualSets = {};
  late Future<List<Map<String, dynamic>>> _planDetails;
  List<Map<String, dynamic>> _planDetailsList = [];
  final Set<int> _skippedExercises = {};

  @override
  void initState() {
    super.initState();
    _planDetails = _fetchPlanDetails();
  }

  Future<List<Map<String, dynamic>>> _fetchPlanDetails() async {
    final plannerRepo = context.read<PlannerRepository>();
    final exerciseRepo = context.read<ExerciseRepository>();
    final planExercises = await plannerRepo.getPlanExercisesForPlan(widget.plan.id!);
    final details = <Map<String, dynamic>>[];

    for (var pe in planExercises) {
      final exercise = await exerciseRepo.getExerciseById(pe.exerciseId);
      final planSets = await plannerRepo.getPlanSetsForPlanExercise(pe.id!);
      details.add({
        'planExercise': pe,
        'exercise': exercise,
        'planSets': planSets,
      });
      _actualSets[pe.id!] = planSets.map((ps) => ExerciseSet(
        workoutId: 0, // placeholder
        exerciseId: pe.exerciseId,
        setNumber: ps.setNumber,
        weight: ps.targetWeight,
        reps: 0, // User will fill this
        restTime: 0, // User will fill this
      )).toList();
    }
    _planDetailsList = details;
    return details;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout: ${DateFormat.yMMMd().format(widget.plan.date)}'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _planDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading plan details.'));
          }
          
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: _planDetailsList.length,
                  itemBuilder: (context, index) {
                    final detail = _planDetailsList[index];
                    final PlanExercise planExercise = detail['planExercise'];
                    final Exercise? exercise = detail['exercise'];
                    final List<PlanSet> planSets = detail['planSets'];
                    final bool isSkipped = _skippedExercises.contains(planExercise.id);

                    return Opacity(
                      opacity: isSkipped ? 0.5 : 1.0,
                      child: Card(
                        margin: const EdgeInsets.all(8.0),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(child: Text(exercise?.name ?? '[Deleted Exercise]', style: Theme.of(context).textTheme.titleLarge)),
                                  if (exercise?.videoUrl != null && exercise!.videoUrl!.isNotEmpty)
                                    IconButton(
                                      icon: const Icon(Icons.link, color: Colors.blue),
                                      onPressed: () => _launchURL(exercise.videoUrl!),
                                      tooltip: 'Watch Video',
                                    ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        if (isSkipped) {
                                          _skippedExercises.remove(planExercise.id);
                                        } else {
                                          _skippedExercises.add(planExercise.id!);
                                        }
                                      });
                                    },
                                    child: Text(isSkipped ? 'Unskip' : 'Skip'),
                                  ),
                                ],
                              ),
                              if (exercise != null && exercise.tags.isNotEmpty)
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
                              if (planExercise.notes != null && planExercise.notes!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
                                  child: Text('Notes: ${planExercise.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
                                ),
                              if (!isSkipped) ...[
                                ..._buildSetRows(planExercise, planSets),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _actualSets[planExercise.id!]!.add(
                                        ExerciseSet(
                                          workoutId: 0,
                                          exerciseId: planExercise.exerciseId,
                                          setNumber: _actualSets[planExercise.id!]!.length + 1,
                                          weight: 0,
                                          reps: 0,
                                          restTime: 0,
                                        ),
                                      );
                                    });
                                  },
                                  child: const Text('Add Set'),
                                ),
                              ]
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: _saveWorkout,
                  child: const Text('Finish & Save Workout'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ],
          );
        },
      ),
       floatingActionButton: FloatingActionButton(
        onPressed: _showAddExerciseDialog,
        child: const Icon(Icons.add),
        tooltip: 'Add Exercise',
      ),
    );
  }

  void _showAddExerciseDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return ExerciseSelectionDialog(
          initialValue: const [],
          onConfirm: (values) {
             setState(() {
              for (var exercise in values) {
                final newPlanExercise = PlanExercise(planId: widget.plan.id!, exerciseId: exercise.id!, id: DateTime.now().millisecondsSinceEpoch);
                _planDetailsList.add({
                  'planExercise': newPlanExercise,
                  'exercise': exercise,
                  'planSets': <PlanSet>[],
                });
                _actualSets[newPlanExercise.id!] = [
                  ExerciseSet(workoutId: 0, exerciseId: exercise.id!, setNumber: 1, weight: 0, reps: 0, restTime: 0)
                ];
              }
            });
          },
        );
      },
    );
  }

  List<Widget> _buildSetRows(PlanExercise planExercise, List<PlanSet> planSets) {
    return _actualSets[planExercise.id!]!.asMap().entries.map((entry) {
      int setIndex = entry.key;
      ExerciseSet actualSet = entry.value;
      PlanSet? plannedSet = setIndex < planSets.length ? planSets[setIndex] : null;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: actualSet.weight.toString(),
                decoration: InputDecoration(labelText: 'Weight (Target: ${plannedSet?.targetWeight ?? 'N/A'})'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _actualSets[planExercise.id!]![setIndex] = actualSet.copyWith(weight: double.tryParse(value) ?? 0);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                decoration: InputDecoration(labelText: 'Reps (Target: ${plannedSet?.targetReps ?? 'N/A'})'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _actualSets[planExercise.id!]![setIndex] = actualSet.copyWith(reps: int.tryParse(value) ?? 0);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(labelText: 'Rest (s)'),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _actualSets[planExercise.id!]![setIndex] = actualSet.copyWith(restTime: int.tryParse(value) ?? 0);
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () {
                setState(() {
                  _actualSets[planExercise.id!]!.removeAt(setIndex);
                });
              },
            ),
          ],
        ),
      );
    }).toList();
  }

  void _saveWorkout() {
    final workout = Workout(
      date: widget.plan.date,
      notes: widget.plan.notes ?? '',
    );
    
    final allActualSets = _actualSets.entries
        .where((entry) => !_skippedExercises.contains(entry.key))
        .expand((entry) => entry.value)
        .toList();

    context.read<WorkoutBloc>().add(AddWorkout(workout, allActualSets));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}
