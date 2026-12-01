class Meal {
  const Meal({required this.name, required this.calories, this.photo});
  final String name;
  final int calories;
  final String? photo;

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        name: json['name'] as String,
        calories: json['calories'] as int,
        photo: json['photo'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'calories': calories,
        'photo': photo,
      };
}
