import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:witchcraft/models/card.dart';
import 'package:witchcraft/providers/configuration_data.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class SavePage extends StatefulWidget {
  const SavePage({super.key});

  @override
  State<SavePage> createState() => _SavePageState();
}

class _SavePageState extends State<SavePage> {
  final Map<int, TextEditingController> _notesControllers = {};
  final Map<int, ScreenshotController> _screenshotControllers = {};

  @override
  void dispose() {
    for (var controller in _notesControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addNote(int tiradaIndex) {
    final controller = _notesControllers[tiradaIndex];
    if (controller != null && controller.text.isNotEmpty) {
      final config = context.read<ConfigurationData>();
      setState(() {
        config.spreads[tiradaIndex].notes.add(controller.text.trim());
        controller.clear();
      });
    }
  }

  void _deleteNoteAt(int tiradaIndex, int noteIndex) {
    final config = context.read<ConfigurationData>();
    setState(() {
      config.spreads[tiradaIndex].notes.removeAt(noteIndex);
    });
  }

  void _editNoteAt(int tiradaIndex, int noteIndex) async {
    final config = context.read<ConfigurationData>();
    final controller = TextEditingController(
      text: config.spreads[tiradaIndex].notes[noteIndex],
    );

    final newText = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 35, 22, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Editar nota', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Nuevo texto',
            labelStyle: TextStyle(color: Colors.white70),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.purpleAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 122, 82, 183),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (newText != null && newText.isNotEmpty) {
      setState(() {
        config.spreads[tiradaIndex].notes[noteIndex] = newText;
      });
    }
  }

  Future<void> _editDescription(int tiradaIndex) async {
    final config = context.read<ConfigurationData>();
    final controller = TextEditingController(
      text: config.spreads[tiradaIndex].description,
    );

    final newText = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 35, 22, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Editar descripción',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          maxLines: 5,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Descripción',
            labelStyle: TextStyle(color: Colors.white70),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.purpleAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 122, 82, 183),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (newText != null) {
      setState(() {
        config.spreads[tiradaIndex].description = newText;
      });
    }
  }

  void _deleteTirada(int tiradaIndex) {
    final config = context.read<ConfigurationData>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 35, 22, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Borrar tirada',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '¿Seguro que quieres borrar esta tirada?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                config.spreads.removeAt(tiradaIndex);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 183, 50, 50),
            ),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareTiradaAsImage(int tiradaIndex) async {
    final controller = _screenshotControllers[tiradaIndex];
    if (controller == null) return;

    try {
      final Uint8List? imageBytes = await controller.capture();
      if (imageBytes == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = await File(
        '${tempDir.path}/tirada_$tiradaIndex.png',
      ).create();
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles([XFile(file.path)], text: 'Tirada compartida!');
    } catch (e) {
      print('Error al compartir tirada como imagen: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigurationData>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiradas guardadas'),
        backgroundColor: const Color.fromARGB(255, 61, 25, 107),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3D196B), Color(0xFF0F0624)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: config.spreads.isEmpty
            ? const Center(
                child: Text(
                  'No hay tiradas guardadas.',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: config.spreads.length,
                itemBuilder: (context, index) {
                  final tirada = config.spreads[index];

                  _notesControllers.putIfAbsent(
                    index,
                    () => TextEditingController(),
                  );
                  _screenshotControllers.putIfAbsent(
                    index,
                    () => ScreenshotController(),
                  );

                  return Screenshot(
                    controller: _screenshotControllers[index]!,
                    child: Card(
                      color: const Color.fromARGB(180, 50, 25, 100),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ExpansionTile(
                        title: Text(
                          tirada.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        childrenPadding: const EdgeInsets.all(16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Botón para borrar tirada
                          Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              icon: const Icon(
                                Icons.delete_forever,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => _deleteTirada(index),
                            ),
                          ),

                          // Mostrar descripción
                          ListTile(
                            title: Text(
                              tirada.description.isEmpty
                                  ? 'Sin descripción'
                                  : tirada.description,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.amberAccent,
                              ),
                              onPressed: () => _editDescription(index),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // GRID DE CARTAS
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cardWidth = 100.0;
                              final spacing = 10.0;
                              return Wrap(
                                alignment: WrapAlignment.center,
                                spacing: spacing,
                                runSpacing: spacing,
                                children: tirada.cards.map((card) {
                                  return Container(
                                    width: cardWidth,
                                    height: cardWidth * 1.6,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.4),
                                          blurRadius: 6,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        card.imagePath,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),

                          const SizedBox(height: 16),

                          // NOTAS
                          if (tirada.notes.isNotEmpty)
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: tirada.notes.length,
                              itemBuilder: (context, noteIndex) {
                                final note = tirada.notes[noteIndex];
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(
                                      150,
                                      80,
                                      50,
                                      130,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    title: Text(
                                      note,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    trailing: Wrap(
                                      spacing: 0,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.amberAccent,
                                          ),
                                          onPressed: () =>
                                              _editNoteAt(index, noteIndex),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_forever,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () =>
                                              _deleteNoteAt(index, noteIndex),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                          const SizedBox(height: 12),

                          TextField(
                            controller: _notesControllers[index],
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Añadir una nota',
                              labelStyle: const TextStyle(
                                color: Colors.white70,
                              ),
                              filled: true,
                              fillColor: const Color.fromARGB(150, 80, 50, 130),
                              suffixIcon: IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.white,
                                ),
                                onPressed: () => _addNote(index),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Colors.white24,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Colors.purpleAccent,
                                ),
                              ),
                            ),
                            onSubmitted: (_) => _addNote(index),
                          ),

                          const SizedBox(height: 12),

                          ElevatedButton.icon(
                            onPressed: () => _shareTiradaAsImage(index),
                            icon: const Icon(Icons.share),
                            label: const Text('Compartir tirada'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                122,
                                82,
                                183,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
