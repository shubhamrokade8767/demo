import 'package:flutter/material.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sales")),
      body: ListView(
        children: const [
          ListTile(
            title: Text("Order #123"),
            subtitle: Text("₹999"),
          ),
          ListTile(
            title: Text("Order #124"),
            subtitle: Text("₹1499"),
          ),
        ],
      ),
    );
  }
}