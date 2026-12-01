class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.activity,
    required this.minutes,
    required this.date,
  });

  final String id;
  final String name;
  final String activity;
  final int minutes;
  final DateTime date;

  Workout copyWith(
          {String? name, String? activity, int? minutes, DateTime? date}) =>
      Workout(
        id: id,
        name: name ?? this.name,
        activity: activity ?? this.activity,
        minutes: minutes ?? this.minutes,
        date: date ?? this.date,
      );

  factory Workout.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final activity = json['activity'];
    final minutes = json['minutes'];
    final date = json['date'];
    if (id is! String ||
        name is! String ||
        activity is! String ||
        minutes is! int ||
        minutes < 1 ||
        date is! String) {
      throw const FormatException('Invalid workout');
    }
    return Workout(
      id: id,
      name: name,
      activity: activity,
      minutes: minutes,
      date: DateTime.parse(date),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'activity': activity,
        'minutes': minutes,
        'date': date.toIso8601String(),
      };
}
