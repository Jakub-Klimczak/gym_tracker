import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/models/workout.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_view_model.dart';
import '../core/widgets/empty_message.dart';
import 'workouts_view_model.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final vm = context.watch<WorkoutsViewModel>();
    final token = context.read<AuthViewModel>().token!;
    return Scaffold(
      appBar: AppBar(title: Text(l.workouts)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addWorkout,
        onPressed: () => context.push('/workouts/new'),
        child: const Icon(Icons.add),
      ),
      body: vm.loading && vm.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : vm.failed && vm.items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.loadFailed),
                      TextButton(
                        onPressed: () => vm.load(token),
                        child: Text(l.retry),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => vm.load(token),
                  child: ListView.builder(
                    itemCount: (vm.items.isEmpty ? 1 : vm.items.length) +
                        (vm.offline ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (vm.offline && index == 0) {
                        return ListTile(
                          leading: const Icon(Icons.cloud_off),
                          title: Text(l.offline),
                        );
                      }
                      if (vm.items.isEmpty) return EmptyMessage(l.noWorkouts);
                      final workout = vm.items[index - (vm.offline ? 1 : 0)];
                      return ListTile(
                        title: Text(workout.name),
                        subtitle: Text(
                          '${workout.activity} · ${l.minutesShort(workout.minutes)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/workouts/${workout.id}'),
                      );
                    },
                  ),
                ),
    );
  }
}

class WorkoutDetailsScreen extends StatelessWidget {
  const WorkoutDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final workout = context.watch<WorkoutsViewModel>().byId(id);
    return Scaffold(
      appBar: AppBar(title: Text(workout?.name ?? l.workouts)),
      body: workout == null
          ? Center(child: Text(l.workoutMissing))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  workout.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(workout.activity),
                const SizedBox(height: 8),
                Text(l.minutesShort(workout.minutes)),
                const SizedBox(height: 8),
                Text(
                  '${l.workoutDate}: ${workout.date.toLocal().toString().split(' ').first}',
                ),
              ],
            ),
    );
  }
}

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({super.key});
  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final key = GlobalKey<FormState>();
  final name = TextEditingController();
  final activity = TextEditingController();
  final minutes = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    activity.dispose();
    minutes.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!key.currentState!.validate()) return;
    final vm = context.read<WorkoutsViewModel>();
    final token = context.read<AuthViewModel>().token!;
    final now = DateTime.now();
    final workout = Workout(
      id: now.microsecondsSinceEpoch.toString(),
      name: name.text.trim(),
      activity: activity.text.trim(),
      minutes: int.parse(minutes.text),
      date: now,
    );
    setState(() => saving = true);
    final saved = await vm.add(token, workout);
    if (!mounted) return;
    setState(() => saving = false);
    if (saved) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.saveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.addWorkout)),
      body: Form(
        key: key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.workoutSuggestions),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: Text(l.upperBody),
                  onPressed: () {
                    name.text = l.upperBody;
                    activity.text = l.upperBodyExercises;
                    minutes.text = '55';
                  },
                ),
                ActionChip(
                  label: Text(l.legDay),
                  onPressed: () {
                    name.text = l.legDay;
                    activity.text = l.legDayExercises;
                    minutes.text = '65';
                  },
                ),
                ActionChip(
                  label: Text(l.recoveryRun),
                  onPressed: () {
                    name.text = l.recoveryRun;
                    activity.text = l.recoveryRunActivity;
                    minutes.text = '30';
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              decoration: InputDecoration(labelText: l.workoutName),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l.requiredField : null,
            ),
            TextFormField(
              controller: activity,
              decoration: InputDecoration(labelText: l.activity),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l.requiredField : null,
            ),
            TextFormField(
              controller: minutes,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.duration),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 1 || n > 1440 ? l.invalidMinutes : null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: saving ? null : save,
              child: Text(saving ? l.loading : l.save),
            ),
          ],
        ),
      ),
    );
  }
}
