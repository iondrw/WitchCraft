// lib/providers/configuration_data.dart
import 'dart:async';
import 'package:flutter/material.dart';

import '../models/spread.dart';
import '../models/tool.dart';
import '../models/card.dart';
import '../services/sqlite_handler.dart';
import '../services/firebase_sync.dart';

class ConfigurationData extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final FirestoreService _fs = FirestoreService.instance;

  int _cardAmount = 3;
  int get cardAmount => _cardAmount;

  List<SpreadData> _spreads = [];
  List<SpreadData> get spreads => _spreads;

  List<Tool> _favorites = [];
  List<Tool> get favorites => _favorites;

  bool _initialized = false;
  bool get initialized => _initialized;

  ConfigurationData() {
    _init();
  }

  Future<void> _init() async {
    await _loadCardAmount();
    await _loadFromSqlite();
    try {
      await _syncFromFirestore();
    } catch (_) {}
    _initialized = true;
    notifyListeners();
  }

  // -----------------------------
  // CARD AMOUNT
  // -----------------------------
  Future<void> _loadCardAmount() async {
    final savedAmount = await _db.getCardAmount();
    if (savedAmount != null) {
      _cardAmount = savedAmount;
    }
  }

  Future<void> setCardAmount(int amount) async {
    _cardAmount = amount;
    await _db.saveCardAmount(amount);
    notifyListeners();
  }

  // -----------------------------
  // LOADERS
  // -----------------------------
  Future<void> _loadFromSqlite() async {
    _spreads = await _db.getAllSpreads();
    final allTools = await _db.getAllTools();
    _favorites = allTools.where((t) => t.favorit).toList();
    notifyListeners();
  }

  Future<void> _syncFromFirestore() async {
    final remoteSpreads = await _fs.fetchAllSpreads();
    for (final s in remoteSpreads) {
      await _db.saveSpread(s);
    }

    final remoteTools = await _fs.fetchAllTools();
    for (final t in remoteTools) {
      await _db.saveTool(t);
    }

    await _loadFromSqlite();
  }

  // -----------------------------
  // SPREAD OPERATIONS
  // -----------------------------
  Future<void> addSpread(SpreadData spread) async {
    await _db.saveSpread(spread);
    _spreads.add(spread);
    notifyListeners();
    try {
      await _fs.saveSpread(spread);
    } catch (_) {}
  }

  Future<void> editSpread(
    int index, {
    String? newTitle,
    String? newDescription,
    List<CardData>? newCards,
    List<String>? newNotes,
  }) async {
    if (index < 0 || index >= _spreads.length) return;

    final oldSpread = _spreads[index];
    final updatedSpread = SpreadData(
      id: oldSpread.id,
      title: newTitle ?? oldSpread.title,
      description:
          newDescription ??
          oldSpread.description, // <--- aquí se actualiza la descripción
      initialCards: newCards ?? oldSpread.cards,
      initialNotes: newNotes ?? oldSpread.notes,
    );

    await _db.updateSpread(updatedSpread);
    _spreads[index] = updatedSpread;
    notifyListeners();

    try {
      await _fs.saveSpread(updatedSpread);
    } catch (_) {}
  }

  Future<void> removeSpreadAt(int index) async {
    if (index < 0 || index >= _spreads.length) return;
    final id = _spreads[index].id;
    await _db.deleteSpread(id);
    _spreads.removeAt(index);
    notifyListeners();
    try {
      await _fs.deleteSpread(id);
    } catch (_) {}
  }

  // -----------------------------
  // FAVORITES / TOOLS
  // -----------------------------
  Future<void> addFavorite(Tool tool) async {
    tool.favorit = true;
    await _db.saveTool(tool);
    if (!_favorites.any((t) => t.id == tool.id)) _favorites.add(tool);
    notifyListeners();
    try {
      await _fs.saveTool(tool);
    } catch (_) {}
  }

  Future<void> removeFavorite(Tool tool) async {
    tool.favorit = false;
    await _db.saveTool(tool);
    _favorites.removeWhere((t) => t.id == tool.id);
    notifyListeners();
    try {
      await _fs.saveTool(tool);
    } catch (_) {}
  }

  Future<void> toggleFavorite(Tool tool) async {
    if (_favorites.any((t) => t.id == tool.id)) {
      await removeFavorite(tool);
    } else {
      await addFavorite(tool);
    }
  }

  Future<void> updateToolNotes(Tool tool, List<String> notes) async {
    tool.notes = notes;
    await _db.updateToolNotes(tool.id, notes);

    final idx = _favorites.indexWhere((t) => t.id == tool.id);
    if (idx >= 0) _favorites[idx] = tool;
    notifyListeners();

    try {
      await _fs.saveTool(tool);
    } catch (_) {}
  }

  // -----------------------------
  // SYNC HELPERS
  // -----------------------------
  Future<void> forceFullSync() async {
    for (final s in _spreads) {
      try {
        await _fs.saveSpread(s);
      } catch (_) {}
    }
    for (final t in _favorites) {
      try {
        await _fs.saveTool(t);
      } catch (_) {}
    }
    try {
      await _syncFromFirestore();
    } catch (_) {}
    notifyListeners();
  }
}
