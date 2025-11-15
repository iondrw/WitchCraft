import 'package:flutter/material.dart';
import 'package:witchcraft/models/button.dart';
import 'package:witchcraft/pages/more_tools_screen.dart';
import 'package:witchcraft/pages/protections_screen.dart';

class MoreInfoPage extends StatefulWidget {
  const MoreInfoPage({super.key});

  @override
  State<MoreInfoPage> createState() => _MoreInfoPageState();
}

class _MoreInfoPageState extends State<MoreInfoPage> {
  final List<ButtonData> accesos = [
    ButtonData(
      imagePath: 'assets/protections.jpg',
      title: 'Protecciones',
      destination: const ProtectionsPage(),
    ),
    ButtonData(
      imagePath: 'assets/moreTools.jpg',
      title: 'Otras herramientas',
      destination: const MoreToolsPage(),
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
                  onTapDown: (_) => setState(() => _isPressed[index] = true),
                  onTapUp: (_) {
                    setState(() => _isPressed[index] = false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.destination),
                    );
                  },
                  onTapCancel: () => setState(() => _isPressed[index] = false),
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
