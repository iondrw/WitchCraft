// lib/services/database_helper.dart
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/spread.dart';
import '../models/card.dart';
import '../models/tool.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _db;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'witchcraft.db');

    return await openDatabase(
      path,
      version: 2, // subir versión para incluir settings
      onCreate: _createTables,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE settings(
              key TEXT PRIMARY KEY,
              value INTEGER
            )
          ''');
        }
      },
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Spreads (metadatos)
    await db.execute('''
      CREATE TABLE spreads(
        id TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        notes TEXT
      )
    ''');

    // Cards that belong to spreads
    await db.execute('''
      CREATE TABLE spread_cards(
        id TEXT PRIMARY KEY,
        spread_id TEXT,
        imagePath TEXT,
        title TEXT,
        description TEXT,
        notes TEXT
      )
    ''');

    // Tools / favorites
    await db.execute('''
      CREATE TABLE tools(
        id TEXT PRIMARY KEY,
        itemId TEXT,
        title TEXT,
        description TEXT,
        imagePath TEXT,
        favorit INTEGER DEFAULT 0,
        notes TEXT
      )
    ''');

    // Settings
    await db.execute('''
      CREATE TABLE settings(
        key TEXT PRIMARY KEY,
        value INTEGER
      )
    ''');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _db = null;
  }

  // -----------------------
  // TOOLS
  // -----------------------

  Future<void> saveTool(Tool tool) async {
    final db = await database;
    await db.insert('tools', {
      'id': tool.id,
      'itemId': tool.itemId,
      'title': tool.title,
      'description': tool.description,
      'imagePath': tool.imagePath,
      'favorit': tool.favorit ? 1 : 0,
      'notes': jsonEncode(tool.notes),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Tool>> getAllTools() async {
    final db = await database;
    final rows = await db.query('tools');
    return rows.map((r) {
      return Tool.fromMap({
        'id': r['id'],
        'itemId': r['itemId'],
        'title': r['title'],
        'description': r['description'],
        'imagePath': r['imagePath'],
        'favorit': r['favorit'],
        'notes': r['notes'] != null ? jsonDecode(r['notes'] as String) : [],
      });
    }).toList();
  }

  Future<void> updateToolFavorite(String toolId, bool favorit) async {
    final db = await database;
    await db.update(
      'tools',
      {'favorit': favorit ? 1 : 0},
      where: 'id = ?',
      whereArgs: [toolId],
    );
  }

  Future<void> updateToolNotes(String toolId, List<String> notes) async {
    final db = await database;
    await db.update(
      'tools',
      {'notes': jsonEncode(notes)},
      where: 'id = ?',
      whereArgs: [toolId],
    );
  }

  Future<void> deleteTool(String toolId) async {
    final db = await database;
    await db.delete('tools', where: 'id = ?', whereArgs: [toolId]);
  }

  // -----------------------
  // SPREADS
  // -----------------------

  Future<void> saveSpread(SpreadData spread) async {
    final db = await database;

    // Spread meta
    await db.insert('spreads', {
      'id': spread.id,
      'title': spread.title,
      'description': spread.description,
      'notes': jsonEncode(spread.notes),
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    // Cards
    for (final c in spread.cards) {
      await db.insert('spread_cards', {
        'id': c.id,
        'spread_id': spread.id,
        'imagePath': c.imagePath,
        'title': c.title,
        'description': c.description,
        'notes': jsonEncode(c.notes),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<List<SpreadData>> getAllSpreads() async {
    final db = await database;
    final spreadsRows = await db.query('spreads', orderBy: 'title');

    final List<SpreadData> result = [];
    for (final s in spreadsRows) {
      final spreadId = s['id'] as String;
      final cardRows = await db.query(
        'spread_cards',
        where: 'spread_id = ?',
        whereArgs: [spreadId],
      );

      final cards = cardRows.map((c) {
        return CardData.fromMap({
          'id': c['id'],
          'imagePath': c['imagePath'],
          'title': c['title'],
          'description': c['description'],
          'notes': c['notes'] != null
              ? List<String>.from(jsonDecode(c['notes'] as String))
              : [],
        });
      }).toList();

      final notes = s['notes'] != null
          ? List<String>.from(jsonDecode(s['notes'] as String))
          : <String>[];

      result.add(
        SpreadData(
          id: spreadId,
          title: s['title'] as String? ?? '',
          description: s['description'] as String? ?? '',
          initialCards: cards,
          initialNotes: notes,
        ),
      );
    }

    return result;
  }

  Future<void> updateSpread(SpreadData spread) async {
    final db = await database;

    await db.update(
      'spreads',
      {
        'title': spread.title,
        'description': spread.description,
        'notes': jsonEncode(spread.notes),
      },
      where: 'id = ?',
      whereArgs: [spread.id],
    );

    await db.delete(
      'spread_cards',
      where: 'spread_id = ?',
      whereArgs: [spread.id],
    );

    for (final c in spread.cards) {
      await db.insert('spread_cards', {
        'id': c.id,
        'spread_id': spread.id,
        'imagePath': c.imagePath,
        'title': c.title,
        'description': c.description,
        'notes': jsonEncode(c.notes),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> deleteSpread(String spreadId) async {
    final db = await database;
    await db.delete(
      'spread_cards',
      where: 'spread_id = ?',
      whereArgs: [spreadId],
    );
    await db.delete('spreads', where: 'id = ?', whereArgs: [spreadId]);
  }

  // -----------------------
  // SETTINGS
  // -----------------------

  Future<void> saveCardAmount(int amount) async {
    final db = await database;
    await db.insert('settings', {
      'key': 'cardAmount',
      'value': amount,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int?> getCardAmount() async {
    final db = await database;
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['cardAmount'],
    );
    if (rows.isNotEmpty) return rows.first['value'] as int?;
    return null;
  }
}
