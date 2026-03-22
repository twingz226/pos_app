import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'hive_service.dart';

class InventoryProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filtered = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isLoading = false;

  List<Product> get products => _filtered;
  List<Product> get allProducts => _products;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  List<String> get categories {
    final cats = _products.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock && p.isActive).toList();
  List<Product> get outOfStockProducts =>
      _products.where((p) => p.isOutOfStock && p.isActive).toList();
  int get totalProducts => _products.where((p) => p.isActive).length;
  double get totalInventoryValue => _products
      .where((p) => p.isActive)
      .fold(0.0, (s, p) => s + (p.costPrice * p.stock));
  double get potentialRevenue => _products
      .where((p) => p.isActive)
      .fold(0.0, (s, p) => s + (p.price * p.stock));
  Map<String, int> get categoryProductCount {
    final map = <String, int>{};
    for (final p in _products.where((p) => p.isActive)) {
      map[p.category] = (map[p.category] ?? 0) + 1;
    }
    return map;
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _products = HiveService.instance.getProducts(activeOnly: false);
      _applyFilters();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    var result = _products.where((p) => p.isActive).toList();
    if (_selectedCategory != 'All') {
      result = result.where((p) => p.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q))
          .toList();
    }
    _filtered = result;
  }

  Future<void> addProduct(Product product) async {
    await HiveService.instance.insertProduct(product);
    await loadProducts();
  }

  Future<void> updateProduct(Product product) async {
    await HiveService.instance.updateProduct(product);
    await loadProducts();
  }

  Future<void> deleteProduct(String id) async {
    await HiveService.instance.deleteProduct(id);
    await loadProducts();
  }

  Future<void> adjustStock(String productId, int adjustment) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx >= 0) {
      final newStock = (_products[idx].stock + adjustment).clamp(0, 99999);
      await HiveService.instance.updateStock(productId, newStock);
      await loadProducts();
    }
  }
}
