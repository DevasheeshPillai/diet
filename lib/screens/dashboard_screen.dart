import 'db_debug_screen.dart';
import 'food_search_screen.dart';
import 'food_detail_screen.dart';
import 'package:flutter/material.dart';
// ...existing code...
import '../services/local_db_service.dart';
import '../models/meal_log.dart';
import '../models/food_item.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void _openFoodSearch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FoodSearchScreen()),
    );
    setState(() {
      _mealLogsFuture = LocalDbService().getMealLogsForDate(DateTime.now());
    });
  }
  late Future<List<MealLog>> _mealLogsFuture;

  @override
  void initState() {
    super.initState();
    _mealLogsFuture = LocalDbService().getMealLogsForDate(DateTime.now());
  }

  Future<void> _openFoodSearchForMeal(String mealType) async {
    final food = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FoodSearchScreen(returnSelected: true)),
    );
    if (food != null && food is Map<String, dynamic>) {
      // Show food detail page for confirmation/logging, pass mealType
      final didLog = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FoodDetailScreen(food: food, mealType: mealType),
        ),
      );
      if (didLog == true) {
        setState(() {
          _mealLogsFuture = LocalDbService().getMealLogsForDate(DateTime.now());
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final greeting = 'Hello Deva 👋';
    final dateStr = '${_weekday(today.weekday)}, ${today.day} ${_month(today.month)} ${today.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'DB Debug',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DbDebugScreen()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<MealLog>>(
        future: _mealLogsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final mealLogs = snapshot.data ?? [];
          // Group foods by meal type (for now, all are 'Other')
          final mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
          final Map<String, List<FoodItem>> meals = {
            for (var type in mealTypes) type: []
          };
          for (var log in mealLogs) {
            final type = mealTypes.contains(log.mealType) ? log.mealType : 'Other';
            meals[type] = [...(meals[type] ?? []), ...log.foods];
          }
          // Nutrition summary
          int totalCalories = 0, protein = 0, carbs = 0, fat = 0;
          for (var foods in meals.values) {
            for (var food in foods) {
              totalCalories += food.calories;
              protein += food.protein;
              carbs += food.carbs;
              fat += food.fat;
            }
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Greeting and Date
                Text(greeting, style: Theme.of(context).textTheme.headlineSmall),
                Text(dateStr, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),

                // 2. Activity Summary (placeholder, can be replaced with real data)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ActivityStat(icon: Icons.directions_walk, label: 'Steps', value: '--'),
                        _ActivityStat(icon: Icons.local_fire_department, label: 'Calories', value: '--'),
                        _ActivityStat(icon: Icons.timer, label: 'Active', value: '--'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Nutrition Summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nutrition Today', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('Calories: $totalCalories kcal'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _MacroBar(label: 'Protein', value: protein, max: 120, color: Colors.blue),
                            const SizedBox(width: 8),
                            _MacroBar(label: 'Carbs', value: carbs, max: 200, color: Colors.orange),
                            const SizedBox(width: 8),
                            _MacroBar(label: 'Fat', value: fat, max: 60, color: Colors.purple),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Meals Logged Today
                Text('Meals Logged Today', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...mealTypes.map((type) => _MealSection(
                  mealType: type,
                  items: meals[type] ?? [],
                  onAdd: () => _openFoodSearchForMeal(type),
                )),
                const SizedBox(height: 16),

                // 5. Quick Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // _QuickActionButton(icon: Icons.add, label: 'Add Meal', onTap: () => _addMeal('Other')),
                    _QuickActionButton(icon: Icons.search, label: 'Food DB', onTap: _openFoodSearch),
                    _QuickActionButton(icon: Icons.qr_code_scanner, label: 'Scan Label', onTap: () {}),
                    _QuickActionButton(icon: Icons.fastfood, label: 'Add Food', onTap: () {}),
                    _QuickActionButton(icon: Icons.sync, label: 'Sync', onTap: () {}),
                  ],
                ),
                const SizedBox(height: 16),

                // 6. Motivational Tip
                Card(
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_emotions, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(child: Text('Keep going!')), // Placeholder tip
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _weekday(int weekday) {
  const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  return days[(weekday - 1) % 7];
}

String _month(int month) {
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  return months[(month - 1) % 12];
}

class _ActivityStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ActivityStat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final Color color;
  const _MacroBar({required this.label, required this.value, required this.max, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$label: $value g', style: Theme.of(context).textTheme.bodySmall),
          LinearProgressIndicator(
            value: value / max,
            color: color,
            backgroundColor: color.withOpacity(0.2),
            minHeight: 8,
          ),
        ],
      ),
    );
  }
}

class _MealSection extends StatelessWidget {
  final String mealType;
  final List<FoodItem> items;
  final VoidCallback onAdd;
  const _MealSection({required this.mealType, required this.items, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(mealType),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'Add $mealType',
              onPressed: onAdd,
            ),
          ],
        ),
        initiallyExpanded: false,
        children: items.isEmpty
            ? [const ListTile(title: Text('No items'))]
            : items.map((item) => ListTile(
                title: Text(item.name),
                subtitle: Text('${item.protein}g P / ${item.carbs}g C / ${item.fat}g F'),
                trailing: Text('${item.calories} kcal'),
              )).toList(),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Ink(
          decoration: const ShapeDecoration(
            color: Colors.deepPurple,
            shape: CircleBorder(),
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
