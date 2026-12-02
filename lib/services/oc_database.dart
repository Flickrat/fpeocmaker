import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class OcDatabase {
  OcDatabase._();
  static final OcDatabase instance = OcDatabase._();

  static const _webKey = 'oc_characters_web';
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'oc_avatar_maker.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE oc_characters(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            imagePath TEXT NOT NULL,
            isFavorite INTEGER NOT NULL DEFAULT 0,
            createdAt INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<OcCharacter>> _readWebList() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .whereType<Map<String, dynamic>>()
        .map(OcCharacter.fromMap)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _writeWebList(List<OcCharacter> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _webKey,
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }

  Future<int> insertCharacter(OcCharacter character) async {
    if (kIsWeb) {
      final list = await _readWebList();
      final nextId =
          list.fold<int>(0, (maxId, e) => (e.id ?? 0) > maxId ? e.id! : maxId) +
              1;
      list.insert(0, character.copyWith(id: nextId));
      await _writeWebList(list);
      return nextId;
    }
    final db = await database;
    return db.insert('oc_characters', character.toMap());
  }

  Future<List<OcCharacter>> getAllCharacters() async {
    if (kIsWeb) return _readWebList();
    final db = await database;
    final rows = await db.query('oc_characters', orderBy: 'createdAt DESC');
    return rows.map(OcCharacter.fromMap).toList();
  }

  Future<List<OcCharacter>> getFavoriteCharacters() async {
    if (kIsWeb) {
      final list = await _readWebList();
      return list.where((e) => e.isFavorite).toList();
    }
    final db = await database;
    final rows = await db.query(
      'oc_characters',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'createdAt DESC',
    );
    return rows.map(OcCharacter.fromMap).toList();
  }

  Future<OcCharacter?> getById(int id) async {
    if (kIsWeb) {
      final list = await _readWebList();
      for (final item in list) {
        if (item.id == id) return item;
      }
      return null;
    }
    final db = await database;
    final rows = await db.query(
      'oc_characters',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return OcCharacter.fromMap(rows.first);
  }

  Future<void> toggleFavorite(int id, bool isFavorite) async {
    if (kIsWeb) {
      final list = await _readWebList();
      final updated = list
          .map((e) => e.id == id ? e.copyWith(isFavorite: isFavorite) : e)
          .toList();
      await _writeWebList(updated);
      return;
    }
    final db = await database;
    await db.update(
      'oc_characters',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteCharacter(int id) async {
    if (kIsWeb) {
      final list = await _readWebList();
      list.removeWhere((e) => e.id == id);
      await _writeWebList(list);
      return;
    }
    final db = await database;
    await db.delete('oc_characters', where: 'id = ?', whereArgs: [id]);
  }
}
