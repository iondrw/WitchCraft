import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:witchcraft/models/item.dart';
import 'package:witchcraft/models/tool.dart';
import 'package:witchcraft/pages/info_page.dart';
import 'package:witchcraft/providers/configuration_data.dart';

class ListPage extends StatefulWidget {
  final ItemData item;
  const ListPage({super.key, required this.item});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  late ItemData itemClone;

  @override
  void initState() {
    super.initState();
    // Clonar el item para no alterar directamente la referencia original
    itemClone = widget.item.clone();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final config = context.watch<ConfigurationData>();
    final screenWidth = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    if (screenWidth < 400) crossAxisCount = 1;
    if (screenWidth > 700) crossAxisCount = 3;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: scheme.surface.withOpacity(0.8),
        elevation: 0,
        centerTitle: true,
        title: Text(itemClone.title),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              scheme.surface,
              scheme.surface.withOpacity(0.95),
              scheme.surface.withOpacity(0.9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.8, end: 1.0),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOut,
                    builder: (context, scale, child) {
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Image.asset(itemClone.imagePath, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  itemClone.description,
                  style: TextStyle(color: scheme.onSurface, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: itemClone.info.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemBuilder: (context, index) {
                    final tool = itemClone.info[index];
                    return _ToolCard(
                      tool: tool,
                      item: itemClone,
                      config: config,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatefulWidget {
  final Tool tool;
  final ItemData item;
  final ConfigurationData config;

  const _ToolCard({
    required this.tool,
    required this.item,
    required this.config,
  });

  @override
  State<_ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<_ToolCard> {
  bool isUpdating = false;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    final noteText = _noteController.text.trim();
    if (noteText.isEmpty) return;

    setState(() => widget.tool.notes.add(noteText));
    _noteController.clear();

    // Guardar usando el provider híbrido
    await widget.config.updateToolNotes(widget.tool, widget.tool.notes);
  }

  Future<void> _toggleFavorite() async {
    setState(() => isUpdating = true);
    try {
      await widget.config.toggleFavorite(widget.tool);
    } finally {
      setState(() => isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.hardEdge,
      elevation: 6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => InfoPage(tool: widget.tool)),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.8, end: 1.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                      builder: (context, scale, child) {
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: Image.asset(
                        widget.tool.imagePath,
                        fit: BoxFit.cover,
                        color: Colors.black26,
                        colorBlendMode: BlendMode.darken,
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54, Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        widget.tool.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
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
                  ),
                ],
              ),
            ),
          ),
          // Favorito + notas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: widget.tool.favorit
                      ? const Icon(Icons.favorite, color: Colors.redAccent)
                      : const Icon(
                          Icons.favorite_border,
                          color: Colors.white70,
                        ),
                  onPressed: isUpdating ? null : _toggleFavorite,
                ),
                Expanded(
                  child: TextField(
                    controller: _noteController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Añadir nota',
                      hintStyle: const TextStyle(color: Colors.white70),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Colors.white,
                        ),
                        onPressed: _addNote,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(150, 80, 50, 130),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
              ],
            ),
          ),
          if (widget.tool.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                children: widget.tool.notes.map((note) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      note,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
