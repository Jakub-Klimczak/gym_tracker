import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/weekly_count.dart';
import '../../l10n/generated/app_localizations.dart';
import '../workouts/workouts_view_model.dart';
import 'goals_view_model.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final goal = context.watch<GoalsViewModel>();
    final done = weeklyCount(
      context.watch<WorkoutsViewModel>().items,
      DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.goals)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.goalHint, style: Theme.of(context).textTheme.titleLarge),
          DropdownButton<int>(
            value: goal.weeklyTarget,
            items: [
              for (var i = 1; i <= 14; i++)
                DropdownMenuItem(value: i, child: Text('$i')),
            ],
            onChanged: (value) {
              if (value != null) goal.setTarget(value);
            },
          ),
          const SizedBox(height: 16),
          Text(l.workoutsProgress(done, goal.weeklyTarget)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (done / goal.weeklyTarget).clamp(0, 1).toDouble(),
          ),
        ],
      ),
    );
  }
}
