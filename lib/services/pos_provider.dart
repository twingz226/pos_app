import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'database_service.dart';

class PosProvider extends ChangeNotifier {
  List<CartItem> _cart = [];
  double _discountPercent = 0;
  final double _taxRate = 0.10;
  bool _isProcessing = false;

  List<CartItem> get cart => List.unmodifiable(_cart);
  bool get isProcessing => _isProcessing;
  bool get isEmpty => _cart.isEmpty;

  double get subtotal => _cart.fold(0.0, (s, i) => s + i.subtotal);
  double get itemDiscount => _cart.fold(0.0, (s, i) => s + i.discount);
  double get orderDiscount => subtotal * (_discountPercent / 100);
  double get totalDiscount => itemDiscount + orderDiscount;
  double get taxableAmount => subtotal - totalDiscount;
  double get tax => taxableAmount * _taxRate;
  double get total => taxableAmount + tax;
  int get itemCount => _cart.fold(0, (s, i) => s + i.quantity);

  void addToCart(Product product, {int quantity = 1}) {
    final idx = _cart.indexWhere((c) => c.product.id == product.id);
    if (idx >= 0) {
      if (_cart[idx].quantity + quantity <= product.stock) {
        _cart[idx].quantity += quantity;
      }
    } else {
      if (product.stock > 0) {
        _cart.add(CartItem(product: product, quantity: quantity));
      }
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    final idx = _cart.indexWhere((c) => c.product.id == productId);
    if (idx >= 0) {
      if (quantity <= 0) {
        _cart.removeAt(idx);
      } else if (quantity <= _cart[idx].product.stock) {
        _cart[idx].quantity = quantity;
      }
    }
    notifyListeners();
  }

  void clearCart() {
    _cart = [];
    _discountPercent = 0;
    notifyListeners();
  }

  Future<SaleTransaction?> processPayment(
      {required PaymentMethod method,
      required double amountPaid,
      required AppUser cashier}) async {
    if (_cart.isEmpty || amountPaid < total) return null;
    _isProcessing = true;
    notifyListeners();
    try {
      final now = DateTime.now();
      final txId = 'TXN-${now.millisecondsSinceEpoch}';
      final items = _cart
          .map((c) => TransactionItem(
              productId: c.product.id,
              productName: c.product.name,
              quantity: c.quantity,
              unitPrice: c.product.price,
              discount: c.discount))
          .toList();
      final tx = SaleTransaction(
          id: txId,
          items: items,
          subtotal: subtotal,
          discount: totalDiscount,
          tax: tax,
          total: total,
          amountPaid: amountPaid,
          change: amountPaid - total,
          paymentMethod: method,
          cashierId: cashier.id,
          cashierName: cashier.name,
          createdAt: now);
      final db = DatabaseService.instance;
      await db.insertTransaction(tx);
      for (final item in _cart) {
        await db.updateStock(
            item.product.id, item.product.stock - item.quantity);
      }
      clearCart();
      return tx;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}
