import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_tracker/data/repositories/auth_repository.dart';
import 'package:gym_tracker/data/repositories/local_repository.dart';
import 'package:gym_tracker/data/repositories/workout_repository.dart';
import 'package:gym_tracker/data/services/local_store.dart';
import 'package:gym_tracker/domain/services/photo_service.dart';
import 'package:gym_tracker/main.dart';
import 'package:gym_tracker/ui/auth/auth_view_model.dart';
import 'package:gym_tracker/ui/goals/goals_view_model.dart';
import 'package:gym_tracker/ui/nutrition/meals_view_model.dart';
import 'package:gym_tracker/ui/workouts/workouts_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_test.dart';

class FakePhoto implements PhotoService {
  @override
  Future<Null> pickPhoto() async => null;
}

class FailingPhoto implements PhotoService {
  @override
  Future<Null> pickPhoto() async => throw Exception('denied');
}

Future<void> showApp(WidgetTester tester,
    {bool signedIn = false,
    Locale? locale,
    FakeService? fakeService,
    PhotoService? photo}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final service = fakeService ?? FakeService();
  final store = PreferencesStore(prefs);
  final repo = CachedWorkoutRepository(service, store);
  final local = StoredLocalRepository(store);
  final auth = AuthViewModel(RemoteAuthRepository(service, repo));
  final workouts = WorkoutsViewModel(repo);
  if (signedIn) {
    await auth.signIn('demo', 'demo');
    await workouts.load(auth.token!);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<PhotoService>(create: (_) => photo ?? FakePhoto()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: workouts),
        ChangeNotifierProvider(create: (_) => GoalsViewModel(local)),
        ChangeNotifierProvider(create: (_) => MealsViewModel(local)),
      ],
      child: GymTrackerApp(auth: auth, locale: locale),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed out user sees login', (tester) async {
    await showApp(tester);
    expect(find.text('User'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });
  testWidgets('router opens workout by URL path', (tester) async {
    await showApp(tester, signedIn: true);
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leg day'));
    await tester.pumpAndSettle();
    expect(find.text('Squats'), findsOneWidget);
  });
  testWidgets('Polish translations appear', (tester) async {
    await showApp(tester, locale: const Locale('pl'));
    expect(find.text('Użytkownik'), findsOneWidget);
  });
  testWidgets('remote error without cache offers retry', (tester) async {
    final service = FakeService()..failLoad = true;
    await showApp(tester, signedIn: true, fakeService: service);
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load workouts.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
  testWidgets('empty workout list has a useful message', (tester) async {
    final service = FakeService()..items = [];
    await showApp(tester, signedIn: true, fakeService: service);
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('No workouts yet. Add your first one.'), findsOneWidget);
  });
  testWidgets('workout suggestion fills the form', (tester) async {
    await showApp(tester, signedIn: true);
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upper body'));
    expect(
      tester
          .widget<TextFormField>(
              find.widgetWithText(TextFormField, 'Workout name'))
          .controller!
          .text,
      'Upper body',
    );
  });
  testWidgets('user can add a personal goal', (tester) async {
    await showApp(tester, signedIn: true);
    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add goal'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Goal name'), 'Run 5 km');
    await tester.enterText(find.widgetWithText(TextFormField, 'Target'), '5');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Unit (kg, km, etc.)'), 'km');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Run 5 km'), findsOneWidget);
  });
  testWidgets('cached workouts show an offline banner', (tester) async {
    final service = FakeService();
    await showApp(tester, signedIn: true, fakeService: service);
    service.failLoad = true;
    final vm = Provider.of<WorkoutsViewModel>(
        tester.element(find.byType(NavigationBar)),
        listen: false);
    await vm.load('token');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('Offline: showing saved workouts'), findsOneWidget);
    expect(find.text('Leg day'), findsOneWidget);
  });
  testWidgets('failed photo picker keeps manual meal form', (tester) async {
    await showApp(tester, signedIn: true, photo: FailingPhoto());
    await tester.tap(find.text('Meals'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add meal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('still add the meal manually'), findsOneWidget);
    expect(find.text('Meal name'), findsOneWidget);
  });
  testWidgets('workouts remain usable at 200% text size', (tester) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue);
    await showApp(tester, signedIn: true);
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    expect(find.text('Leg day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('login controls meet tap target guideline', (tester) async {
    await showApp(tester);
    final semantics = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
  testWidgets('workout controls have labels', (tester) async {
    await showApp(tester, signedIn: true);
    await tester.tap(find.text('Workouts'));
    await tester.pumpAndSettle();
    final semantics = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
  testWidgets('login text meets contrast guideline', (tester) async {
    await showApp(tester);
    final semantics = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
}
