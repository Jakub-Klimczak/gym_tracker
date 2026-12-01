import 'package:flutter/foundation.dart';
import '../../domain/repositories/local_repository.dart';
import '../../domain/models/fitness_goal.dart';

class GoalsViewModel extends ChangeNotifier {
  GoalsViewModel(this.repository);
  final LocalRepository repository;
  int get weeklyTarget => repository.weeklyTarget;
  List<FitnessGoal> get goals => repository.goals;

  Future<void> setTarget(int target) async {
    if (target < 1 || target > 14) throw ArgumentError.value(target);
    await repository.setWeeklyTarget(target);
    notifyListeners();
  }

  Future<void> saveGoal(FitnessGoal goal) async {
    await repository.saveGoal(goal);
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    await repository.deleteGoal(id);
    notifyListeners();
  }
}
