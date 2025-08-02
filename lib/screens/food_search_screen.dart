import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'food_detail_screen.dart';


class FoodSearchScreen extends StatefulWidget {
  final bool returnSelected;
  const FoodSearchScreen({super.key, this.returnSelected = false});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  List<Map<String, dynamic>> _results = [];
  String _query = '';
  Database? _db;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _initDb();
  }

  Future<void> _initDb() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, 'food_data.db');
    // Always overwrite the local DB with the asset version (for development)
    final data = await rootBundle.load('assets/food_data.db');
    final bytes = data.buffer.asUint8List();
    await File(path).writeAsBytes(bytes, flush: true);
    _db = await openDatabase(path, readOnly: true);
  }

  Future<void> _onSearch(String value) async {
    setState(() {
      _query = value;
      _loading = true;
    });
    if (value.isEmpty) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }
    try {
      if (_db == null) {
        await _initDb();
      }
      if (_db == null) {
        throw Exception('Database not initialized');
      }
      final results = await _db!.query(
        'food_nutrients',
        where: 'LOWER(food_name) LIKE ?',
        whereArgs: ['%${value.toLowerCase()}%'],
        limit: 30,
      );
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _results = [];
        _loading = false;
      });
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error searching foods: $e')),
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Food')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search food',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _onSearch(v),
            ),
            const SizedBox(height: 16),
            if (_query.isNotEmpty)
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _results.isEmpty
                        ? const Center(child: Text('No match found'))
                        : ListView.builder(
                            itemCount: _results.length,
                            itemBuilder: (context, idx) {
                              final food = _results[idx];
                              return Card(
                                child: ListTile(
                                  title: Text(food['food_name'] ?? ''),
                                  subtitle: Text('Code: ${food['food_code'] ?? '-'}'),
                                  onTap: () {
                                    if (widget.returnSelected) {
                                      Navigator.pop(context, food);
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => FoodDetailScreen(food: food),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          ),
              ),
          ],
        ),
      ),
    );
  }
}
