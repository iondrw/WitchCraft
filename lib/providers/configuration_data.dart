import 'package:flutter/material.dart';

import 'package:logger/logger.dart';
import 'package:witchcraft/services/shared_preferences_service.dart';

class ConfigurationData extends ChangeNotifier {
  int _cardAmount = 1;
  int get cardAmount => _cardAmount;

  final SharedPreferencesService _prefsService;

  List<Color> availableColors = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.black,
  ];

  ConfigurationData(this._prefsService) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final data = await _prefsService.loadPreferences();
    _cardAmount = data['amount'] ?? 1;

    notifyListeners();
    var logger = Logger();
    logger.d('ConfigurationData loaded - amount: $_cardAmount');
  }

  void setCardAmount(int newAmount) {
    if (_cardAmount != newAmount) {
      _cardAmount = newAmount;
      _prefsService.saveCardAmount(newAmount);
      notifyListeners();
    }
  }
}
