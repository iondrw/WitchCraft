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
    description: 'Simboliza la unidad, la individualidad y el liderazgo',
  ),
  // Puedes añadir más cards aquí
];

class _NumerologyPageState extends State<NumerologyPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildDescriptionCard() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: AssetImage('assets/Numerology.jpg'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black54, // Fondo más oscuro
                BlendMode.darken,
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
            child: SingleChildScrollView(
              child: Text(
                'La numerología en la brujería se basa en la creencia de que los números tienen significados espirituales y mágicos, utilizándose para diversas prácticas como elegir un nombre de oficio de bruja, potenciar hechizos a través de secuencias numéricas (códigos sagrados) o para entender el propósito del alma y la evolución personal.',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedToolCard(Tool tool) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => InfoPage(tool: tool)),
          );
        },
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.hardEdge,
          elevation: 6,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  tool.imagePath,
                  fit: BoxFit.cover,
                  color: Colors.black54, // Más oscuro para resaltar el texto
                  colorBlendMode: BlendMode.darken,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.4), Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              Center(
                child: Text(
                  tool.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Numerología',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.lerp(
                    Colors.deepPurple.shade900,
                    Colors.purple.shade800,
                    _animation.value,
                  )!,
                  Color.lerp(Colors.black87, Colors.black54, _animation.value)!,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: kToolbarHeight + 8),
                  _buildDescriptionCard(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GenericGrid<Tool>(
                        items: numerology,
                        builder: (tool) => _buildAnimatedToolCard(tool),
                        crossAxisCount: 2,
                        childAspectRatio: 0.9,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
