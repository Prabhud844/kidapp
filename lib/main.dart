import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await progress.load();
  voice.rate = progress.speechRate;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const LittleLinguistApp());
}

class LittleLinguistApp extends StatelessWidget {
  const LittleLinguistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Little Linguist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFFF7043),
        scaffoldBackgroundColor: const Color(0xFFFFF8E1),
      ),
      home: const HomeScreen(),
    );
  }
}
