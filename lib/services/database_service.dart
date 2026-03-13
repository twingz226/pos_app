import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';
import 'dart:convert';
import 'dart:math';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  static DatabaseService get instance => _instance;
  DatabaseService._();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'pos_app.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''CREATE TABLE users (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, email TEXT NOT NULL,
      username TEXT UNIQUE NOT NULL, passwordHash TEXT NOT NULL,
      role INTEGER DEFAULT 2, pin TEXT, isActive INTEGER DEFAULT 1,
      lastLogin TEXT NOT NULL, failedAttempts INTEGER DEFAULT 0, lockUntil TEXT
    )''');

    await db.execute('''CREATE TABLE products (
      id TEXT PRIMARY KEY, name TEXT NOT NULL, sku TEXT NOT NULL,
      category TEXT NOT NULL, price REAL NOT NULL, costPrice REAL NOT NULL,
      stock INTEGER NOT NULL, lowStockThreshold INTEGER DEFAULT 10,
      imageUrl TEXT, barcode TEXT, description TEXT, isActive INTEGER DEFAULT 1,
      createdAt TEXT NOT NULL, updatedAt TEXT NOT NULL
    )''');

    await db.execute('''CREATE TABLE transactions (
      id TEXT PRIMARY KEY, itemsJson TEXT NOT NULL,
      subtotal REAL NOT NULL, discount REAL DEFAULT 0, tax REAL DEFAULT 0,
      total REAL NOT NULL, amountPaid REAL NOT NULL, change REAL DEFAULT 0,
      paymentMethod INTEGER DEFAULT 0, cashierId TEXT NOT NULL,
      cashierName TEXT NOT NULL, createdAt TEXT NOT NULL
    )''');

    // Seed admin
    await db.insert('users', {
      'id': 'admin-001', 'name': 'System Admin', 'email': 'admin@posapp.com',
      'username': 'admin', 'passwordHash': hashPassword('Admin@123'),
      'role': 0, 'pin': '1234', 'isActive': 1,
      'lastLogin': DateTime.now().toIso8601String(), 'failedAttempts': 0,
    });
    // Seed cashier
    await db.insert('users', {
      'id': 'cashier-001', 'name': 'John Cashier', 'email': 'cashier@posapp.com',
      'username': 'cashier', 'passwordHash': hashPassword('Cashier@123'),
      'role': 2, 'pin': '5678', 'isActive': 1,
      'lastLogin': DateTime.now().toIso8601String(), 'failedAttempts': 0,
    });

    await _seedProducts(db);
  }

  String hashPassword(String password) {
    final bytes = utf8.encode('$password:pos_secure_salt_v2');
    var h = 5381;
    for (var b in bytes) { h = ((h << 5) + h) ^ b; h &= 0xFFFFFFFF; }
    return h.toUnsigned(32).toRadixString(16).padLeft(8, '0');
  }

  Future<void> _seedProducts(Database db) async {
    final now = DateTime.now().toIso8601String();
    final products = [
      ['Wireless Earbuds Pro', 'ELC-001', 'Electronics', 89.99, 45.00, 28, 8],
      ['Smart Watch X', 'ELC-002', 'Electronics', 249.99, 120.00, 12, 5],
      ['USB-C Hub 7-in-1', 'ELC-003', 'Electronics', 45.99, 18.00, 45, 10],
      ['Bluetooth Speaker', 'ELC-004', 'Electronics', 69.99, 32.00, 8, 5],
      ['Iced Coffee 500ml', 'BEV-001', 'Beverages', 3.50, 1.20, 200, 30],
      ['Green Tea Pack', 'BEV-002', 'Beverages', 2.99, 0.80, 150, 30],
      ['Energy Drink 250ml', 'BEV-003', 'Beverages', 2.50, 0.90, 180, 40],
      ['Mineral Water 1L', 'BEV-004', 'Beverages', 1.50, 0.40, 300, 50],
      ['Potato Chips 150g', 'SNK-001', 'Snacks', 2.99, 1.00, 120, 25],
      ['Mixed Nuts 200g', 'SNK-002', 'Snacks', 5.99, 2.50, 85, 20],
      ['Granola Bar 6pk', 'SNK-003', 'Snacks', 4.49, 1.80, 95, 20],
      ['Dark Chocolate 100g', 'SNK-004', 'Snacks', 3.99, 1.60, 60, 15],
      ['Greek Yogurt 400g', 'DAI-001', 'Dairy', 3.49, 1.30, 45, 15],
      ['Cheddar Cheese 250g', 'DAI-002', 'Dairy', 4.99, 2.10, 7, 10],
      ['Whole Milk 1L', 'DAI-003', 'Dairy', 2.29, 0.90, 80, 20],
      ['Shampoo 400ml', 'PCR-001', 'Personal Care', 8.99, 3.50, 55, 15],
      ['Face Wash 150ml', 'PCR-002', 'Personal Care', 6.99, 2.80, 3, 10],
      ['Sunscreen SPF50', 'PCR-003', 'Personal Care', 12.99, 5.20, 35, 10],
    ];

    final rng = Random();
    for (var i = 0; i < products.length; i++) {
      final p = products[i];
      await db.insert('products', {
        'id': 'prod-${(i + 1).toString().padLeft(3, '0')}',
        'name': p[0], 'sku': p[1], 'category': p[2], 'price': p[3],
        'costPrice': p[4], 'stock': p[5], 'lowStockThreshold': p[6],
        'barcode': '${1000000000 + rng.nextInt(999999999)}',
        'isActive': 1, 'createdAt': now, 'updatedAt': now,
      });
    }

    // Seed some past transactions
    await _seedTransactions(db);
  }

  Future<void> _seedTransactions(Database db) async {
    final rng = Random();
    for (int d = 6; d >= 0; d--) {
      final date = DateTime.now().subtract(Duration(days: d));
      final txCount = 3 + rng.nextInt(8);
      for (int t = 0; t < txCount; t++) {
        final items = [
          TransactionItem(productId: 'prod-001', productName: 'Wireless Earbuds Pro', quantity: 1, unitPrice: 89.99),
          TransactionItem(productId: 'prod-005', productName: 'Iced Coffee 500ml', quantity: 2 + rng.nextInt(3), unitPrice: 3.50),
        ];
        final subtotal = items.fold(0.0, (s, i) => s + i.total);
        final tax = subtotal * 0.1;
        final total = subtotal + tax;
        await db.insert('transactions', {
          'id': 'txn-seed-$d-$t',
          'itemsJson': jsonEncode(items.map((i) => i.toMap()).toList()),
          'subtotal': subtotal, 'discount': 0, 'tax': tax, 'total': total,
          'amountPaid': total + (rng.nextInt(20) * 1.0), 'change': rng.nextInt(20) * 1.0,
          'paymentMethod': rng.nextInt(PaymentMethod.values.length),
          'cashierId': 'admin-001', 'cashierName': 'System Admin',
          'createdAt': date.toIso8601String(),
        });
      }
    }
  }

  // ─── Users ────────────────────────────────────────────────────────────────
  Future<AppUser?> getUserByUsername(String username) async {
    final d = await db;
    final rows = await d.query('users', where: 'username = ?', whereArgs: [username]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<List<AppUser>> getUsers() async {
    final d = await db;
    return (await d.query('users')).map(AppUser.fromMap).toList();
  }

  Future<void> updateUser(AppUser user) async {
    final d = await db;
    await d.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> insertUser(AppUser user) async {
    final d = await db;
    await d.insert('users', user.toMap());
  }

  // ─── Products ─────────────────────────────────────────────────────────────
  Future<List<Product>> getProducts({String? category, String? search, bool activeOnly = true}) async {
    final d = await db;
    String where = activeOnly ? 'isActive = 1' : '1=1';
    List<Object?> args = [];
    if (category != null && category != 'All') { where += ' AND category = ?'; args.add(category); }
    if (search != null && search.isNotEmpty) {
      where += ' AND (name LIKE ? OR sku LIKE ? OR barcode = ?)';
      args.addAll(['%$search%', '%$search%', search]);
    }
    return (await d.query('products', where: where, whereArgs: args.isEmpty ? null : args, orderBy: 'name ASC')).map(Product.fromMap).toList();
  }

  Future<void> insertProduct(Product p) async => (await db).insert('products', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  Future<void> updateProduct(Product p) async => (await db).update('products', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  Future<void> updateStock(String id, int stock) async => (await db).update('products', {'stock': stock, 'updatedAt': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [id]);
  Future<void> deleteProduct(String id) async => (await db).update('products', {'isActive': 0}, where: 'id = ?', whereArgs: [id]);

  // ─── Transactions ─────────────────────────────────────────────────────────
  Future<void> insertTransaction(SaleTransaction tx) async {
    final d = await db;
    await d.insert('transactions', {
      'id': tx.id, 'itemsJson': jsonEncode(tx.items.map((i) => i.toMap()).toList()),
      'subtotal': tx.subtotal, 'discount': tx.discount, 'tax': tx.tax,
      'total': tx.total, 'amountPaid': tx.amountPaid, 'change': tx.change,
      'paymentMethod': tx.paymentMethod.index, 'cashierId': tx.cashierId,
      'cashierName': tx.cashierName, 'createdAt': tx.createdAt.toIso8601String(),
    });
  }

  Future<List<SaleTransaction>> getTransactions({DateTime? from, DateTime? to}) async {
    final d = await db;
    String? where; List<Object?>? args;
    if (from != null && to != null) {
      where = 'createdAt >= ? AND createdAt <= ?';
      args = [from.toIso8601String(), to.toIso8601String()];
    }
    return (await d.query('transactions', where: where, whereArgs: args, orderBy: 'createdAt DESC')).map((m) {
      final items = (jsonDecode(m['itemsJson'] as String) as List).map((i) => TransactionItem.fromMap(i as Map<String, dynamic>)).toList();
      return SaleTransaction(
        id: m['id'] as String, items: items,
        subtotal: (m['subtotal'] as num).toDouble(), discount: (m['discount'] as num).toDouble(),
        tax: (m['tax'] as num).toDouble(), total: (m['total'] as num).toDouble(),
        amountPaid: (m['amountPaid'] as num).toDouble(), change: (m['change'] as num).toDouble(),
        paymentMethod: PaymentMethod.values[m['paymentMethod'] as int],
        cashierId: m['cashierId'] as String, cashierName: m['cashierName'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
    }).toList();
  }

  Future<Map<String, dynamic>> getTodayStats() async {
    final d = await db;
    final prefix = DateTime.now().toIso8601String().substring(0, 10);
    final r = await d.rawQuery("SELECT COUNT(*) as count, COALESCE(SUM(total),0) as revenue FROM transactions WHERE createdAt LIKE '$prefix%'");
    return r.first;
  }

  Future<List<Map<String, dynamic>>> getWeeklySales() async {
    final d = await db;
    final List<Map<String, dynamic>> result = [];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));
      final prefix = day.toIso8601String().substring(0, 10);
      final r = await d.rawQuery("SELECT COALESCE(SUM(total),0) as revenue, COUNT(*) as count FROM transactions WHERE createdAt LIKE '$prefix%'");
      result.add({'date': day, 'revenue': (r.first['revenue'] as num).toDouble(), 'count': r.first['count']});
    }
    return result;
  }
}
