import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/home_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔐 Ensure auth exists BEFORE any Firestore reads
  await FirebaseAuth.instance.signInAnonymously();

  runApp(const TalkNTasteApp());
}


class TalkNTasteApp extends StatelessWidget {
  const TalkNTasteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Talk 'n' Taste",
      home: const HomeScreen(),
    );
  }
}
