import '../services/gym_service.dart';
import 'workout_repository.dart';

abstract interface class AuthRepository {
  Future<String> signIn(String user, String password);
  Future<void> signOut();
}

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this.service, this.workouts);
  final GymService service;
  final WorkoutRepository workouts;

  @override
  Future<String> signIn(String user, String password) =>
      service.login(user, password);

  @override
  Future<void> signOut() => workouts.clearCache();
}
