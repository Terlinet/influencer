import 'package:flutter/material.dart';

import 'screens/home_page.dart';

void main() {
  runApp(const TerlineTApp());
}

class TerlineTApp extends StatelessWidget {
  const TerlineTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TerlineT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          brightness: Brightness.light,
        ),
      ),
      home: const HomePage(),
    );
  }
}
