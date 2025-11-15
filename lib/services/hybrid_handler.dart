// lib/services/hybrid_handler.dart
import 'package:witchcraft/models/tool.dart';
import 'package:witchcraft/models/spread.dart';
import 'sqlite_handler.dart';
import 'firebase_sync.dart';

class HybridHandler {
  static final HybridHandler instance = HybridHandler._internal();
  final DatabaseHelper _db = DatabaseHelper.instance;
  final FirestoreService _fs = FirestoreService.instance;

  HybridHandler._internal();

  // -----------------------------
  // TOOLS / FAVORITES
  // -----------------------------
  Future<void> saveTool(Tool tool) async {
    await _db.saveTool(tool);
    try {
      await _fs.saveTool(tool);
    } catch (e) {
      print('Error al sincronizar Tool en Firestore: $e');
    }
  }

  Future<void> updateFavorite(String toolId, bool favorit) async {
    await _db.updateToolFavorite(toolId, favorit);
    final tool = (await _db.getAllTools()).firstWhere((t) => t.id == toolId);
    try {
      await _fs.saveTool(tool);
    } catch (e) {
      print('Error al sincronizar favorito en Firestore: $e');
    }
  }

  Future<void> updateToolNotes(String toolId, List<String> notes) async {
    await _db.updateToolNotes(toolId, notes);
    final tool = (await _db.getAllTools()).firstWhere((t) => t.id == toolId);
    try {
      await _fs.saveTool(tool);
    } catch (e) {
      print('Error al sincronizar notas en Firestore: $e');
    }
  }

  Future<List<Tool>> getAllTools() async => _db.getAllTools();

  // -----------------------------
  // FAVORITES ONLY
  // -----------------------------
  Future<List<Tool>> getFavorites() async {
    final allTools = await _db.getAllTools();
    return allTools.where((t) => t.favorit).toList();
  }

  Future<void> syncFavorites() async {
    final favorites = await getFavorites();
    for (var tool in favorites) {
      try {
        await _fs.saveTool(tool);
      } catch (e) {
        print('Error al sincronizar favoritos en Firestore: $e');
      }
    }
  }

  // -----------------------------
  // SPREADS
  // -----------------------------
  Future<void> saveSpread(SpreadData spread) async {
    await _db.saveSpread(spread);
    try {
      await _fs.saveSpread(spread);
    } catch (e) {
      print('Error al sincronizar Spread en Firestore: $e');
    }
  }

  Future<void> updateSpread(SpreadData spread) async {
    await _db.updateSpread(spread);
    try {
      await _fs.saveSpread(spread);
    } catch (e) {
      print('Error al sincronizar Spread en Firestore: $e');
    }
  }

  Future<void> deleteSpread(String spreadId) async {
    await _db.deleteSpread(spreadId);
    try {
      await _fs.deleteSpread(spreadId);
    } catch (e) {
      print('Error al eliminar Spread en Firestore: $e');
    }
  }

  Future<List<SpreadData>> getAllSpreads() async => _db.getAllSpreads();

  // -----------------------------
  // SINCRONIZACIÓN COMPLETA
  // -----------------------------
  Future<void> syncAll() async {
    final tools = await _db.getAllTools();
    for (var t in tools) {
      await saveTool(t);
    }

    final spreads = await _db.getAllSpreads();
    for (var s in spreads) {
      await saveSpread(s);
    }
  }
}
