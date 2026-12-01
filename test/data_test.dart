import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_tracker/data/repositories/auth_repository.dart';
import 'package:gym_tracker/data/repositories/local_repository.dart';
import 'package:gym_tracker/data/repositories/workout_repository.dart';
import 'package:gym_tracker/data/services/gym_service.dart';
import 'package:gym_tracker/data/services/local_store.dart';
import 'package:gym_tracker/domain/models/meal.dart';
import 'package:gym_tracker/domain/models/fitness_goal.dart';
import 'package:gym_tracker/domain/models/workout.dart';
import 'package:gym_tracker/ui/auth/auth_view_model.dart';
import 'package:gym_tracker/ui/goals/goals_view_model.dart';
import 'package:gym_tracker/domain/weekly_count.dart';
import 'package:gym_tracker/ui/nutrition/meals_view_model.dart';
import 'package:gym_tracker/ui/workouts/workouts_view_model.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sample = Workout(
  id: '1',
  name: 'Leg day',
  activity: 'Squats',
  minutes: 45,
  date: DateTime(2026, 12, 1),
);

class FakeService implements GymService {
  bool failLoad = false;
  bool failSave = false;
  bool failLogin = false;
  List<Workout> items = [sample];

  @override
  Future<String> login(String user, String password) async {
    if (failLogin) throw Exception('bad login');
    return 'token';
  }

  @override
  Future<List<Workout>> workouts(String token) async {
    if (failLoad) throw Exception('offline');
    return items;
  }

  @override
  Future<void> addWorkout(String token, Workout workout) async {
    if (failSave) throw Exception('offline');
    items = [workout, ...items];
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('workout JSON round trip', () {
    expect(Workout.fromJson(sample.toJson()).name, sample.name);
  });
  test('bad workout JSON is rejected', () {
    expect(() => Workout.fromJson({'id': '1'}), throwsFormatException);
  });
  test('week count excludes previous week', () {
    final old = Workout(
      id: '2',
      name: 'Old',
      activity: 'Run',
      minutes: 10,
      date: DateTime(2026, 11, 29),
    );
    expect(weeklyCount([sample, old], DateTime(2026, 12, 1)), 1);
  });
  test('HTTP login sends credentials to API', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/login');
      expect(jsonDecode(request.body)['password'], 'secret');
      return http.Response('{"token":"abc"}', 200);
    });
    expect(
      await HttpGymService(
        'http://localhost:8080',
        client,
      ).login('a', 'secret'),
      'abc',
    );
  });
  test('HTTP service parses remote workouts', () async {
    final client = MockClient(
      (request) async => http.Response(jsonEncode([sample.toJson()]), 200),
    );
    final data = await HttpGymService(
      'http://localhost:8080',
      client,
    ).workouts('token');
    expect(data.single.activity, 'Squats');
  });
  test('repository saves a successful response', () async {
    final prefs = await SharedPreferences.getInstance();
    final result = await CachedWorkoutRepository(
      FakeService(),
      PreferencesStore(prefs),
    ).fetch('token');
    expect(result.offline, false);
    expect(prefs.getString('workouts'), isNotNull);
  });
  test('repository returns cached data when offline', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = FakeService();
    final repo = CachedWorkoutRepository(service, PreferencesStore(prefs));
    await repo.fetch('token');
    service.failLoad = true;
    final result = await repo.fetch('token');
    expect(result.offline, true);
    expect(result.items.single.name, 'Leg day');
  });
  test('repository fails offline before first load', () async {
    final service = FakeService()..failLoad = true;
    final repo = CachedWorkoutRepository(
      service,
      PreferencesStore(await SharedPreferences.getInstance()),
    );
    expect(repo.fetch('token'), throwsException);
  });
  test('view model shows saved workout immediately', () async {
    final service = FakeService();
    final vm = WorkoutsViewModel(
      CachedWorkoutRepository(
          service, PreferencesStore(await SharedPreferences.getInstance())),
    );
    await vm.load('token');
    final second = Workout(
      id: '2',
      name: 'Run',
      activity: 'Jog',
      minutes: 20,
      date: DateTime(2026, 12, 1),
    );
    expect(await vm.add('token', second), true);
    expect(vm.items.first.name, 'Run');
  });
  test('view model reports save failure', () async {
    final service = FakeService()..failSave = true;
    final vm = WorkoutsViewModel(
      CachedWorkoutRepository(
          service, PreferencesStore(await SharedPreferences.getInstance())),
    );
    expect(await vm.add('token', sample), false);
  });
  test('saved workout remains readable offline', () async {
    final service = FakeService();
    final repo = CachedWorkoutRepository(
      service,
      PreferencesStore(await SharedPreferences.getInstance()),
    );
    await repo.fetch('token');
    final newWorkout = Workout(
        id: '2',
        name: 'Run',
        activity: 'Jog',
        minutes: 20,
        date: DateTime(2026, 12, 1));
    await repo.add('token', newWorkout);
    service.failLoad = true;
    expect((await repo.fetch('token')).items.first.name, 'Run');
  });
  test('auth signs out and removes workout cache', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = FakeService();
    final repo = CachedWorkoutRepository(service, PreferencesStore(prefs));
    final auth = AuthViewModel(RemoteAuthRepository(service, repo));
    await repo.fetch('token');
    expect(await auth.signIn('demo', 'demo'), true);
    await auth.signOut();
    expect(auth.signedIn, false);
    expect(prefs.getString('workouts'), isNull);
  });
  test('goal target persists and validates range', () async {
    final prefs = await SharedPreferences.getInstance();
    final local = StoredLocalRepository(PreferencesStore(prefs));
    final goals = GoalsViewModel(local);
    await goals.setTarget(5);
    expect(GoalsViewModel(local).weeklyTarget, 5);
    expect(() => goals.setTarget(0), throwsArgumentError);
  });
  test('personal goal persists, updates and deletes', () async {
    final prefs = await SharedPreferences.getInstance();
    final local = StoredLocalRepository(PreferencesStore(prefs));
    final goals = GoalsViewModel(local);
    const goal = FitnessGoal(
      id: 'g1',
      title: 'Bench press',
      current: 40,
      target: 80,
      unit: 'kg',
    );
    await goals.saveGoal(goal);
    expect(GoalsViewModel(local).goals.single.progress, 0.5);
    await goals.saveGoal(goal.copyWith(current: 60));
    expect(GoalsViewModel(local).goals.single.current, 60);
    await goals.deleteGoal('g1');
    expect(GoalsViewModel(local).goals, isEmpty);
  });
  test('meals persist locally', () async {
    final prefs = await SharedPreferences.getInstance();
    final local = StoredLocalRepository(PreferencesStore(prefs));
    await MealsViewModel(local).add(const Meal(name: 'Oats', calories: 300));
    expect(MealsViewModel(local).items.single.calories, 300);
  });
}
