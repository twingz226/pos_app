import 'package:hive_flutter/hive_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:math';
import '../models/models.dart';

/// Box name constants — centralised so nothing hard-codes strings elsewhere.
class HiveBoxes {
  static const String users = 'users';
  static const String products = 'products';
  static const String transactions = 'transactions';
}

class HiveService {
  // Singleton
  static final HiveService instance = HiveService._();
  HiveService._();

  // ─── Initialisation ────────────────────────────────────────────────────────

  /// Call once in main() after Hive.initFlutter().
  static Future<void> init() async {
    // Register adapters (order doesn't matter, but register before openBox)
    Hive.registerAdapter(UserRoleAdapter());
    Hive.registerAdapter(PaymentMethodAdapter());
    Hive.registerAdapter(AppUserAdapter());
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(TransactionItemAdapter());
    Hive.registerAdapter(SaleTransactionAdapter());

    // Open boxes
    await Hive.openBox<AppUser>(HiveBoxes.users);
    await Hive.openBox<Product>(HiveBoxes.products);
    await Hive.openBox<SaleTransaction>(HiveBoxes.transactions);

    // Seed initial data if boxes are empty
    await _seedIfEmpty();
  }

  // ─── Box Accessors ─────────────────────────────────────────────────────────

  Box<AppUser> get _users => Hive.box<AppUser>(HiveBoxes.users);
  Box<Product> get _products => Hive.box<Product>(HiveBoxes.products);
  Box<SaleTransaction> get _transactions =>
      Hive.box<SaleTransaction>(HiveBoxes.transactions);

  // ─── Password Hashing ──────────────────────────────────────────────────────

  String hashPassword(String password) {
    final bytes = utf8.encode('$password:pos_secure_salt_v2');
    return sha256.convert(bytes).toString();
  }

  // ─── Seeding ───────────────────────────────────────────────────────────────

  static Future<void> _seedIfEmpty() async {
    final users = Hive.box<AppUser>(HiveBoxes.users);
    if (users.isNotEmpty) return; // Already seeded

    final svc = HiveService.instance;

    // Seed admin
    await svc._users.put(
      'admin-001',
      AppUser(
        id: 'admin-001',
        name: 'System Admin',
        email: 'admin@posapp.com',
        username: 'admin',
        passwordHash: svc.hashPassword('Admin@123'),
        role: UserRole.admin,
        pin: '1234',
        lastLogin: DateTime.now(),
      ),
    );

    // Seed cashier
    await svc._users.put(
      'cashier-001',
      AppUser(
        id: 'cashier-001',
        name: 'John Cashier',
        email: 'cashier@posapp.com',
        username: 'cashier',
        passwordHash: svc.hashPassword('Cashier@123'),
        role: UserRole.cashier,
        pin: '5678',
        lastLogin: DateTime.now(),
      ),
    );

    await svc._seedProducts();
    await svc._seedTransactions();
  }

  Future<void> _seedProducts() async {
    final now = DateTime.now();
    final rawProducts = [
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
    for (var i = 0; i < rawProducts.length; i++) {
      final p = rawProducts[i];
      final id = 'prod-${(i + 1).toString().padLeft(3, '0')}';
      await _products.put(
        id,
        Product(
          id: id,
          name: p[0] as String,
          sku: p[1] as String,
          category: p[2] as String,
          price: (p[3] as num).toDouble(),
          costPrice: (p[4] as num).toDouble(),
          stock: p[5] as int,
          lowStockThreshold: p[6] as int,
          barcode: '${1000000000 + rng.nextInt(999999999)}',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  Future<void> _seedTransactions() async {
    final rng = Random();
    for (int d = 6; d >= 0; d--) {
      final date = DateTime.now().subtract(Duration(days: d));
      final txCount = 3 + rng.nextInt(8);
      for (int t = 0; t < txCount; t++) {
        final items = [
          const TransactionItem(
            productId: 'prod-001',
            productName: 'Wireless Earbuds Pro',
            quantity: 1,
            unitPrice: 89.99,
          ),
          TransactionItem(
            productId: 'prod-005',
            productName: 'Iced Coffee 500ml',
            quantity: 2 + rng.nextInt(3),
            unitPrice: 3.50,
          ),
        ];
        final subtotal = items.fold(0.0, (s, i) => s + i.total);
        final tax = subtotal * 0.1;
        final total = subtotal + tax;
        final txId = 'txn-seed-$d-$t';
        await _transactions.put(
          txId,
          SaleTransaction(
            id: txId,
            items: items,
            subtotal: subtotal,
            discount: 0,
            tax: tax,
            total: total,
            amountPaid: total + (rng.nextInt(20) * 1.0),
            change: rng.nextInt(20) * 1.0,
            paymentMethod:
                PaymentMethod.values[rng.nextInt(PaymentMethod.values.length)],
            cashierId: 'admin-001',
            cashierName: 'System Admin',
            createdAt: date,
          ),
        );
      }
    }
  }

  // ─── Users ─────────────────────────────────────────────────────────────────

  List<AppUser> getUsers() => _users.values.toList();

  AppUser? getUserByUsername(String username) {
    try {
      return _users.values.firstWhere(
        (u) => u.username == username.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  AppUser? getUserById(String id) => _users.get(id);

  Future<void> saveUser(AppUser user) => _users.put(user.id, user);

  Future<void> insertUser(AppUser user) => _users.put(user.id, user);

  // ─── Products ──────────────────────────────────────────────────────────────

  List<Product> getProducts({
    String? category,
    String? search,
    bool activeOnly = true,
  }) {
    var all = _products.values.toList();
    if (activeOnly) all = all.where((p) => p.isActive).toList();
    if (category != null && category != 'All') {
      all = all.where((p) => p.category == category).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      all = all
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q) ||
              (p.barcode ?? '') == search)
          .toList();
    }
    all.sort((a, b) => a.name.compareTo(b.name));
    return all;
  }

  Future<void> insertProduct(Product product) =>
      _products.put(product.id, product);

  Future<void> updateProduct(Product product) =>
      _products.put(product.id, product);

  Future<void> updateStock(String id, int stock) async {
    final product = _products.get(id);
    if (product == null) return;
    await _products.put(
      id,
      Product(
        id: product.id,
        name: product.name,
        sku: product.sku,
        category: product.category,
        price: product.price,
        costPrice: product.costPrice,
        stock: stock,
        lowStockThreshold: product.lowStockThreshold,
        imageUrl: product.imageUrl,
        barcode: product.barcode,
        description: product.description,
        isActive: product.isActive,
        createdAt: product.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteProduct(String id) async {
    final product = _products.get(id);
    if (product == null) return;
    await _products.put(
      id,
      Product(
        id: product.id,
        name: product.name,
        sku: product.sku,
        category: product.category,
        price: product.price,
        costPrice: product.costPrice,
        stock: product.stock,
        lowStockThreshold: product.lowStockThreshold,
        imageUrl: product.imageUrl,
        barcode: product.barcode,
        description: product.description,
        isActive: false, // soft delete
        createdAt: product.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
  }

  // ─── Transactions ──────────────────────────────────────────────────────────

  Future<void> insertTransaction(SaleTransaction tx) =>
      _transactions.put(tx.id, tx);

  List<SaleTransaction> getTransactions({DateTime? from, DateTime? to}) {
    var all = _transactions.values.toList();
    if (from != null) all = all.where((t) => !t.createdAt.isBefore(from)).toList();
    if (to != null) all = all.where((t) => !t.createdAt.isAfter(to)).toList();
    all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return all;
  }

  Map<String, dynamic> getTodayStats() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final txs = _transactions.values
        .where((t) => !t.createdAt.isBefore(startOfDay))
        .toList();
    final revenue = txs.fold(0.0, (s, t) => s + t.total);
    return {'count': txs.length, 'revenue': revenue};
  }

  List<Map<String, dynamic>> getWeeklySales() {
    final result = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));
      final startOfDay = DateTime(day.year, day.month, day.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final txs = _transactions.values
          .where((t) =>
              !t.createdAt.isBefore(startOfDay) &&
              t.createdAt.isBefore(endOfDay))
          .toList();
      final revenue = txs.fold(0.0, (s, t) => s + t.total);
      result.add({'date': day, 'revenue': revenue, 'count': txs.length});
    }
    return result;
  }
}
