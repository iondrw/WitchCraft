import 'package:flutter/material.dart';
import 'package:flutter_launcher_icons/config/config.dart';
import 'package:provider/provider.dart';
import 'package:witchcraft/models/card.dart';
import 'package:witchcraft/pages/deck_screen.dart';
import 'package:witchcraft/pages/saves_screen.dart';
import 'package:witchcraft/providers/configuration_data.dart';
import 'package:logger/logger.dart';

class CardSpreadPage extends StatefulWidget {
  const CardSpreadPage({super.key});

  @override
  State<CardSpreadPage> createState() => _CardSpreadPageState();
}

class _CardSpreadPageState extends State<CardSpreadPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  Logger logger = Logger();
  List<CardData> currentDeck = deck;
  List<CardData> tirada = List.generate(
    3,
    (index) => CardData(
      imagePath: 'assets/Rider_Waite_Tarot/Back.jpg',
      title: '',
      description: '',
    ),
  );
  int index = 0;
  bool isSpreadReady = false;
  @override
  void initState() {
    super.initState();
    final config = context.read<ConfigurationData>();
    currentDeck.shuffle();
    tirada = List.generate(
      config.cardAmount,
      (index) => CardData(
        imagePath: 'assets/Rider_Waite_Tarot/Back.jpg',
        title: '',
        description: '',
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final config = context.watch<ConfigurationData>();
    if (tirada.length != config.cardAmount) {
      setState(() {
        tirada = List.generate(
          config.cardAmount,
          (index) => CardData(
            imagePath: 'assets/Rider_Waite_Tarot/Back.jpg',
            title: '',
            description: '',
          ),
        );
        index = 0;
      });
    }
  }

  void seleccionarCarta() {
    setState(() {
      final config = context.read<ConfigurationData>();
      if (currentDeck.isNotEmpty && index < config.cardAmount) {
        tirada[index] = currentDeck.removeLast();
        index++;
      }
    });
  }

  void borrarTirada() {
    setState(() {
      for (int i = 0; i < tirada.length; i++) {
        if (tirada[i].imagePath != 'assets/Rider_Waite_Tarot/Back.jpg') {
          currentDeck.add(tirada[i]);
        }
      }
      tirada = List.generate(
        context.read<ConfigurationData>().cardAmount,
        (index) => CardData(
          imagePath: 'assets/Rider_Waite_Tarot/Back.jpg',
          title: '',
          description: '',
        ),
      );
      currentDeck.shuffle();
      index = 0;
    });
  }

  void guardarTirada() {
    setState(() {
      saves.add(List.from(tirada));
      borrarTirada();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ListView(
          children: [
            Column(
              children: [
                SizedBox(height: 50),

                SizedBox(
                  height: 300,
                  width: 300,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(150),
                          child: Opacity(
                            opacity: 0.8,
                            child: Image.asset(
                              'assets/tarot.jpg',
                              fit: BoxFit.contain,
                              width: 350,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: ElevatedButton(
                          style: const ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              Color.fromARGB(64, 255, 255, 255),
                            ),
                            fixedSize: WidgetStatePropertyAll(Size(325, 325)),
                          ),
                          onPressed: seleccionarCarta,
                          child: const Column(
                            verticalDirection: VerticalDirection.down,
                            children: [
                              Text(
                                '\nSelecciona tu carta',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'IMFell',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 59,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 60),
                Container(
                  padding: EdgeInsets.all(10.0),
                  decoration: BoxDecoration(color: Colors.white),
                  child: Wrap(
                    children: [
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Enter title',
                          border: OutlineInputBorder(),
                        ),
                        controller: _titleController,
                        onSubmitted: (value) {
                          logger.d('Title entered: $value');
                        },
                      ),
                    ],
                  ),
                ),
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
                        int cardsPerRow = (maxWidth / (cardWidth + spacing))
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
                                  borderRadius: BorderRadius.circular(10),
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
                SizedBox(height: 20),
                Wrap(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 10.0,
                        horizontal: 10.0,
                      ),
                      decoration: BoxDecoration(color: Colors.white),
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Description',
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 5,
                        controller: _descriptionController,
                        onSubmitted: (value) {
                          logger.d('Title entered: $value');
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                if (index == context.watch<ConfigurationData>().cardAmount)
                  Wrap(
                    children: [
                      ElevatedButton(
                        style: ButtonStyle(
                          fixedSize: WidgetStatePropertyAll(Size(250, 50)),
                          backgroundColor: WidgetStatePropertyAll(
                            const Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                        onPressed: guardarTirada,
                        child: const Row(
                          children: [
                            Icon(Icons.save_alt, size: 30),
                            SizedBox(width: 30),
                            Text(
                              'Guardar tirada',
                              style: TextStyle(fontSize: 22),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 20),
                      ElevatedButton(
                        style: ButtonStyle(
                          fixedSize: WidgetStatePropertyAll(Size(250, 50)),
                          backgroundColor: WidgetStatePropertyAll(
                            const Color.fromARGB(255, 255, 255, 255),
                          ),
                        ),
                        onPressed: borrarTirada,
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 30),
                            SizedBox(width: 30),
                            Text(
                              'Eliminar tirada',
                              style: TextStyle(fontSize: 22),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
