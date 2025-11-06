import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class SharedPreferencesService {
  var logger = Logger();

  static const String _cardAmount = 'amount';
  Future<Map<String, dynamic>> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    final cardAmount = prefs.getInt(_cardAmount) ?? 16;

    return {'amount': cardAmount};
  }

  Future<void> saveCardAmount(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cardAmount, amount);
    logger.d('DEBUG: cardAmount guardado: $amount');
  }

  share1dPreferencesService() {}
}
