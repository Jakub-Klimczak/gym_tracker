import 'dart:convert';

import '../../domain/models/meal.dart';
import '../../domain/models/fitness_goal.dart';
import '../../domain/repositories/local_repository.dart';
import '../services/local_store.dart';

class StoredLocalRepository implements LocalRepository {
  StoredLocalRepository(this.store);
  final LocalStore store;

  @override
  int get weeklyTarget => int.tryParse(store.read('weeklyTarget') ?? '') ?? 3;

  @override
  Future<void> setWeeklyTarget(int target) =>
      store.write('weeklyTarget', target.toString());

  @override
  List<Meal> get meals =>
      (jsonDecode(store.read('meals') ?? '[]') as List<dynamic>)
          .map((item) => Meal.fromJson(item as Map<String, dynamic>))
          .toList();

  @override
  Future<void> addMeal(Meal meal) => store.write(
        'meals',
        jsonEncode([meal, ...meals].map((e) => e.toJson()).toList()),
      );

  @override
  List<FitnessGoal> get goals =>
      (jsonDecode(store.read('goals') ?? '[]') as List<dynamic>)
          .map((item) => FitnessGoal.fromJson(item as Map<String, dynamic>))
          .toList();

  @override
  Future<void> saveGoal(FitnessGoal goal) => store.write(
        'goals',
        jsonEncode([
          goal,
          ...goals.where((item) => item.id != goal.id),
        ].map((item) => item.toJson()).toList()),
      );

  @override
  Future<void> deleteGoal(String id) => store.write(
        'goals',
        jsonEncode(goals
            .where((item) => item.id != id)
            .map((item) => item.toJson())
            .toList()),
      );
}
