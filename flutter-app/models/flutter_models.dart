// ─── Item Model ───────────────────────────────────────
class Item {
  final int id;
  final String name;
  final String? sku;
  final int? categoryId;
  final int? supplierId;
  final int stock;
  final int minStock;
  final double price;
  final String? unit;
  final String? expiryDate;
  final String? categoryName;
  final String? supplierName;

  Item({
    required this.id,
    required this.name,
    this.sku,
    this.categoryId,
    this.supplierId,
    required this.stock,
    required this.minStock,
    required this.price,
    this.unit,
    this.expiryDate,
    this.categoryName,
    this.supplierName,
  });

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id:           j['id'],
        name:         j['name'],
        sku:          j['sku'],
        categoryId:   j['category_id'],
        supplierId:   j['supplier_id'],
        stock:        j['stock'] ?? 0,
        minStock:     j['min_stock'] ?? 5,
        price:        double.tryParse(j['price'].toString()) ?? 0,
        unit:         j['unit'],
        expiryDate:   j['expiry_date']?.toString().split('T').first,
        categoryName: j['category_name'],
        supplierName: j['supplier_name'],
      );

  Map<String, dynamic> toJson() => {
        'name':        name,
        'sku':         sku,
        'category_id': categoryId,
        'supplier_id': supplierId,
        'stock':       stock,
        'min_stock':   minStock,
        'price':       price,
        'unit':        unit,
        'expiry_date': expiryDate,
      };

  bool get isLowStock => stock <= minStock;

  String get expiryStatus {
    if (expiryDate == null) return 'ok';
    final exp  = DateTime.tryParse(expiryDate!);
    if (exp == null) return 'ok';
    final now  = DateTime.now();
    final diff = exp.difference(now).inDays;
    if (diff < 0)  return 'expired';
    if (diff <= 7) return 'expiring_soon';
    return 'ok';
  }
}

// ─── Category Model ───────────────────────────────────
class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: j['id'], name: j['name']);

  Map<String, dynamic> toJson() => {'name': name};
}

// ─── Supplier Model ───────────────────────────────────
class Supplier {
  final int id;
  final String name;
  final String? contact;
  final String? phone;

  Supplier({required this.id, required this.name, this.contact, this.phone});

  factory Supplier.fromJson(Map<String, dynamic> j) => Supplier(
        id:      j['id'],
        name:    j['name'],
        contact: j['contact'],
        phone:   j['phone'],
      );

  Map<String, dynamic> toJson() => {
        'name':    name,
        'contact': contact,
        'phone':   phone,
      };
}

// ─── Transaction Model ────────────────────────────────
class Transaction {
  final int id;
  final int itemId;
  final String type;
  final int quantity;
  final String? note;
  final String? itemName;
  final String? createdAt;

  Transaction({
    required this.id,
    required this.itemId,
    required this.type,
    required this.quantity,
    this.note,
    this.itemName,
    this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> j) => Transaction(
        id:        j['id'],
        itemId:    j['item_id'],
        type:      j['type'],
        quantity:  j['quantity'],
        note:      j['note'],
        itemName:  j['item_name'],
        createdAt: j['created_at'],
      );
}
