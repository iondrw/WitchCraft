import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:witchcraft/services/hybrid_handler.dart';
import 'package:witchcraft/models/tool.dart';
import 'package:witchcraft/pages/moon_fase_screen.dart';
import 'package:witchcraft/pages/saves_screen.dart';
import 'package:witchcraft/pages/favorits_screen.dart';
import 'package:witchcraft/models/spread.dart';
import 'package:witchcraft/services/moon_api.dart';
import 'package:witchcraft/providers/location_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var log = Logger();
  Tool? lastFavorite;
  SpreadData? lastSavedSpread;

  // ----------------- FASE LUNAR -----------------
  String fase = 'Cargando...';
  String recomendacion = '';
  String imagenPath = 'assets/12.png';
  Map<String, dynamic> fasesJson = {};

  @override
  void initState() {
    super.initState();
    _loadLastData();
    _loadFasesJson();
  }

  // ----------------- DATOS DE FAVORITOS Y TIRADAS -----------------
  Future<void> _loadLastData() async {
    final allTools = await HybridHandler.instance.getAllTools();
    final favorites = allTools.where((t) => t.favorit).toList();
    final lastFav = favorites.isNotEmpty ? favorites.last : null;

    final allSpreads = await HybridHandler.instance.getAllSpreads();
    final lastSpread = allSpreads.isNotEmpty ? allSpreads.last : null;

    if (!mounted) return;
    setState(() {
      lastFavorite = lastFav;
      lastSavedSpread = lastSpread;
    });
  }

  // ----------------- CARGAR JSON DE FASES -----------------
  Future<void> _loadFasesJson() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/moon_phases.json');
      fasesJson = jsonDecode(jsonStr);
      _cargarFaseLunar(); // después de cargar JSON, carga la fase
    } catch (e) {
      log.d('Error cargando JSON de fases: $e');
    }
  }

  // ----------------- CARGAR FASE LUNAR -----------------
  Future<void> _cargarFaseLunar() async {
    try {
      Position pos = await obtenerUbicacion();
      MoonData data = await obtenerFaseLunar(pos.latitude, pos.longitude);

      if (!mounted) return;
      setState(() {
        fase = data.fase;
        recomendacion =
            fasesJson[data.fase]?['recomendacion'] ?? 'Disfruta la luna!';
        imagenPath = fasesJson[data.fase]?['imagen'] ?? 'assets/5.png';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        fase = 'Desconocida';
        recomendacion =
            'No se pudo obtener la fase lunar. Revisa tu conexión o permisos.';
        imagenPath = 'assets/5.png';
      });
      log.d('Error al cargar fase lunar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF0B1020), Color(0xFF241233)]
                  : const [Color(0xFF0F172A), Color(0xFF4C1D95)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: kToolbarHeight + 8),

                // -------------------- FASE LUNAR --------------------
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    "Fase Lunar",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MoonFasePage()),
                  ),
                  child: Container(
                    height: (size.width * 0.45).clamp(160.0, 260.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? const [Color(0xFF201033), Color(0xFF381A5A)]
                            : const [Color(0xFFEDE7F6), Color(0xFFF3E8FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black,
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  isDark ? Colors.deepPurple : Colors.purple,
                                  BlendMode.overlay,
                                ),
                                child: Image.asset(
                                  imagenPath,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Flexible(
                                  child: Text(
                                    fase,
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w700,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Flexible(
                                  child: Text(
                                    recomendacion,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // -------------------- FAVORITOS --------------------
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    "Favoritos",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FavoritePage(),
                          ),
                        ),
                        child: _buildCard(
                          title: lastFavorite?.title ?? 'Último favorito',
                          image:
                              lastFavorite?.imagePath ??
                              'assets/Rider_Waite_Tarot/Back.jpg',
                          gradientColors: isDark
                              ? const [Color(0xFF2A0A3D), Color(0xFF4C1D95)]
                              : const [Color(0xFFF3E8FF), Color(0xFFEADCF1)],
                        ),
                      ),
                    ),
                  ],
                ),

                // -------------------- GUARDADOS --------------------
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    "Tiradas Guardadas",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SavePage()),
                        ),
                        child: _buildCard(
                          title: lastSavedSpread?.title ?? 'Última tirada',
                          image:
                              lastSavedSpread != null &&
                                  lastSavedSpread!.cards.isNotEmpty
                              ? lastSavedSpread!.cards.first.imagePath
                              : 'assets/Rider_Waite_Tarot/Back.jpg',
                          gradientColors: isDark
                              ? const [Color(0xFF053B3E), Color(0xFF0F9D9A)]
                              : const [Color(0xFFE8F7F6), Color(0xFFDFF3F2)],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: (size.height * 0.05).clamp(16.0, 40.0)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String image,
    required List<Color> gradientColors,
  }) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Image.asset(image, fit: BoxFit.cover),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
