import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/weekly_count.dart';
import '../../domain/models/fitness_goal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../workouts/workouts_view_model.dart';
import '../core/widgets/section_heading.dart';
import 'goals_view_model.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  Future<void> edit(BuildContext context, [FitnessGoal? goal]) async {
    final vm = context.read<GoalsViewModel>();
    final result = await showDialog<FitnessGoal>(
      context: context,
      builder: (_) => _GoalDialog(goal: goal),
    );
    if (result != null) await vm.saveGoal(result);
  }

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
      floatingActionButton: FloatingActionButton(
        tooltip: l.addGoal,
        onPressed: () => edit(context),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeading(l.goalHint),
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
          const SizedBox(height: 24),
          SectionHeading(l.personalGoals),
          if (goal.goals.isEmpty) ...[
            Text(l.noGoals),
            const SizedBox(height: 12),
            Text(l.goalSuggestions),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: Text(l.strengthGoal),
                  onPressed: () => goal.saveGoal(FitnessGoal(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: l.strengthGoal,
                    current: 0,
                    target: 80,
                    unit: 'kg',
                  )),
                ),
                ActionChip(
                  label: Text(l.distanceGoal),
                  onPressed: () => goal.saveGoal(FitnessGoal(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: l.distanceGoal,
                    current: 0,
                    target: 30,
                    unit: 'km',
                  )),
                ),
              ],
            ),
          ],
          for (final item in goal.goals)
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(item.title),
                    subtitle: Text(
                      '${_number(item.current)} / ${_number(item.target)} ${item.unit}',
                    ),
                    trailing: IconButton(
                      tooltip: l.editGoal,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => edit(context, item),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: LinearProgressIndicator(value: item.progress),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => goal.deleteGoal(item.id),
                      child: Text(l.deleteGoal),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({this.goal});
  final FitnessGoal? goal;

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final formKey = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.goal?.title);
  late final current = TextEditingController(
    text: widget.goal == null ? '0' : _number(widget.goal!.current),
  );
  late final target = TextEditingController(
    text: widget.goal == null ? null : _number(widget.goal!.target),
  );
  late final unit = TextEditingController(text: widget.goal?.unit);

  @override
  void dispose() {
    title.dispose();
    current.dispose();
    target.dispose();
    unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.goal == null ? l.addGoal : l.editGoal),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: title,
                decoration: InputDecoration(labelText: l.goalName),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? l.requiredField : null,
              ),
              TextFormField(
                controller: current,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.currentValue),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || !n.isFinite || n < 0
                      ? l.invalidGoalValue
                      : null;
                },
              ),
              TextFormField(
                controller: target,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.target),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || !n.isFinite || n <= 0
                      ? l.invalidGoalValue
                      : null;
                },
              ),
              TextFormField(
                controller: unit,
                decoration: InputDecoration(labelText: l.unit),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? l.requiredField : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              FitnessGoal(
                id: widget.goal?.id ??
                    DateTime.now().microsecondsSinceEpoch.toString(),
                title: title.text.trim(),
                current: double.parse(current.text),
                target: double.parse(target.text),
                unit: unit.text.trim(),
              ),
            );
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}

String _number(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();
