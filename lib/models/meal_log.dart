import 'food_item.dart';

class MealLog {
  final DateTime date;
  final List<FoodItem> foods;
  final String mealType;

  MealLog({required this.date, required this.foods, required this.mealType});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'foods': foods.map((f) => f.toJson()).toList(),
        'mealType': mealType,
      };

  factory MealLog.fromJson(Map<String, dynamic> json) => MealLog(
        date: DateTime.parse(json['date']),
        foods: (json['foods'] as List)
            .map((f) => FoodItem.fromJson(f))
            .toList(),
        mealType: json['mealType'] ?? 'Other',
      );
}
