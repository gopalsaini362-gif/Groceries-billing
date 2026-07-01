import 'package:flutter/material.dart';
import '../models/item.dart';
import '../db/db_helper.dart';

class BulkAddScreen extends StatefulWidget {
  const BulkAddScreen({Key? key}) : super(key: key);

  @override
  State<BulkAddScreen> createState() => _BulkAddScreenState();
}

class _BulkAddScreenState extends State<BulkAddScreen> {
  final List<ItemRow> rows = [ItemRow()];

  void _addRow() => setState(() => rows.add(ItemRow()));
  void _removeRow(int i) => setState(() => rows.removeAt(i));

  Future _saveAll() async {
    for (final r in rows) {
      if (r.nameController.text.trim().isEmpty) continue;
      final it = Item(name: r.nameController.text.trim(), price: double.tryParse(r.priceController.text) ?? 0.0, taxPercent: double.tryParse(r.taxController.text) ?? 0.0, stockQty: int.tryParse(r.stockController.text) ?? 0);
      await DBHelper.instance.insertItem(it);
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Items added')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bulk Add Items')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: rows.length,
              itemBuilder: (_, i) {
                final r = rows[i];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        TextField(controller: r.nameController, decoration: const InputDecoration(labelText: 'Name')),
                        TextField(controller: r.priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
                        TextField(controller: r.taxController, decoration: const InputDecoration(labelText: 'Tax %'), keyboardType: TextInputType.number),
                        TextField(controller: r.stockController, decoration: const InputDecoration(labelText: 'Stock Qty'), keyboardType: TextInputType.number),
                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          if (rows.length>1) TextButton(onPressed: () => _removeRow(i), child: const Text('Remove')),
                        ])
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                ElevatedButton(onPressed: _addRow, child: const Text('Add Row')),
                const SizedBox(width: 12),
                ElevatedButton(onPressed: _saveAll, child: const Text('Save All')),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class ItemRow {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController taxController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
}
