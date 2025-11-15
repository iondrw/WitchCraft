import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'services/shared_preferences_service.dart';
import 'providers/configuration_data.dart';
import 'pages/_init.dart';
import 'package:witchcraft/themes/esoteric_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de Firebase y SharedPreferences
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (_) => ConfigurationData(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final providers = [EmailAuthProvider()];

    return MaterialApp(
      title: 'WitchCraft',
      theme: esotericTheme,
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<auth.User?>(
        stream: auth.FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return ProfileScreen(
              providers: providers,
              actions: [
                SignedOutAction((context) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SignInScreen(
                        providers: providers,
                        actions: _authActions(context),
                      ),
                    ),
                  );
                }),
              ],
              showMFATile: false,
            );
          }

          return SignInScreen(
            providers: providers,
            actions: _authActions(context),
          );
        },
      ),
      routes: {'/home': (context) => const InitPage(title: '')},
    );
  }

  List<AuthStateChangeAction> _authActions(BuildContext context) {
    return [
      AuthStateChangeAction<UserCreated>((context, state) async {
        final user = state.credential.user;
        if (user != null) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
                'email': user.email,
                'createdAt': FieldValue.serverTimestamp(),
              });
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      }),
      AuthStateChangeAction<SignedIn>((context, state) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      }),
    ];
  }
}
