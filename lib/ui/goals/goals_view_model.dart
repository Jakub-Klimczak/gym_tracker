import 'package:flutter/foundation.dart';
import '../../data/repositories/local_repository.dart';

class GoalsViewModel extends ChangeNotifier {
  GoalsViewModel(this.repository);
  final LocalRepository repository;
  int get weeklyTarget => repository.weeklyTarget;

  Future<void> setTarget(int target) async {
    if (target < 1 || target > 14) throw ArgumentError.value(target);
    await repository.setWeeklyTarget(target);
    notifyListeners();
  }
}
