import 'dart:convert';
import 'dart:io';
import 'dart:math';

final dataFile = File.fromUri(Platform.script.resolve('data.json'));
final tokens = <String>{};

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Gym API: http://localhost:$port');
  await for (final request in server) {
    await handle(request);
  }
}

Future<void> handle(HttpRequest request) async {
  final origin = request.headers.value('origin');
  if (origin != null &&
      !RegExp(r'^https?://(localhost|127\.0\.0\.1)(:\d+)?$').hasMatch(origin)) {
    return await reply(request, 403, {'error': 'Origin not allowed'});
  }
  request.response.headers
    ..set('Access-Control-Allow-Origin', origin ?? 'http://localhost')
    ..set('Access-Control-Allow-Headers', 'authorization, content-type')
    ..set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  if (request.method == 'OPTIONS') return await reply(request, 204, null);

  try {
    if (request.uri.path == '/login' && request.method == 'POST') {
      final body = jsonDecode(
        await utf8.decoder.bind(request).join(),
      ) as Map<String, dynamic>;
      final user = Platform.environment['GYM_USER'] ?? 'demo';
      final password = Platform.environment['GYM_PASSWORD'] ?? 'demo';
      if (body['user'] != user || body['password'] != password) {
        return await reply(request, 401, {'error': 'Invalid credentials'});
      }
      final token = List.generate(
        32,
        (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      tokens.add(token);
      return await reply(request, 200, {'token': token});
    }

    final token =
        request.headers.value('authorization')?.replaceFirst('Bearer ', '');
    if (!tokens.contains(token)) {
      return await reply(request, 401, {'error': 'Sign in first'});
    }

    if (request.uri.path == '/workouts' && request.method == 'GET') {
      return await reply(request, 200, await readWorkouts());
    }
    if (request.uri.path == '/workouts' && request.method == 'POST') {
      final body = jsonDecode(
        await utf8.decoder.bind(request).join(),
      ) as Map<String, dynamic>;
      if (body['name'] is! String ||
          body['activity'] is! String ||
          body['minutes'] is! int ||
          (body['minutes'] as int) < 1 ||
          DateTime.tryParse(body['date']?.toString() ?? '') == null) {
        return await reply(request, 400, {'error': 'Invalid workout'});
      }
      final items = await readWorkouts();
      items.insert(0, body);
      await dataFile.writeAsString(jsonEncode(items));
      return await reply(request, 201, body);
    }
    return await reply(request, 404, {'error': 'Not found'});
  } catch (_) {
    return await reply(request, 400, {'error': 'Invalid request'});
  }
}

Future<List<dynamic>> readWorkouts() async {
  if (!await dataFile.exists()) {
    final today = DateTime.now();
    await dataFile.writeAsString(
      jsonEncode([
        {
          'id': 'demo-1',
          'name': 'Upper body',
          'activity': 'Bench press, overhead press, triceps',
          'minutes': 55,
          'date': today.toIso8601String(),
        },
        {
          'id': 'demo-2',
          'name': 'Leg day',
          'activity': 'Squats, Romanian deadlift, calves',
          'minutes': 65,
          'date': today.subtract(const Duration(days: 2)).toIso8601String(),
        },
        {
          'id': 'demo-3',
          'name': 'Recovery run',
          'activity': 'Easy run or walk',
          'minutes': 30,
          'date': today.subtract(const Duration(days: 4)).toIso8601String(),
        },
      ]),
    );
  }
  return jsonDecode(await dataFile.readAsString()) as List<dynamic>;
}

Future<void> reply(HttpRequest request, int status, Object? body) async {
  request.response.statusCode = status;
  if (body != null) {
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(body));
  }
  await request.response.close();
}
