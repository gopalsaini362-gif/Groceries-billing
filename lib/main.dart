import 'package:flutter/material.dart';

void main() {
  runApp(const GroceriesApp());
}

class GroceriesApp extends StatelessWidget {
  const GroceriesApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Groceries Billing',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groceries Billing - Starter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: () {
                // TODO: navigate to POS screen
              },
              child: const Text('Open POS / Billing'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // TODO: navigate to Bulk Add Items screen
              },
              child: const Text('Bulk Add Items'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Next steps:\n• Implement POS screen with item search, quantity, discount.\n• Implement Bulk add form or CSV import.\n• Connect to local DB (sqflite) or Firebase.',
            ),
          ],
        ),
      ),
    );
  }
}
