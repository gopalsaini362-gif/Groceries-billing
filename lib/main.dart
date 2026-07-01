import 'package:flutter/material.dart';
import 'screens/pos_screen.dart';
import 'screens/bulk_add_screen.dart';
import 'db/db_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBHelper.instance.initDB();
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
      routes: {
        '/pos': (_) => const POSScreen(),
        '/bulk': (_) => const BulkAddScreen(),
      },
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
              onPressed: () => Navigator.pushNamed(context, '/pos'),
              child: const Text('Open POS / Billing'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/bulk'),
              child: const Text('Bulk Add Items'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Next steps:\n• Implement PDF/printing, barcode scanner, and Firebase sync if needed.',
            ),
          ],
        ),
      ),
    );
  }
}
