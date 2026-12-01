import 'package:flutter/foundation.dart';

import '../../domain/repositories/workout_repository.dart';
import '../../domain/models/workout.dart';

class WorkoutsViewModel extends ChangeNotifier {
  WorkoutsViewModel(this.repository);
  final WorkoutRepository repository;

  List<Workout> items = [];
  bool loading = false;
  bool failed = false;
  bool offline = false;

  void reset() {
    items = [];
    offline = false;
    failed = false;
    notifyListeners();
  }

  Workout? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> load(String token) async {
    loading = true;
    failed = false;
    notifyListeners();
    try {
      final result = await repository.fetch(token);
      items = result.items;
      offline = result.offline;
    } catch (_) {
      failed = true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> add(String token, Workout workout) async {
    try {
      await repository.add(token, workout);
      items = [workout, ...items];
      offline = false;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
