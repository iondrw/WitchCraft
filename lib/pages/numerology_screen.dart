import 'package:flutter/material.dart';
import 'package:witchcraft/models/tool.dart';
import 'package:witchcraft/pages/info_page.dart';
import 'package:witchcraft/widgets/generic_grid.dart';

class NumerologyPage extends StatefulWidget {
  const NumerologyPage({super.key});

  @override
  State<NumerologyPage> createState() => _NumerologyPageState();
}

final List<Tool> numerology = [
  Tool(
    imagePath: 'assets/uno.jpg',
    title: '1',
    description: 'simboliza la unidad, la individualidad y el liderazgo',
  ),
];

class _NumerologyPageState extends State<NumerologyPage> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Numerología')),
      body: Column(
        children: [
          // Section for the description and image
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/Numerology.jpg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'La numerología en la brujería se basa en la creencia de que los números tienen significados espirituales y mágicos, utilizándose para diversas prácticas como elegir un nombre de oficio de bruja, potenciar hechizos a través de secuencias numéricas (códigos sagrados) o para entender el propósito del alma y la evolución personal.',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // The GenericGrid will take the remaining space
          Expanded(
            child: GenericGrid<Tool>(
              items: numerology,
              builder: (tool) {
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InfoPage(tool: tool),
                      ),
                    );
                  },
                  child: Card(
                    color: const Color.fromARGB(178, 255, 255, 255),
                    elevation: 5,
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(tool.imagePath, fit: BoxFit.cover),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            tool.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
