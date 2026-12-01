import 'package:flutter/foundation.dart';

import '../../domain/repositories/local_repository.dart';
import '../../domain/models/meal.dart';

class MealsViewModel extends ChangeNotifier {
  MealsViewModel(this.repository);
  final LocalRepository repository;
  List<Meal> get items => repository.meals;

  Future<void> add(Meal meal) async {
    await repository.addMeal(meal);
    notifyListeners();
  }
}
