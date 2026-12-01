import 'models/workout.dart';

int weeklyCount(List<Workout> items, DateTime now) {
  final start = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: now.weekday - 1));
  final end = start.add(const Duration(days: 7));
  return items
      .where((w) => !w.date.isBefore(start) && w.date.isBefore(end))
      .length;
}
