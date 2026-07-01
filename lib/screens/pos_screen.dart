import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/item.dart';
import '../models/bill.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({Key? key}) : super(key: key);

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  List<Item> _items = [];
  List<BillItem> _cart = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future _loadItems() async {
    final items = await DBHelper.instance.getAllItems();
    setState(() => _items = items);
  }

  void _addToCart(Item it) {
    final idx = _cart.indexWhere((c) => c.itemId == it.id);
    if (idx >= 0) {
      setState(() => _cart[idx].qty += 1);
    } else {
      setState(() => _cart.add(BillItem(itemId: it.id!, name: it.name, qty: 1, unitPrice: it.price, taxPercent: it.taxPercent)));
    }
  }

  double get subtotal => _cart.fold(0, (s, c) => s + c.lineTotal);
  double get taxTotal => _cart.fold(0, (s, c) => s + (c.lineTotal * c.taxPercent / 100));
  double get total => subtotal + taxTotal;

  Future _createBill() async {
    if (_cart.isEmpty) return;
    final now = DateTime.now().toIso8601String();
    final bill = Bill(date: now, total: total, taxTotal: taxTotal);
    final id = await DBHelper.instance.insertBill(bill, _cart);
    setState(() => _cart.clear());
    await _loadItems();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bill #$id created (Total: ₹${total.toStringAsFixed(2)})')));
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((i) => i.name.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('POS / Billing')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(labelText: 'Search items'),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final it = filtered[idx];
                      return ListTile(
                        title: Text(it.name),
                        subtitle: Text('₹${it.price.toStringAsFixed(2)} • Stock: ${it.stockQty} • Tax: ${it.taxPercent}%'),
                        trailing: IconButton(icon: const Icon(Icons.add_shopping_cart), onPressed: it.stockQty>0?() => _addToCart(it):null),
                      );
                    },
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    color: Colors.grey[100],
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text('Cart', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _cart.length,
                            itemBuilder: (_, i) {
                              final c = _cart[i];
                              return ListTile(
                                title: Text(c.name),
                                subtitle: Text('Qty: ${c.qty} • ₹${c.unitPrice.toStringAsFixed(2)}'),
                                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                  IconButton(icon: const Icon(Icons.remove), onPressed: () {
                                    setState(() {
                                      c.qty -= 1;
                                      if (c.qty <= 0) _cart.removeAt(i);
                                    });
                                  }),
                                  IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => c.qty += 1)),
                                ]),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Subtotal: ₹${subtotal.toStringAsFixed(2)}'),
                              Text('Tax: ₹${taxTotal.toStringAsFixed(2)}'),
                              const SizedBox(height: 8),
                              ElevatedButton(onPressed: _createBill, child: const Text('Create Bill')),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
