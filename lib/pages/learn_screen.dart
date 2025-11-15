import 'package:flutter/material.dart';
import 'package:witchcraft/pages/deck_screen.dart';
import 'package:witchcraft/models/button.dart';
import 'package:witchcraft/pages/symbology_screen.dart';
import 'package:witchcraft/pages/numerology_screen.dart';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final List<ButtonData> accesos = [
    ButtonData(
      imagePath: 'assets/tarot.jpg',
      title: 'Tarot',
      destination: const DeckPage(),
    ),
    ButtonData(
      imagePath: 'assets/Symbology.jpg',
      title: 'Simbología',
      destination: const SymbologyPage(),
    ),
    ButtonData(
      imagePath: 'assets/Numerology.jpg',
      title: 'Numerología',
      destination: const NumerologyPage(),
    ),
  ];

  final Map<int, bool> _isPressed = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: GridView.builder(
              itemCount: accesos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                final item = accesos[index];
                final pressed = _isPressed[index] ?? false;

                return GestureDetector(
                  onTapDown: (_) {
                    setState(() {
                      _isPressed[index] = true;
                    });
                  },
                  onTapUp: (_) {
                    setState(() {
                      _isPressed[index] = false;
                    });
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.destination),
                    );
                  },
                  onTapCancel: () {
                    setState(() {
                      _isPressed[index] = false;
                    });
                  },
                  child: AnimatedScale(
                    scale: pressed ? 0.95 : 1.0,
                    duration: const Duration(milliseconds: 100),
                    child: Card(
                      elevation: 12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(item.imagePath, fit: BoxFit.cover),
                          Container(color: Colors.black.withOpacity(0.35)),
                          Center(
                            child: Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black54,
                                    blurRadius: 4,
                                    offset: Offset(2, 2),
                                  ),
                                ],
                              ),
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
        ),
      ),
    );
  }
}
