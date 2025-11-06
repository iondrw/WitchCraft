import 'package:flutter/material.dart';
import 'package:witchcraft/models/card.dart';

List<List<CardData>> saves = [];

class SavePage extends StatefulWidget {
  const SavePage({super.key});

  @override
  State<SavePage> createState() => _SavePageState();
}

class _SavePageState extends State<SavePage> {
  final bool IsFavorite = false;
  Icon favoriteSelected(bool favorite) {
    if (favorite == false) {
      return Icon(Icons.favorite_border);
    }
    return Icon(Icons.favorite);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tiradas guardadas')),
      body: saves.isEmpty
          ? const Center(
              child: Text(
                'No hay tiradas guardadas.',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: saves.length,
              itemBuilder: (context, index) {
                final tirada = saves[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tirada guardada',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    IsFavorite != IsFavorite;
                                  });
                                },
                                icon: favoriteSelected(IsFavorite),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Center(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  // Calcula el ancho disponible
                                  final double maxWidth = constraints.maxWidth;
                                  const double cardWidth = 100;
                                  const double spacing = 10;

                                  // Calcula cuántas cartas caben por fila dinámicamente
                                  int cardsPerRow =
                                      (maxWidth / (cardWidth + spacing))
                                          .floor();
                                  if (cardsPerRow < 1) cardsPerRow = 1;

                                  return Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: spacing,
                                    runSpacing: spacing,
                                    children: tirada.map((card) {
                                      return SizedBox(
                                        width: cardWidth,
                                        child: AspectRatio(
                                          aspectRatio: 2 / 3.6,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.asset(
                                              card.imagePath,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Aquí podrías agregar más detalles, como un botón para ver la tirada completa.
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
