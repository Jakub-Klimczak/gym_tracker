import '../models/fitness_goal.dart';
import '../models/meal.dart';

abstract interface class LocalRepository {
  int get weeklyTarget;
  List<Meal> get meals;
  List<FitnessGoal> get goals;
  Future<void> setWeeklyTarget(int target);
  Future<void> addMeal(Meal meal);
  Future<void> saveGoal(FitnessGoal goal);
  Future<void> deleteGoal(String id);
}
