import '../services/gym_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/workout_repository.dart';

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
