import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import 'people.dart';

/// Penyimpanan lokal SQLite. Satu tabel `app_state(key, value)`; tiap
/// controller menyimpan snapshot JSON-nya sendiri di bawah satu key.
class LocalDb {
  LocalDb._();

  static Database? _db;
  static final Map<String, Timer> _timers = {};

  /// Panggil sekali di `main()` sebelum `runApp`. Jika gagal (mis. platform
  /// tidak didukung), aplikasi tetap jalan tanpa penyimpanan.
  static Future<void> init() async {
    try {
      final dir = await getDatabasesPath();
      _db = await openDatabase(
        '$dir/splitmate.db',
        version: 1,
        onCreate: (db, _) => db.execute(
            'CREATE TABLE app_state(key TEXT PRIMARY KEY, value TEXT NOT NULL)'),
      );
    } catch (e) {
      debugPrint('LocalDb.init gagal: $e');
    }
  }

  static Future<Map<String, dynamic>?> read(String key) async {
    final db = _db;
    if (db == null) return null;
    try {
      final rows =
          await db.query('app_state', where: 'key = ?', whereArgs: [key]);
      if (rows.isEmpty) return null;
      return jsonDecode(rows.first['value']! as String) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('LocalDb.read($key) gagal: $e');
      return null;
    }
  }

  /// Simpan dengan debounce 300 ms supaya ketikan beruntun tidak menulis terus.
  static void save(String key, Map<String, dynamic> Function() snapshot) {
    if (_db == null) return;
    _timers[key]?.cancel();
    _timers[key] = Timer(const Duration(milliseconds: 300), () async {
      try {
        await _db!.insert(
          'app_state',
          {'key': key, 'value': jsonEncode(snapshot())},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } catch (e) {
        debugPrint('LocalDb.save($key) gagal: $e');
      }
    });
  }
}

Map<String, dynamic> personToJson(Person p) => {
      'id': p.id,
      'name': p.name,
      'color': p.color.value,
      'subtitle': p.subtitle,
    };

Person personFromJson(Map<String, dynamic> j) => Person(
      id: j['id'] as String,
      name: j['name'] as String,
      color: Color(j['color'] as int),
      subtitle: j['subtitle'] as String?,
    );
