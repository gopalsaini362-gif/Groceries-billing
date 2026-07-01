import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/item.dart';
import '../models/bill.dart';

class DBHelper {
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();
  static Database? _db;

  Future<Database> get database async => _db ??= await initDB();

  Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'groceries.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        taxPercent REAL DEFAULT 0,
        stockQty INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE bills (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        total REAL NOT NULL,
        taxTotal REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bill_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        billId INTEGER NOT NULL,
        itemId INTEGER NOT NULL,
        name TEXT NOT NULL,
        qty INTEGER NOT NULL,
        unitPrice REAL NOT NULL,
        taxPercent REAL DEFAULT 0,
        FOREIGN KEY(billId) REFERENCES bills(id)
      )
    ''');

    // Insert some sample items
    await db.insert('items', {'name': 'Aata 5kg', 'price': 450.0, 'taxPercent': 5.0, 'stockQty': 10});
    await db.insert('items', {'name': 'Sugar 1kg', 'price': 45.0, 'taxPercent': 5.0, 'stockQty': 25});
    await db.insert('items', {'name': 'Salt 1kg', 'price': 20.0, 'taxPercent': 0.0, 'stockQty': 40});
  }

  // Items
  Future<List<Item>> getAllItems() async {
    final db = await database;
    final rows = await db.query('items', orderBy: 'name');
    return rows.map((r) => Item.fromMap(r)).toList();
  }

  Future<int> insertItem(Item it) async {
    final db = await database;
    return await db.insert('items', it.toMap());
  }

  Future<int> updateItemStock(int id, int newStock) async {
    final db = await database;
    return await db.update('items', {'stockQty': newStock}, where: 'id = ?', whereArgs: [id]);
  }

  // Bills
  Future<int> insertBill(Bill b, List<BillItem> items) async {
    final db = await database;
    return await db.transaction<int>((txn) async {
      final billId = await txn.insert('bills', b.toMap());
      for (final it in items) {
        await txn.insert('bill_items', {
          'billId': billId,
          'itemId': it.itemId,
          'name': it.name,
          'qty': it.qty,
          'unitPrice': it.unitPrice,
          'taxPercent': it.taxPercent,
        });

        // reduce stock
        final cur = await txn.query('items', where: 'id = ?', whereArgs: [it.itemId]);
        if (cur.isNotEmpty) {
          final stock = (cur.first['stockQty'] as int);
          final newStock = stock - it.qty;
          await txn.update('items', {'stockQty': newStock}, where: 'id = ?', whereArgs: [it.itemId]);
        }
      }
      return billId;
    });
  }
}
