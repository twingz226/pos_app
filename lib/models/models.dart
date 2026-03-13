// ─── Enums ────────────────────────────────────────────────────────────────────
enum UserRole { admin, manager, cashier }

enum PaymentMethod { cash, card, gcash, maya }

// ─── User ─────────────────────────────────────────────────────────────────────
class AppUser {
  final String id;
  final String name;
  final String email;
  final String username;
  final String passwordHash;
  final UserRole role;
  final String? pin;
  bool isActive;
  DateTime lastLogin;
  int failedAttempts;
  DateTime? lockUntil;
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

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'username': username,
        'passwordHash': passwordHash,
        'role': role.index,
        'pin': pin,
        'isActive': isActive ? 1 : 0,
        'lastLogin': lastLogin.toIso8601String(),
        'failedAttempts': failedAttempts,
        'lockUntil': lockUntil?.toIso8601String(),
      };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: m['id'],
        name: m['name'],
        email: m['email'],
        username: m['username'],
        passwordHash: m['passwordHash'],
        role: UserRole.values[m['role'] as int],
        pin: m['pin'],
        isActive: m['isActive'] == 1,
        lastLogin: DateTime.parse(m['lastLogin']),
        failedAttempts: m['failedAttempts'] ?? 0,
        lockUntil:
            m['lockUntil'] != null ? DateTime.tryParse(m['lockUntil']) : null,
      );
}

// ─── Product ──────────────────────────────────────────────────────────────────
class Product {
  final String id;
  String name;
  String sku;
  String category;
  double price;
  double costPrice;
  int stock;
  int lowStockThreshold;
  String? imageUrl;
  String? barcode;
  String? description;
  bool isActive;
  final DateTime createdAt;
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

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'sku': sku,
        'category': category,
        'price': price,
        'costPrice': costPrice,
        'stock': stock,
        'lowStockThreshold': lowStockThreshold,
        'imageUrl': imageUrl,
        'barcode': barcode,
        'description': description,
        'isActive': isActive ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'],
        name: m['name'],
        sku: m['sku'],
        category: m['category'],
        price: (m['price'] as num).toDouble(),
        costPrice: (m['costPrice'] as num).toDouble(),
        stock: m['stock'],
        lowStockThreshold: m['lowStockThreshold'] ?? 10,
        imageUrl: m['imageUrl'],
        barcode: m['barcode'],
        description: m['description'],
        isActive: m['isActive'] == 1,
        createdAt: DateTime.parse(m['createdAt']),
        updatedAt: DateTime.parse(m['updatedAt']),
      );

  Product copyWith(
          {String? name,
          double? price,
          double? costPrice,
          int? stock,
          String? category,
          String? description,
          int? lowStockThreshold}) =>
      Product(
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
class CartItem {
  final Product product;
  int quantity;
  double discountPercent;

  CartItem(
      {required this.product, this.quantity = 1, this.discountPercent = 0});

  double get subtotal => product.price * quantity;
  double get discount => subtotal * (discountPercent / 100);
  double get total => subtotal - discount;
}

// ─── Transaction Item ─────────────────────────────────────────────────────────
class TransactionItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double discount;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.discount = 0,
  });

  double get total => (unitPrice * quantity) - discount;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'discount': discount,
      };

  factory TransactionItem.fromMap(Map<String, dynamic> m) => TransactionItem(
        productId: m['productId'],
        productName: m['productName'],
        quantity: m['quantity'],
        unitPrice: (m['unitPrice'] as num).toDouble(),
        discount: (m['discount'] as num? ?? 0).toDouble(),
      );
}

// ─── Sale Transaction ─────────────────────────────────────────────────────────
class SaleTransaction {
  final String id;
  final List<TransactionItem> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final double amountPaid;
  final double change;
  final PaymentMethod paymentMethod;
  final String cashierId;
  final String cashierName;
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
