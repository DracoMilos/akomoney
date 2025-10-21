import 'package:flutter/material.dart';
import 'ui/main_menu.dart';

class GameApp extends StatelessWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Duel',
      debugShowCheckedModeBanner: false, // 🟢 Tắt banner debug
      theme: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: Colors.redAccent,
          secondary: Colors.amber,
        ),
      ),
      home: const MainMenu(),
    );
  }
}
