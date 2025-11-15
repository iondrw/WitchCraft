import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;

// Clase para manejar la fase lunar
class MoonData {
  final String fase;

  MoonData({required this.fase});

  factory MoonData.fromJson(Map<String, dynamic> json) {
    return MoonData(fase: json['moon_phase'] ?? 'Full Moon');
  }
}

// Función para obtener la fase lunar desde la API
Future<MoonData> obtenerFaseLunar(double lat, double lon) async {
  final apiKey = 'bc635d19665841c3895182101251511';
  final fecha = DateTime.now().toIso8601String().substring(0, 10);
  final url = Uri.parse(
    'http://api.weatherapi.com/v1/astronomy.json?key=$apiKey&q=$lat,$lon&dt=$fecha',
  );

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return MoonData.fromJson(data['astronomy']['astro']);
  } else {
    throw Exception('Error al obtener fase lunar');
  }
}

// Función opcional para cargar fases desde JSON local
Future<Map<String, Map<String, String>>> cargarFases() async {
  final jsonStr = await rootBundle.loadString('assets/moon_phases.json');
  final data = jsonDecode(jsonStr) as Map<String, dynamic>;
  return data.map(
    (key, value) => MapEntry(key, Map<String, String>.from(value as Map)),
  );
}
