import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/models/workout.dart';

abstract interface class GymService {
  Future<String> login(String user, String password);
  Future<List<Workout>> workouts(String token);
  Future<void> addWorkout(String token, Workout workout);
}

class HttpGymService implements GymService {
  HttpGymService(this.baseUrl, this.client);
  final String baseUrl;
  final http.Client client;

  @override
  Future<String> login(String user, String password) async {
    final response = await client.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user': user, 'password': password}),
    );
    if (response.statusCode != 200) throw Exception('Login failed');
    return (jsonDecode(response.body) as Map<String, dynamic>)['token']
        as String;
  }

  @override
  Future<List<Workout>> workouts(String token) async {
    final response = await client.get(
      Uri.parse('$baseUrl/workouts'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) throw Exception('Cannot load workouts');
    return (jsonDecode(response.body) as List<dynamic>)
        .map((item) => Workout.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addWorkout(String token, Workout workout) async {
    final response = await client.post(
      Uri.parse('$baseUrl/workouts'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(workout.toJson()),
    );
    if (response.statusCode != 201) throw Exception('Cannot save workout');
  }
}
