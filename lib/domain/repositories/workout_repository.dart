import '../models/workout.dart';

typedef WorkoutLoad = ({List<Workout> items, bool offline});

abstract interface class WorkoutRepository {
  Future<WorkoutLoad> fetch(String token);
  Future<void> add(String token, Workout workout);
  Future<void> clearCache();
}
