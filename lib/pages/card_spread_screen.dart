import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:witchcraft/models/card.dart';
import 'package:witchcraft/models/spread.dart';
import 'deck_screen.dart';
import 'package:witchcraft/providers/configuration_data.dart';
import 'package:logger/logger.dart';

class CardSpreadPage extends StatefulWidget {
  const CardSpreadPage({super.key});

  @override
  State<CardSpreadPage> createState() => _CardSpreadPageState();
}

class _CardSpreadPageState extends State<CardSpreadPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final Logger logger = Logger();
  late List<CardData> currentDeck = deck;
  late List<CardData> tirada;
  int index = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(() {
      setState(() {});
    });
    final config = context.read<ConfigurationData>();
    currentDeck = List.from(deck)..shuffle();
    tirada = List.generate(
      config.cardAmount,
      (_) => CardData(
        imagePath: 'assets/Rider_Waite_Tarot/Back.jpg',
        title: '',
        description: '',
      ),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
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
          (_) => CardData(
            imagePath: 'assets/Rider_Waite_Tarot/Back.jpg',
            title: '',
            description: '',
          ),
        );
        index = 0;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void seleccionarCarta() {
    if (currentDeck.isNotEmpty && index < tirada.length) {
      setState(() {
        tirada[index] = currentDeck.removeLast();
        index++;
      });
    }
  }

  void borrarTirada() {
    setState(() {
      for (var card in tirada) {
        if (card.imagePath != 'assets/Rider_Waite_Tarot/Back.jpg') {
          currentDeck.add(card);
        }
      }

      _titleController.text = '';
      _descriptionController.text = '';

      tirada = List.generate(
        context.read<ConfigurationData>().cardAmount,
        (_) => CardData(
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
    final config = context.read<ConfigurationData>();

    final spread = SpreadData(
      title: _titleController.text.trim(),
      initialCards: tirada, // << AHORA SE GUARDAN LOS OBJETOS COMPLETOS
      initialNotes: [],
      description: _descriptionController.text.trim(),
    );

    config.addSpread(spread);

    borrarTirada();
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigurationData>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [Colors.deepPurple.shade900, Colors.black]
                : [Colors.purple.shade100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                SizedBox(
                  height: 280,
                  width: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/tarot.jpg',
                          fit: BoxFit.cover,
                          width: 280,
                          height: 280,
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          double scale = 0.95 + 0.1 * _pulseController.value;
                          return Container(
                            width: 280 * scale,
                            height: 280 * scale,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.deepPurple.withOpacity(
                                    0.4 * scale,
                                  ),
                                  blurRadius: 30 * scale,
                                  spreadRadius: 10 * scale,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: GestureDetector(
                          onTap: seleccionarCarta,
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withOpacity(0.4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.deepPurple.withOpacity(
                                    0.5 * _pulseAnimation.value,
                                  ),
                                  blurRadius: 12 * _pulseAnimation.value,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(12),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Selecciona tu carta',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'IMFell',
                                  fontStyle: FontStyle.italic,
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'Título de la tirada',
                    border: OutlineInputBorder(),
                    filled: true,
                  ),
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const double cardWidth = 100;
                    const double spacing = 10;
                    return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: spacing,
                      runSpacing: spacing,
                      children: tirada.map((card) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          width: cardWidth,
                          child: AspectRatio(
                            aspectRatio: 2 / 3.6,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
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
                const SizedBox(height: 24),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    hintText: 'Descripción de la tirada',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                    filled: true,
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: index == config.cardAmount
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton(
                    heroTag: 'delete',
                    backgroundColor: const Color(0xFFC75666),
                    onPressed: borrarTirada,
                    child: const Icon(Icons.delete, size: 28),
                  ),
                  const SizedBox(width: 16),
                  if (_titleController.text.trim().isNotEmpty)
                    FloatingActionButton(
                      heroTag: 'save',
                      backgroundColor: _titleController.text.trim().isNotEmpty
                          ? const Color(0xFF6662C5)
                          : Colors.grey,
                      onPressed: _titleController.text.trim().isNotEmpty
                          ? guardarTirada
                          : null,
                      child: const Icon(Icons.save_alt, size: 28),
                    ),
                ],
              )
            : const SizedBox.shrink(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
