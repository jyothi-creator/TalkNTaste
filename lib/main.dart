import 'package:flutter/material.dart';
import 'screens/home_screen.dart';


void main() {
  runApp(const TalkNTasteApp());
}

class TalkNTasteApp extends StatelessWidget {
  const TalkNTasteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Talk 'n' Taste",
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
