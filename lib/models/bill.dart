class BillItem {
  int? id;
  int itemId;
  String name;
  int qty;
  double unitPrice;
  double taxPercent;

  BillItem({this.id, required this.itemId, required this.name, this.qty = 1, required this.unitPrice, this.taxPercent = 0});

  double get lineTotal => qty * unitPrice;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'itemId': itemId,
      'name': name,
      'qty': qty,
      'unitPrice': unitPrice,
      'taxPercent': taxPercent,
    };
  }

  factory BillItem.fromMap(Map<String, Object?> m) {
    return BillItem(
      id: m['id'] as int?,
      itemId: m['itemId'] as int,
      name: m['name'] as String,
      qty: (m['qty'] as num).toInt(),
      unitPrice: (m['unitPrice'] as num).toDouble(),
      taxPercent: (m['taxPercent'] as num).toDouble(),
    );
  }
}

class Bill {
  int? id;
  String date;
  double total;
  double taxTotal;

  Bill({this.id, required this.date, required this.total, required this.taxTotal});

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date': date,
      'total': total,
      'taxTotal': taxTotal,
    };
  }

  factory Bill.fromMap(Map<String, Object?> m) {
    return Bill(
      id: m['id'] as int?,
      date: m['date'] as String,
      total: (m['total'] as num).toDouble(),
      taxTotal: (m['taxTotal'] as num).toDouble(),
    );
  }
}
