import 'package:flutter/material.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About & Legal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Text(
              'Food & Safety Disclaimer',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This app provides cooking guidance for informational purposes only. '
              'Please follow standard food safety practices and use your judgment when cooking.',
            ),
            SizedBox(height: 20),

            Text(
              'Voice & AI Disclaimer',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Voice guidance is generated automatically and may not always be accurate.',
            ),
            SizedBox(height: 20),

            Text(
              'Privacy',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This app does not collect or sell personal data. '
              'Recipe data is stored securely using Google Firebase.',
            ),
          ],
        ),
      ),
    );
  }
}
