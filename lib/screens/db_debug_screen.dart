import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:io';

class DbDebugScreen extends StatefulWidget {
  const DbDebugScreen({super.key});

  @override
  State<DbDebugScreen> createState() => _DbDebugScreenState();
}

class _DbDebugScreenState extends State<DbDebugScreen> {
  List<String> _tables1 = [];
  List<String> _tables2 = [];
  Map<String, int> _rowCounts1 = {};
  Map<String, int> _rowCounts2 = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _inspectDbs();
  }

  Future<void> _inspectDbs() async {
    try {
      final db1 = await _openAssetDb('assets/food_data.db', 'food_data.db');
      final db2 = await _openAssetDb('assets/indian_foods_ifct.sqlite', 'indian_foods_ifct.sqlite');
      final tables1 = await db1.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      final tables2 = await db2.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      setState(() {
        _tables1 = tables1.map((e) => e['name'] as String).toList();
        _tables2 = tables2.map((e) => e['name'] as String).toList();
      });
      for (final t in _tables1) {
        final count = Sqflite.firstIntValue(await db1.rawQuery('SELECT COUNT(*) FROM $t')) ?? 0;
        setState(() { _rowCounts1[t] = count; });
      }
      for (final t in _tables2) {
        final count = Sqflite.firstIntValue(await db2.rawQuery('SELECT COUNT(*) FROM $t')) ?? 0;
        setState(() { _rowCounts2[t] = count; });
      }
      await db1.close();
      await db2.close();
    } catch (e) {
      setState(() { _error = e.toString(); });
    }
  }

  Future<Database> _openAssetDb(String assetPath, String dbName) async {
    final dbDir = await getDatabasesPath();
    final path = join(dbDir, dbName);
    if (!File(path).existsSync()) {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      await File(path).writeAsBytes(bytes, flush: true);
    }
    return openDatabase(path, readOnly: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DB Debug')),
      body: _error != null
          ? Center(child: Text('Error: $_error'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('food_data.db'),
                ..._tables1.map((t) => ListTile(
                      title: Text(t),
                      trailing: Text('${_rowCounts1[t] ?? '-'} rows'),
                    )),
                const Divider(),
                const Text('indian_foods_ifct.sqlite'),
                ..._tables2.map((t) => ListTile(
                      title: Text(t),
                      trailing: Text('${_rowCounts2[t] ?? '-'} rows'),
                    )),
              ],
            ),
    );
  }
}
