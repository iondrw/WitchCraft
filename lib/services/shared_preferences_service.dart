import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:witchcraft/models/spread.dart';

class SharedPreferencesService {
  final Logger logger = Logger();

  static const String _cardAmountKey = 'amount';
  static const String _titleSavesKey = 'titleSaves';
  static const String _descriptionSavesKey = 'descriptionSaves';
  static const String _spreadSavesKey = 'spreadSaves';
  static const String _favoritsKey = 'favorits';

  /// Cargar todas las preferencias
  Future<Map<String, dynamic>> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final cardAmount = prefs.getInt(_cardAmountKey) ?? 16;
    final titleSave = prefs.getString(_titleSavesKey) ?? '';
    final descriptionSave = prefs.getString(_descriptionSavesKey) ?? '';
    final favorits = prefs.getStringList(_favoritsKey);

    final spreadsStringList = prefs.getStringList(_spreadSavesKey) ?? [];

    // Decodificar spreads de forma segura
    final List<Map<String, dynamic>> spreadsData = spreadsStringList
        .map((s) {
          try {
            final decoded = jsonDecode(s);
            if (decoded is Map<String, dynamic>) {
              return decoded;
            } else {
              logger.e('El spread no es un Map válido: $s');
              return null;
            }
          } catch (e) {
            logger.e('Error decodificando spread: $e');
            return null;
          }
        })
        .where((element) => element != null)
        .cast<Map<String, dynamic>>()
        .toList();

    return {
      'amount': cardAmount,
      'titleSaves': titleSave,
      'descriptionSaves': descriptionSave,
      'favorits': favorits,
      'spreadSaves': spreadsData,
    };
  }

  Future<void> saveCardAmount(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cardAmountKey, amount);
    logger.d('DEBUG: cardAmount guardado: $amount');
  }

  Future<void> saveTitleSave(String title) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_titleSavesKey, title);
    logger.d('DEBUG: title guardado: $title');
  }

  Future<void> saveDescriptionSave(String description) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_descriptionSavesKey, description);
    logger.d('DEBUG: description guardado: $description');
  }

  /// Guardar tiradas (SpreadData) como JSON strings
  Future<void> saveCardList(List<String> spreadJsonList) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_spreadSavesKey, spreadJsonList);
  }

  Future<void> saveFavoritList(List<String> favs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritsKey, favs);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    logger.d('DEBUG: SharedPreferences limpiadas');
  }
}
