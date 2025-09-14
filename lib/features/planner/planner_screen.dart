import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/planner/planner_bloc.dart';
import 'package:ironlog/blocs/planner/planner_event.dart';
import 'package:ironlog/blocs/planner/planner_state.dart';
import 'package:ironlog/data/models/workout_plan.dart';
import 'package:ironlog/features/planner/edit_plan_screen.dart';
import 'package:ironlog/features/planner/execute_plan_screen.dart';
import 'package:ironlog/features/planner/plan_workout_screen.dart';
import 'package:intl/intl.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Planner'),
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
        child: BlocBuilder<PlannerBloc, PlannerState>(
          builder: (context, state) {
            if (state is PlannerLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PlannerLoaded) {
              if (state.plans.isEmpty) {
                return const Center(
                  child: Text(
                    'No plans yet. Get started!',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                );
              }
              return ListView.builder(
                itemCount: state.plans.length,
                itemBuilder: (context, index) {
                  final plan = state.plans[index];
                  return _buildPlanCard(context, plan);
                },
              );
            }
            if (state is PlannerError) {
              return Center(child: Text(state.message, style: const TextStyle(color: Colors.white)));
            }
            return const Center(child: Text('Something went wrong.', style: TextStyle(color: Colors.white)));
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlanWorkoutScreen()),
        ),
        child: const Icon(Icons.add),
        tooltip: 'Plan a Workout',
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, WorkoutPlan plan) {
    return Dismissible(
      key: Key(plan.id.toString()),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.green,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.play_arrow, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) { // Swipe Right to Delete
          return await _showDeleteConfirmationDialog(context, plan);
        } else if (direction == DismissDirection.endToStart) { // Swipe Left to Execute
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ExecutePlanScreen(plan: plan)),
          );
          return false; // Do not dismiss the item
        }
        return false;
      },
      child: Card(
        color: Colors.white.withOpacity(0.8),
        margin: const EdgeInsets.all(8.0),
        child: ListTile(
          title: Text('Plan for ${DateFormat.yMMMd().format(plan.date)}'),
          subtitle: Text(plan.notes ?? ''),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blueGrey),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditPlanScreen(plan: plan)),
                ),
                tooltip: 'Edit Plan',
              ),
              IconButton(
                icon: const Icon(Icons.play_circle_outline, color: Colors.green),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExecutePlanScreen(plan: plan)),
                ),
                tooltip: 'Execute Plan',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showDeleteConfirmationDialog(BuildContext context, WorkoutPlan plan) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Plan'),
          content: const Text('Are you sure you want to delete this plan?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<PlannerBloc>().add(DeletePlan(plan));
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}