import 'package:flutter/material.dart';
import 'package:flutter_launcher_icons/config/config.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:witchcraft/pages/_init.dart';
import 'package:witchcraft/providers/configuration_data.dart';
import 'package:witchcraft/services/shared_preferences_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    var logger = Logger();
    logger.d('Logger is working');
    return ChangeNotifierProvider<ConfigurationData>(
      create: (context) => ConfigurationData(SharedPreferencesService()),
      child: MaterialApp(
        title: 'WitchCraft',

        theme: ThemeData(
          fontFamily: 'IMFell',
          scaffoldBackgroundColor: const Color.fromARGB(255, 134, 123, 167),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(
                const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
          ),

          appBarTheme: AppBarTheme(
            titleSpacing: 20,
            titleTextStyle: TextStyle(
              fontFamily: 'IMFell',
              fontSize: 30,
              color: const Color.fromARGB(255, 247, 244, 244),
            ),
            backgroundColor: const Color.fromARGB(255, 61, 25, 107),
            centerTitle: true,
            toolbarHeight: 50,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),

          navigationBarTheme: NavigationBarThemeData(
            iconTheme: WidgetStateProperty.all(
              const IconThemeData(color: Color.fromARGB(255, 255, 255, 255)),
            ),
            labelTextStyle: WidgetStatePropertyAll(
              TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
            ),
          ),

          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 100, 18, 241),
          ),
        ),
        home: const InitPage(title: ''),
      ),
    );
  }
}
