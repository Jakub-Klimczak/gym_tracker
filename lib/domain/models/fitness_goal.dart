class FitnessGoal {
  const FitnessGoal({
    required this.id,
    required this.title,
    required this.current,
    required this.target,
    required this.unit,
  });

  final String id;
  final String title;
  final double current;
  final double target;
  final String unit;

  double get progress =>
      target <= 0 ? 0 : (current / target).clamp(0, 1).toDouble();

  FitnessGoal copyWith(
          {String? title, double? current, double? target, String? unit}) =>
      FitnessGoal(
        id: id,
        title: title ?? this.title,
        current: current ?? this.current,
        target: target ?? this.target,
        unit: unit ?? this.unit,
      );

  factory FitnessGoal.fromJson(Map<String, dynamic> json) => FitnessGoal(
        id: json['id'] as String,
        title: json['title'] as String,
        current: (json['current'] as num).toDouble(),
        target: (json['target'] as num).toDouble(),
        unit: json['unit'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'current': current,
        'target': target,
        'unit': unit,
      };
}
