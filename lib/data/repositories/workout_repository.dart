import 'dart:convert';

import '../../domain/models/workout.dart';
import '../services/gym_service.dart';
import '../services/local_store.dart';

typedef WorkoutLoad = ({List<Workout> items, bool offline});

abstract interface class WorkoutRepository {
  Future<WorkoutLoad> fetch(String token);
  Future<void> add(String token, Workout workout);
  Future<void> clearCache();
}

class CachedWorkoutRepository implements WorkoutRepository {
  CachedWorkoutRepository(this.service, this.store);
  final GymService service;
  final LocalStore store;
  static const cacheKey = 'workouts';

  @override
  Future<WorkoutLoad> fetch(String token) async {
    try {
      final items = await service.workouts(token);
      await store.write(
        cacheKey,
        jsonEncode(items.map((item) => item.toJson()).toList()),
      );
      return (items: items, offline: false);
    } catch (_) {
      final saved = store.read(cacheKey);
      if (saved == null) rethrow;
      final items = (jsonDecode(saved) as List<dynamic>)
          .map((item) => Workout.fromJson(item as Map<String, dynamic>))
          .toList();
      return (items: items, offline: true);
    }
  }

  @override
  Future<void> add(String token, Workout workout) async {
    await service.addWorkout(token, workout);
    final saved = store.read(cacheKey);
    final items =
        saved == null ? <dynamic>[] : jsonDecode(saved) as List<dynamic>;
    await store.write(cacheKey, jsonEncode([workout.toJson(), ...items]));
  }

  @override
  Future<void> clearCache() => store.remove(cacheKey);
}
