import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:witchcraft/pages/__my_home_page_state.dart';
import 'package:witchcraft/pages/card_spread_screen.dart';
import 'package:witchcraft/pages/learn_screen.dart';
import 'package:witchcraft/pages/more_info_screen.dart';
import 'package:witchcraft/pages/preferences_screen.dart';
import 'about_screen.dart';

class InitPage extends StatefulWidget {
  const InitPage({super.key, required this.title});
  final String title;

  @override
  State<InitPage> createState() => _InitPageState();
}

final List<String> titles = ['WitchCraft', 'Tirada', 'Aprender', 'Más info'];

class _InitPageState extends State<InitPage> {
  int currentPageIndex = 0;

  final List<Widget> pages = const [
    MyHomePage(),
    CardSpreadPage(),
    LearnPage(),
    MoreInfoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      drawer: Drawer(
        backgroundColor: isDark ? const Color(0xFF1C0F2E) : Colors.white,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [Color(0xFF2C0E4F), Color(0xFF4B1D8A)]
                        : [Color(0xFFEDE7F6), Color(0xFFF3E8FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'Menú Witchcraft',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Perfil'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Preferencias'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Acerca de'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      appBar: AppBar(title: Text(titles[currentPageIndex]), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [Color(0xFF0B1020), Color(0xFF241233)]
                : [Color(0xFFF3E8FF), Color(0xFFEDE7F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: pages[currentPageIndex],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: isDark
            ? const Color(0xFF3A1B68)
            : const Color(0xFFD1C4E9),
        indicatorColor: isDark
            ? const Color(0xFF6B3FA0)
            : const Color(0xFFB39DDB),
        selectedIndex: currentPageIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        animationDuration: const Duration(milliseconds: 300),
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: "Home"),
          NavigationDestination(
            icon: Icon(IconData(0xe933, fontFamily: 'MyFlutterApp')),
            label: "Tirada",
          ),
          NavigationDestination(icon: Icon(Icons.school), label: "Learn"),
          NavigationDestination(icon: Icon(Icons.menu_book), label: "Info"),
        ],
      ),
    );
  }
}
