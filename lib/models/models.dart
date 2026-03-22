import 'package:hive/hive.dart';

part 'models.g.dart';

// ─── Type ID Registry ─────────────────────────────────────────────────────────
// UserRole        → typeId: 0
// PaymentMethod   → typeId: 1
// AppUser         → typeId: 2
// Product         → typeId: 3
// TransactionItem → typeId: 4
// SaleTransaction → typeId: 5

// ─── Enums ────────────────────────────────────────────────────────────────────
@HiveType(typeId: 0)
enum UserRole {
  @HiveField(0)
  admin,
  @HiveField(1)
  manager,
  @HiveField(2)
  cashier,
}

@HiveType(typeId: 1)
enum PaymentMethod {
  @HiveField(0)
  cash,
  @HiveField(1)
  card,
  @HiveField(2)
  gcash,
  @HiveField(3)
  maya,
}

// ─── User ─────────────────────────────────────────────────────────────────────
@HiveType(typeId: 2)
class AppUser extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String username;

  @HiveField(4)
  final String passwordHash;

  @HiveField(5)
  final UserRole role;

  @HiveField(6)
  final String? pin;

  @HiveField(7)
  bool isActive;

  @HiveField(8)
  DateTime lastLogin;

  @HiveField(9)
  int failedAttempts;

  @HiveField(10)
  DateTime? lockUntil;

  @HiveField(11)
  bool biometricEnabled;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.username,
    required this.passwordHash,
    required this.role,
    this.pin,
    this.isActive = true,
    required this.lastLogin,
    this.failedAttempts = 0,
    this.lockUntil,
    this.biometricEnabled = false,
  });

  bool get isLocked => lockUntil != null && DateTime.now().isBefore(lockUntil!);
  bool get isAdmin => role == UserRole.admin;
  bool get isManager => role == UserRole.admin || role == UserRole.manager;
}

// ─── Product ──────────────────────────────────────────────────────────────────
@HiveType(typeId: 3)
class Product extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String sku;

  @HiveField(3)
  String category;

  @HiveField(4)
  double price;

  @HiveField(5)
  double costPrice;

  @HiveField(6)
  int stock;

  @HiveField(7)
  int lowStockThreshold;

  @HiveField(8)
  String? imageUrl;

  @HiveField(9)
  String? barcode;

  @HiveField(10)
  String? description;

  @HiveField(11)
  bool isActive;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.costPrice,
    required this.stock,
    this.lowStockThreshold = 10,
    this.imageUrl,
    this.barcode,
    this.description,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLowStock => stock > 0 && stock <= lowStockThreshold;
  bool get isOutOfStock => stock <= 0;
  double get margin => price > 0 ? ((price - costPrice) / price) * 100 : 0;
  double get profit => price - costPrice;
  double get stockValue => costPrice * stock;
  double get stockRetailValue => price * stock;

  Product copyWith({
    String? name,
    double? price,
    double? costPrice,
    int? stock,
    String? category,
    String? description,
    int? lowStockThreshold,
  }) => Product(
        id: id,
        name: name ?? this.name,
        sku: sku,
        category: category ?? this.category,
        price: price ?? this.price,
        costPrice: costPrice ?? this.costPrice,
        stock: stock ?? this.stock,
        lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
        imageUrl: imageUrl,
        barcode: barcode,
        description: description ?? this.description,
        isActive: isActive,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );
}

// ─── Cart ─────────────────────────────────────────────────────────────────────
// CartItem is NOT persisted to Hive — it's a transient in-memory object.
class CartItem {
  final Product product;
  int quantity;
  double discountPercent;

  CartItem({required this.product, this.quantity = 1, this.discountPercent = 0});

  double get subtotal => product.price * quantity;
  double get discount => subtotal * (discountPercent / 100);
  double get total => subtotal - discount;
}

// ─── Transaction Item ─────────────────────────────────────────────────────────
@HiveType(typeId: 4)
class TransactionItem {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String productName;

  @HiveField(2)
  final int quantity;

  @HiveField(3)
  final double unitPrice;

  @HiveField(4)
  final double discount;

  const TransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.discount = 0,
  });

  double get total => (unitPrice * quantity) - discount;
}

// ─── Sale Transaction ─────────────────────────────────────────────────────────
@HiveType(typeId: 5)
class SaleTransaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final List<TransactionItem> items;

  @HiveField(2)
  final double subtotal;

  @HiveField(3)
  final double discount;

  @HiveField(4)
  final double tax;

  @HiveField(5)
  final double total;

  @HiveField(6)
  final double amountPaid;

  @HiveField(7)
  final double change;

  @HiveField(8)
  final PaymentMethod paymentMethod;

  @HiveField(9)
  final String cashierId;

  @HiveField(10)
  final String cashierName;

  @HiveField(11)
  final DateTime createdAt;

  SaleTransaction({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.amountPaid,
    required this.change,
    required this.paymentMethod,
    required this.cashierId,
    required this.cashierName,
    required this.createdAt,
  });

  int get itemCount => items.fold(0, (s, i) => s + i.quantity);
}
