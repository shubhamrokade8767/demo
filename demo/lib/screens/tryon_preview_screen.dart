import 'package:flutter/material.dart';

class TryOnPreviewScreen extends StatelessWidget {
  const TryOnPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Try-On Preview")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Icon(Icons.auto_awesome, size: 80, color: Colors.orange),

            const SizedBox(height: 20),

            const Text(
              "Preview your clothes using AI",
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                // later connect to your try-on feature
              },
              child: const Text("Start Try-On"),
            )
          ],
        ),
      ),
    );
  }
}