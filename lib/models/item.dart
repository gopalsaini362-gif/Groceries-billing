class Item {
  int? id;
  String name;
  double price;
  double taxPercent;
  int stockQty;

  Item({this.id, required this.name, required this.price, this.taxPercent = 0, this.stockQty = 0});

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'taxPercent': taxPercent,
      'stockQty': stockQty,
    };
  }

  factory Item.fromMap(Map<String, Object?> m) {
    return Item(
      id: m['id'] as int?,
      name: m['name'] as String,
      price: (m['price'] as num).toDouble(),
      taxPercent: (m['taxPercent'] as num).toDouble(),
      stockQty: (m['stockQty'] as num).toInt(),
    );
  }
}
