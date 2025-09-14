import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/planner/planner_bloc.dart';
import 'package:ironlog/blocs/planner/planner_state.dart';
import 'package:ironlog/features/planner/execute_plan_screen.dart';
import 'package:ironlog/features/workouts/add_workout_screen.dart';
import 'package:intl/intl.dart';

class StartWorkoutScreen extends StatelessWidget {
  const StartWorkoutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Start a Workout'),
      ),
      body: Column(
        children: [
          ListTile(
            title: const Text('Start a Blank Workout'),
            subtitle: const Text('Log a workout without a plan.'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddWorkoutScreen()),
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Or, Execute a Planned Workout',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: BlocBuilder<PlannerBloc, PlannerState>(
              builder: (context, state) {
                if (state is PlannerLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is PlannerLoaded) {
                  return ListView.builder(
                    itemCount: state.plans.length,
                    itemBuilder: (context, index) {
                      final plan = state.plans[index];
                      return Card(
                        margin: const EdgeInsets.all(8.0),
                        child: ListTile(
                          title: Text('Plan for ${DateFormat.yMMMd().format(plan.date)}'),
                          subtitle: Text(plan.notes ?? ''),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ExecutePlanScreen(plan: plan)),
                          ),
                        ),
                      );
                    },
                  );
                }
                if (state is PlannerError) {
                  return Center(child: Text(state.message));
                }
                return const Center(child: Text('No plans yet.'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
