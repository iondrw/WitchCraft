import 'package:flutter/material.dart';
import 'package:witchcraft/pages/moon_fase_screen.dart';
import 'package:witchcraft/pages/card_spread_screen.dart';
import 'package:witchcraft/pages/favorits_screen.dart';
import 'package:witchcraft/pages/saves_screen.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          Center(
            child: Column(
              children: [
                SizedBox(height: 100),
                ElevatedButton(
                  style: ButtonStyle(
                    fixedSize: WidgetStatePropertyAll(Size(350, 60)),
                    backgroundColor: WidgetStatePropertyAll(
                      const Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => MoonFasePage(),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(150),
                        child: Image.asset(
                          'assets/5.png',
                          fit: BoxFit.contain,
                          width: 50,
                          height: 50,
                        ),
                      ),
                      SizedBox(width: 30),
                      Text(
                        'Actual fase lunar',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 30),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50),

                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 200,
                      width: 200,
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (context) => FavoritePage(),
                                  ),
                                );
                              },
                              style: ButtonStyle(
                                shape:
                                    WidgetStateProperty.all<
                                      RoundedRectangleBorder
                                    >(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius
                                            .zero, // Establece el radio a 0 para bordes cuadrados
                                      ),
                                    ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    bottom: 10,
                                    child: Card(
                                      color: const Color.fromARGB(
                                        255,
                                        255,
                                        255,
                                        255,
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: Text(
                                      'Favoritos',
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: const Color.fromARGB(
                                          255,
                                          255,
                                          255,
                                          255,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      width: 200,
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: ClipRRect(
                              child: Image.asset(
                                'assets/Button1.jpg',
                                fit: BoxFit.contain,
                                width: 150,
                                height: 150,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: ElevatedButton(
                              style: ButtonStyle(
                                shape:
                                    WidgetStateProperty.all<
                                      RoundedRectangleBorder
                                    >(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius
                                            .zero, // Establece el radio a 0 para bordes cuadrados
                                      ),
                                    ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (context) => SavePage(),
                                  ),
                                );
                              },
                              child: Text(
                                'Tiradas Guardadas',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  color: const Color.fromARGB(
                                    255,
                                    255,
                                    255,
                                    255,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
