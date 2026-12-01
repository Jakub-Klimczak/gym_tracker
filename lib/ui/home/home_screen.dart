import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/weekly_count.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_view_model.dart';
import '../core/widgets/section_heading.dart';
import '../goals/goals_view_model.dart';
import '../nutrition/meals_view_model.dart';
import '../workouts/workouts_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final workouts = context.watch<WorkoutsViewModel>();
    final goal = context.watch<GoalsViewModel>();
    final meals = context.watch<MealsViewModel>();
    final done = weeklyCount(workouts.items, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text(l.dashboard),
        actions: [
          IconButton(
            tooltip: l.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<WorkoutsViewModel>().reset();
              context.read<AuthViewModel>().signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeading(l.welcome),
          if (workouts.offline)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.offline),
            ),
          if (workouts.failed)
            ListTile(
              title: Text(l.loadFailed),
              trailing: TextButton(
                onPressed: () {
                  final token = context.read<AuthViewModel>().token!;
                  context.read<WorkoutsViewModel>().load(token);
                },
                child: Text(l.retry),
              ),
            ),
          Card(
            child: ListTile(
              title: Text(l.weeklyWorkouts),
              trailing: Text('$done'),
            ),
          ),
          Card(
            child: ListTile(
              title: Text(l.weeklyGoal),
              subtitle: Text(l.workoutsProgress(done, goal.weeklyTarget)),
              trailing: Text('${goal.weeklyTarget}'),
            ),
          ),
          Card(
            child: ListTile(
              title: Text(l.calories),
              trailing: Text(
                '${meals.items.fold<int>(0, (sum, meal) => sum + meal.calories)} kcal',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
