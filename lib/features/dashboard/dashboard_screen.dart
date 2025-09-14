import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/dashboard/dashboard_bloc.dart';
import 'package:ironlog/blocs/dashboard/dashboard_event.dart';
import 'package:ironlog/blocs/dashboard/dashboard_state.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';
import 'package:ironlog/utils/csv_exporter.dart';
import 'package:file_saver/file_saver.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const whiteTextStyleWithShadow = TextStyle(
      color: Colors.white,
      shadows: [
        Shadow(
          blurRadius: 2.0,
          color: Colors.black,
          offset: Offset(1.0, 1.0),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _exportToCsv(context),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage('assets/images/background.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.dstATop,
            ),
          ),
        ),
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is DashboardLoaded) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatsRow(context, state),
                      const SizedBox(height: 32),
                      _buildDateRangeSelector(context, state, whiteTextStyleWithShadow),
                      const SizedBox(height: 24),
                      Text(
                        'Workout Distribution by Tag',
                        style: Theme.of(context).textTheme.headlineSmall?.merge(whiteTextStyleWithShadow),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: _buildBarChart(context, state, whiteTextStyleWithShadow),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is DashboardError) {
              return Center(child: Text(state.message, style: const TextStyle(color: Colors.white)));
            }
            return const Center(child: Text('Something went wrong.', style: TextStyle(color: Colors.white)));
          },
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, DashboardLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatCard(context, 'Last 7 Days', state.workoutsLastWeek.toString()),
        _buildStatCard(context, 'Last 30 Days', state.workoutsLastMonth.toString()),
        _buildStatCard(context, 'Total Workouts', state.workoutCount.toString()),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value) {
    return Expanded(
      child: Card(
        color: Colors.black.withOpacity(0.5),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context, DashboardLoaded state, TextStyle textStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chart Date Range',
          style: Theme.of(context).textTheme.titleMedium?.merge(textStyle),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              onPressed: () {
                final endDate = DateTime.now();
                final startDate = endDate.subtract(const Duration(days: 7));
                context.read<DashboardBloc>().add(UpdateDateRange(startDate: startDate, endDate: endDate));
              },
              child: const Text('Last 7 Days'),
            ),
            ElevatedButton(
              onPressed: () {
                final endDate = DateTime.now();
                final startDate = endDate.subtract(const Duration(days: 30));
                context.read<DashboardBloc>().add(UpdateDateRange(startDate: startDate, endDate: endDate));
              },
              child: const Text('Last 30 Days'),
            ),
            ElevatedButton(
              onPressed: () async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  initialDateRange: DateTimeRange(start: state.startDate, end: state.endDate),
                );
                if (picked != null) {
                  context.read<DashboardBloc>().add(UpdateDateRange(startDate: picked.start, endDate: picked.end));
                }
              },
              child: const Text('Select Range'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Showing: ${DateFormat.yMMMd().format(state.startDate)} - ${DateFormat.yMMMd().format(state.endDate)}',
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  Map<String, double> _calculateAxisValues(DashboardLoaded state) {
    final counts = state.tagWorkoutCounts.values;
    if (counts.isEmpty) {
      return {'maxY': 5.0, 'interval': 1.0};
    }

    double maxCount = counts.reduce(max).toDouble();
    if (maxCount == 0) {
      return {'maxY': 5.0, 'interval': 1.0};
    }

    double interval = 1;
    if (maxCount > 10) {
      interval = (maxCount / 5).ceilToDouble();
    }
    
    double newMaxY = (interval * (maxCount / interval).ceil()) + interval;

    return {'maxY': newMaxY, 'interval': interval};
  }

  Widget _buildBarChart(BuildContext context, DashboardLoaded state, TextStyle textStyle) {
    final axisValues = _calculateAxisValues(state);
    final maxY = axisValues['maxY']!;
    final interval = axisValues['interval']!;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => Colors.blueGrey,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final tagName = state.tagWorkoutCounts.keys.elementAt(group.x.toInt());
              return BarTooltipItem(
                '$tagName\n',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                children: <TextSpan>[
                  TextSpan(
                    text: rod.toY.toInt().toString(),
                    style: const TextStyle(
                      color: Colors.yellow,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                if (value.toInt() >= state.tagWorkoutCounts.keys.length) return const SizedBox.shrink();
                final tagName = state.tagWorkoutCounts.keys.elementAt(value.toInt());
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  space: 8.0,
                  child: Text(tagName, style: textStyle.copyWith(fontSize: 12)),
                );
              },
              reservedSize: 42,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: interval,
              getTitlesWidget: (double value, TitleMeta meta) {
                if (value % interval == 0) {
                  return Text(value.toInt().toString(), style: textStyle.copyWith(fontSize: 12));
                }
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: state.tagWorkoutCounts.entries.toList().asMap().entries.map((entry) {
          final index = entry.key;
          final tagData = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: tagData.value.toDouble(),
                color: Colors.lightBlueAccent,
                width: 22,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _exportToCsv(BuildContext context) async {
    final exporter = CsvExporter(
      exerciseRepository: RepositoryProvider.of<ExerciseRepository>(context),
      workoutRepository: RepositoryProvider.of<WorkoutRepository>(context),
    );
    final csv = await exporter.generateWorkoutsCsv();
    final bytes = Uint8List.fromList(csv.codeUnits);

    await FileSaver.instance.saveFile(
      name: 'ironlog_export',
      bytes: bytes,
      ext: 'csv',
      mimeType: MimeType.csv,
    );
  }
}