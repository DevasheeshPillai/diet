import 'package:flutter/material.dart';
import '../services/local_db_service.dart';
import '../models/food_item.dart';
import '../models/meal_log.dart';

class FoodDetailScreen extends StatefulWidget {
  final Map<String, dynamic> food;
  final String? mealType;
  const FoodDetailScreen({super.key, required this.food, this.mealType});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  double _quantity = 100.0;
  String _unit = 'g';
  final List<String> _units = ['g', 'ml', 'pieces'];
// For demo: add per-piece gram mapping for some foods
  double get _pieceWeight {
    final name = (widget.food['food_name'] ?? '').toString().toLowerCase();
    if (name.contains('egg')) return 50.0;
    if (name.contains('chicken')) return 100.0;
    if (name.contains('peanut')) return 1.0; // 1 peanut ~1g
    if (name.contains('chana dal') || name.contains('kabuli chana') || name.contains('mung bean') || name.contains('besan')) return 10.0; // 1 tbsp dry ~10g
    return 1.0; // fallback
  }

  // Expanded list of nutrients and metadata to display
  final List<Map<String, String>> _nutrients = [
    {"col": "energy_kcal", "label": "Energy", "unit": "kcal"},
    {"col": "carb_g", "label": "Carbohydrate", "unit": "g"},
    {"col": "protein_g", "label": "Protein", "unit": "g"},
    {"col": "fat_g", "label": "Fat", "unit": "g"},
    {"col": "freesugar_g", "label": "Free Sugar", "unit": "g"},
    {"col": "fibre_g", "label": "Fibre", "unit": "g"},
    {"col": "sfa_mg", "label": "Saturated Fat", "unit": "mg"},
    {"col": "mufa_mg", "label": "MUFA", "unit": "mg"},
    {"col": "pufa_mg", "label": "PUFA", "unit": "mg"},
    {"col": "cholesterol_mg", "label": "Cholesterol", "unit": "mg"},
    {"col": "calcium_mg", "label": "Calcium", "unit": "mg"},
    {"col": "phosphorus_mg", "label": "Phosphorus", "unit": "mg"},
    {"col": "magnesium_mg", "label": "Magnesium", "unit": "mg"},
    {"col": "sodium_mg", "label": "Sodium", "unit": "mg"},
    {"col": "potassium_mg", "label": "Potassium", "unit": "mg"},
    {"col": "iron_mg", "label": "Iron", "unit": "mg"},
    {"col": "copper_mg", "label": "Copper", "unit": "mg"},
    {"col": "selenium_ug", "label": "Selenium", "unit": "µg"},
    {"col": "chromium_mg", "label": "Chromium", "unit": "mg"},
    {"col": "manganese_mg", "label": "Manganese", "unit": "mg"},
    {"col": "molybdenum_mg", "label": "Molybdenum", "unit": "mg"},
    {"col": "zinc_mg", "label": "Zinc", "unit": "mg"},
    {"col": "iodine_ug", "label": "Iodine", "unit": "µg"},
    {"col": "fluoride_mg", "label": "Fluoride", "unit": "mg"},
    {"col": "vita_ug", "label": "Vitamin A", "unit": "µg"},
    {"col": "vite_mg", "label": "Vitamin E", "unit": "mg"},
    {"col": "vitd2_ug", "label": "Vitamin D2", "unit": "µg"},
    {"col": "vitd3_ug", "label": "Vitamin D3", "unit": "µg"},
    {"col": "vitd_total_ug", "label": "Vitamin D (total)", "unit": "µg"},
    {"col": "vitk1_ug", "label": "Vitamin K1", "unit": "µg"},
    {"col": "vitk2_ug", "label": "Vitamin K2", "unit": "µg"},
    {"col": "folate_ug", "label": "Folate", "unit": "µg"},
    {"col": "vitb1_mg", "label": "Vitamin B1", "unit": "mg"},
    {"col": "vitb2_mg", "label": "Vitamin B2", "unit": "mg"},
    {"col": "vitb3_mg", "label": "Vitamin B3", "unit": "mg"},
    {"col": "vitb5_mg", "label": "Vitamin B5", "unit": "mg"},
    {"col": "vitb6_mg", "label": "Vitamin B6", "unit": "mg"},
    {"col": "vitb7_ug", "label": "Biotin (B7)", "unit": "µg"},
    {"col": "vitb9_ug", "label": "Vitamin B9", "unit": "µg"},
    {"col": "vitb12_ug", "label": "Vitamin B12", "unit": "µg"},
    {"col": "choline_mg", "label": "Choline", "unit": "mg"},
    {"col": "biotin_ug", "label": "Biotin", "unit": "µg"},
    {"col": "pantothenic_acid_mg", "label": "Pantothenic Acid (B5)", "unit": "mg"},
    {"col": "vitc_mg", "label": "Vitamin C", "unit": "mg"},
    {"col": "carotenoids_ug", "label": "Carotenoids", "unit": "µg"},
    {"col": "density_g_per_ml", "label": "Density (g/ml)", "unit": "g/ml"},
    {"col": "piece_weight_g", "label": "Piece Weight", "unit": "g"},
  ];

  Map<String, double> _calculateMacros() {
    // All values are per 100g
    double grams = _quantity;
    if (_unit == 'pieces') {
      grams = _quantity * _pieceWeight;
    } else if (_unit == 'ml') {
      grams = _quantity; // For most foods, 1ml ≈ 1g. Adjust if needed.
    }
    final factor = grams / 100.0;
    final macros = <String, double>{};
    for (final n in _nutrients) {
      final col = n["col"]!;
      final val = widget.food[col];
      if (val is num) {
        macros[col] = val * factor;
      }
    }
    return macros;
  }

  void _logMeal() async {
    final macros = _calculateMacros();
    final food = FoodItem(
      name: widget.food['food_name'] ?? '',
      calories: (macros['energy_kcal'] ?? 0).round(),
      protein: (macros['protein_g'] ?? 0).round(),
      carbs: (macros['carb_g'] ?? 0).round(),
      fat: (macros['fat_g'] ?? 0).round(),
    );
    final mealLog = MealLog(
      date: DateTime.now(),
      foods: [food],
      mealType: widget.mealType ?? 'Other',
    );
    await LocalDbService().addMealLog(mealLog);
    if (!mounted) return;
    Navigator.pop(context, true); // Indicate log success
  }

  @override
  Widget build(BuildContext context) {
    final macros = _calculateMacros();
    return Scaffold(
      appBar: AppBar(title: Text(widget.food['food_name'] ?? 'Food Detail')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                // Metadata section
                if (widget.food['food_group'] != null)
                  Text('Group: ${widget.food['food_group']}', style: Theme.of(context).textTheme.bodyMedium),
                if (widget.food['brand_name'] != null)
                  Text('Brand: ${widget.food['brand_name']}', style: Theme.of(context).textTheme.bodyMedium),
                if (widget.food['description'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Text(widget.food['description'], style: Theme.of(context).textTheme.bodySmall),
                  ),
                if (widget.food['image_url'] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Image.network(widget.food['image_url'], height: 120, fit: BoxFit.contain),
                  ),
                Row(
                  children: [
                    const Text('Amount:'),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 80,
                      child: TextFormField(
                        initialValue: _quantity.toStringAsFixed(0),
                        decoration: InputDecoration(labelText: _unit),
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          setState(() {
                            _quantity = double.tryParse(val) ?? _quantity;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _unit,
                      items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _unit = val);
                      },
                    ),
                    if (_unit == 'pieces')
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text('(1 piece ≈ ${_pieceWeight.toStringAsFixed(0)}g)', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Nutrients (for ${_unit == 'pieces' ? '$_quantity piece(s) ≈ ${(_quantity * _pieceWeight).toStringAsFixed(0)}g' : '$_quantity $_unit'}):', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ..._nutrients.map((n) {
                  final col = n["col"]!;
                  final label = n["label"]!;
                  final unit = n["unit"]!;
                  final val = macros[col];
                  if (val == null) return const SizedBox.shrink();
                  return Text('$label: ${val.toStringAsFixed(2)} $unit');
                }),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: _logMeal,
                    child: const Text('Log Meal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}


