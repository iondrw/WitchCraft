import 'package:flutter/material.dart';
import 'package:witchcraft/services/hybrid_handler.dart';
import 'package:witchcraft/models/item.dart';
import 'package:witchcraft/models/tool.dart';
import 'package:logger/logger.dart';
import 'package:witchcraft/pages/lists_screen.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  Logger log = Logger();
  List<ItemData> favoriteItems = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final sqliteFavs = await HybridHandler.instance.getFavorites();

      await HybridHandler.instance.syncFavorites();

      final allFavs = await HybridHandler.instance.getFavorites();

      final Map<String, List<Tool>> itemsMap = {};
      for (var tool in allFavs) {
        final itemId = tool.itemId ?? tool.id;
        itemsMap.putIfAbsent(itemId, () => []);
        itemsMap[itemId]!.add(tool);
      }

      final List<ItemData> itemsList = [];
      itemsMap.forEach((key, tools) {
        final firstTool = tools.first;
        itemsList.add(
          ItemData(
            id: key,
            imagePath: firstTool.imagePath,
            title: firstTool.title,
            description: firstTool.description,
            initialInfo: tools,
          ),
        );
      });

      setState(() {
        favoriteItems = itemsList;
      });
    } catch (e) {
      log.d('Error cargando favoritos: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    if (screenWidth < 400) crossAxisCount = 1;
    if (screenWidth > 700) crossAxisCount = 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3B1F5A), Color(0xFF5A2D8C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: favoriteItems.isEmpty
            ? const Center(
                child: Text(
                  'No hay favoritos aún',
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                ),
              )
            : GridView.builder(
                itemCount: favoriteItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemBuilder: (context, index) {
                  final item = favoriteItems[index];
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.8, end: 1.0),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (context, scale, child) {
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ListPage(item: item),
                          ),
                        );
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                        clipBehavior: Clip.hardEdge,
                        color: const Color.fromARGB(180, 255, 255, 255),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Image.asset(
                                item.imagePath,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
