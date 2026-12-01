import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/local_repository.dart';
import 'data/repositories/workout_repository.dart';
import 'data/services/gym_service.dart';
import 'data/services/local_store.dart';
import 'data/services/photo_service.dart';
import 'domain/services/photo_service.dart';
import 'l10n/generated/app_localizations.dart';
import 'router.dart';
import 'ui/auth/auth_view_model.dart';
import 'ui/goals/goals_view_model.dart';
import 'ui/nutrition/meals_view_model.dart';
import 'ui/workouts/workouts_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8080',
  );
  final service = HttpGymService(apiUrl, http.Client());
  final store = PreferencesStore(prefs);
  final repository = CachedWorkoutRepository(service, store);
  final local = StoredLocalRepository(store);
  final auth = AuthViewModel(RemoteAuthRepository(service, repository));
  runApp(
    MultiProvider(
      providers: [
        Provider<PhotoService>(create: (_) => GalleryPhotoService()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => WorkoutsViewModel(repository)),
        ChangeNotifierProvider(create: (_) => GoalsViewModel(local)),
        ChangeNotifierProvider(create: (_) => MealsViewModel(local)),
      ],
      child: GymTrackerApp(auth: auth),
    ),
  );
}

class GymTrackerApp extends StatefulWidget {
  const GymTrackerApp({super.key, required this.auth, this.locale});
  final AuthViewModel auth;
  final Locale? locale;

  @override
  State<GymTrackerApp> createState() => _GymTrackerAppState();
}

class _GymTrackerAppState extends State<GymTrackerApp> {
  late final router = createRouter(widget.auth);

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Gym Tracker',
        debugShowCheckedModeBanner: false,
        locale: widget.locale,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B4D)),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF176B4D),
            brightness: Brightness.dark,
          ),
        ),
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      );
}
