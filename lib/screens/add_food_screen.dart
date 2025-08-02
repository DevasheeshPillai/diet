import 'food_search_screen.dart';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../models/meal_log.dart';
import '../services/local_db_service.dart';

class AddFoodScreen extends StatefulWidget {
  const AddFoodScreen({super.key});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  void _openFoodSearch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FoodSearchScreen()),
    );
  }
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Food Added'),
          content: Text(
              'Added: ${_nameController.text}\nCalories: ${_caloriesController.text}, Protein: ${_proteinController.text}, Carbs: ${_carbsController.text}, Fat: ${_fatController.text}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
            final food = FoodItem(
                name: _nameController.text,
                calories: int.parse(_caloriesController.text),
                protein: int.parse(_proteinController.text),
                carbs: int.parse(_carbsController.text),
                fat: int.parse(_fatController.text),
            );
            final mealLog = MealLog(
                date: DateTime.now(),
                foods: [food],
                mealType: 'Other',
            );
            await LocalDbService().addMealLog(mealLog);
            if (!mounted) return;
            _formKey.currentState!.reset();
            _nameController.clear();
            _caloriesController.clear();
            _proteinController.clear();
            _carbsController.clear();
            _fatController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Food')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _openFoodSearch,
              icon: const Icon(Icons.search),
              label: const Text('Search Food Database'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Food Name'),
                      validator: (value) => value == null || value.isEmpty ? 'Enter food name' : null,
                    ),
                    TextFormField(
                      controller: _caloriesController,
                      decoration: const InputDecoration(labelText: 'Calories'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'Enter calories' : null,
                    ),
                    TextFormField(
                      controller: _proteinController,
                      decoration: const InputDecoration(labelText: 'Protein (g)'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'Enter protein' : null,
                    ),
                    TextFormField(
                      controller: _carbsController,
                      decoration: const InputDecoration(labelText: 'Carbs (g)'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'Enter carbs' : null,
                    ),
                    TextFormField(
                      controller: _fatController,
                      decoration: const InputDecoration(labelText: 'Fat (g)'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'Enter fat' : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Add Food'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
