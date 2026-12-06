import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'login.dart';
import 'firebase_options.dart';
import 'Loading.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const HabiHavenApp());
}

class HabiHavenApp extends StatelessWidget {
  const HabiHavenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HabiHaven',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF9F6),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF49266F)),
      ),
      home: const LoadingScreen(destination: LoginScreen()),
    );
  }
}
