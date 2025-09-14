import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/dashboard/dashboard_bloc.dart';
import 'package:ironlog/blocs/dashboard/dashboard_event.dart';
import 'package:ironlog/blocs/exercise/exercise_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_event.dart';
import 'package:ironlog/blocs/tag/tag_bloc.dart';
import 'package:ironlog/blocs/tag/tag_event.dart';
import 'package:ironlog/blocs/workout/workout_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/blocs/planner/planner_bloc.dart';
import 'package:ironlog/blocs/planner/planner_event.dart';
import 'package:ironlog/data/repositories/planner_repository.dart';
import 'package:ironlog/data/repositories/tag_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';
import 'package:ironlog/features/home/home_screen.dart';

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => ExerciseRepository()),
        RepositoryProvider(create: (context) => TagRepository()),
        RepositoryProvider(create: (context) => WorkoutRepository()),
        RepositoryProvider(create: (context) => PlannerRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => DashboardBloc(
              workoutRepository: context.read<WorkoutRepository>(),
              exerciseRepository: context.read<ExerciseRepository>(),
            )..add(LoadDashboard()),
          ),
          BlocProvider(
            create: (context) => ExerciseBloc(
              exerciseRepository: context.read<ExerciseRepository>(),
            )..add(LoadExercises()),
          ),
          BlocProvider(
            create: (context) => TagBloc(
              tagRepository: context.read<TagRepository>(),
            )..add(LoadTags()),
          ),
          BlocProvider(
            create: (context) => WorkoutBloc(
              workoutRepository: context.read<WorkoutRepository>(),
            )..add(LoadWorkouts()),
          ),
          BlocProvider(
            create: (context) => PlannerBloc(
              plannerRepository: context.read<PlannerRepository>(),
            )..add(LoadPlans()),
          ),
        ],
        child: MaterialApp(
          title: 'IronLog',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
