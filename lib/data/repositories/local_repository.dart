import 'dart:convert';

import '../../domain/models/meal.dart';
import '../services/local_store.dart';

abstract interface class LocalRepository {
  int get weeklyTarget;
  List<Meal> get meals;
  Future<void> setWeeklyTarget(int target);
  Future<void> addMeal(Meal meal);
}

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
}
