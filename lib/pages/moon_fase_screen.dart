import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import '../providers/location_service.dart'; // obtenerUbicacion
import '../services/moon_api.dart'; // MoonData, obtenerFaseLunar

class MoonFasePage extends StatefulWidget {
  const MoonFasePage({super.key});

  @override
  State<MoonFasePage> createState() => _MoonFasePageState();
}

class _MoonFasePageState extends State<MoonFasePage> {
  String fase = 'Cargando...';
  String recomendacion = '';
  String imagenPath = 'assets/5.png';
  Map<String, dynamic> fasesInfo = {};

  @override
  void initState() {
    super.initState();
    _cargarFasesJSON().then((_) => _cargarFaseLunar());
  }

  Future<void> _cargarFasesJSON() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/moon_phases.json');
      if (!mounted) return; // <- proteccion
      setState(() {
        fasesInfo = jsonDecode(jsonStr);
      });
    } catch (e) {
      print('Error cargando JSON de fases: $e');
    }
  }

  Future<void> _cargarFaseLunar() async {
    try {
      Position pos = await obtenerUbicacion();
      MoonData data = await obtenerFaseLunar(pos.latitude, pos.longitude);

      if (!mounted) return; // <- proteccion
      setState(() {
        fase = data.fase;
        recomendacion =
            fasesInfo[data.fase]?['recomendacion'] ?? 'Disfruta la luna!';
        imagenPath = fasesInfo[data.fase]?['imagen'] ?? 'assets/5.png';
      });
    } catch (e) {
      if (!mounted) return; // <- proteccion
      setState(() {
        fase = 'Desconocida';
        recomendacion =
            'No se pudo obtener la fase lunar. Revisa tu conexión o permisos.';
        imagenPath = 'assets/5.png';
      });
      print('Error al cargar fase lunar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Fase lunar'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [Color(0xFF0B1020), Color(0xFF241233)]
                : const [Color(0xFFF3E8FF), Color(0xFFEADCF1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Hero(
                  tag: 'moon_image',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      imagenPath,
                      fit: BoxFit.cover,
                      width: MediaQuery.of(context).size.width * 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  fase,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'IMFell',
                    shadows: [
                      Shadow(
                        offset: Offset(2, 3),
                        blurRadius: 8,
                        color: Color(0xFF7300A8),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? const [Color(0xFF1A0E2A), Color(0xFF381A5A)]
                          : const [Color(0xFFF8F4FF), Color(0xFFEDE7F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '✨ Recomendaciones ✨',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE3C100),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        recomendacion,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
