import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Analytics")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: const [
            _box("Total Sales", "₹12,500"),
            _box("Orders", "120"),
            _box("Top Product", "Shirt"),
          ],
        ),
      ),
    );
  }
}

class _box extends StatelessWidget {
  final String title;
  final String value;

  const _box(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        title: Text(title),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}