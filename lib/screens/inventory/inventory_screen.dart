import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/inventory_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchCtrl = TextEditingController();
  final _currency = NumberFormat.currency(symbol: '\$');

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<InventoryProvider>().loadProducts());
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Inventory'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textMuted,
          tabs: const [
            Tab(text: 'All Products'),
            Tab(text: 'Low Stock'),
            Tab(text: 'Out of Stock'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddProductSheet(),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Product',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          _buildCategoryFilter(),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _buildProductList(filterType: 'all'),
                _buildProductList(filterType: 'low'),
                _buildProductList(filterType: 'out'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<InventoryProvider>(builder: (_, inv, __) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isVerySmall = constraints.maxWidth < 380;
          final isSmall = constraints.maxWidth < 450;

          if (isVerySmall) {
            // Stack everything vertically for very small screens
            return Container(
              padding: EdgeInsets.all(Responsive.pad(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _statChip('Total', inv.totalProducts.toString(),
                            AppTheme.primary,
                            isSmall: true),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _statChip(
                            'Low Stock',
                            inv.lowStockProducts.length.toString(),
                            AppTheme.warning,
                            isSmall: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _statChip(
                            'Out',
                            inv.outOfStockProducts.length.toString(),
                            AppTheme.accent,
                            isSmall: true),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Inventory Value',
                                style: TextStyle(
                                    color: AppTheme.textMuted, fontSize: 9)),
                            Text(
                              _currency.format(inv.totalInventoryValue),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(color: AppTheme.secondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          } else if (isSmall) {
            // Two-row layout for small screens
            return Container(
              padding: EdgeInsets.all(Responsive.pad(context)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _statChip('Total', inv.totalProducts.toString(),
                            AppTheme.primary),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 2,
                        child: _statChip(
                            'Low Stock',
                            inv.lowStockProducts.length.toString(),
                            AppTheme.warning),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _statChip(
                            'Out',
                            inv.outOfStockProducts.length.toString(),
                            AppTheme.accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Inventory Value',
                              style: TextStyle(
                                  color: AppTheme.textMuted, fontSize: 10)),
                          Text(
                            _currency.format(inv.totalInventoryValue),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: AppTheme.secondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          } else {
            // Original horizontal layout for larger screens
            return Container(
              padding: EdgeInsets.all(Responsive.pad(context)),
              child: Row(
                children: [
                  Expanded(
                    child: _statChip('Total', inv.totalProducts.toString(),
                        AppTheme.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statChip(
                        'Low Stock',
                        inv.lowStockProducts.length.toString(),
                        AppTheme.warning),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statChip(
                        'Out',
                        inv.outOfStockProducts.length.toString(),
                        AppTheme.accent),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Inventory Value',
                            style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 10)),
                        Text(
                          _currency.format(inv.totalInventoryValue),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppTheme.secondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
        },
      );
    });
  }

  Widget _statChip(String label, String value, Color color,
      {bool isSmall = false}) {
    final padding = isSmall
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 6);
    final valueFontSize = isSmall ? 12.0 : 14.0;
    final labelFontSize = isSmall ? 8.0 : 9.0;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: valueFontSize)),
          Text(label,
              style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: labelFontSize)),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.pad(context), vertical: 4),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: AppTheme.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search by name, SKU...',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    context.read<InventoryProvider>().setSearch('');
                  })
              : null,
        ),
        onChanged: context.read<InventoryProvider>().setSearch,
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Consumer<InventoryProvider>(builder: (_, inv, __) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = Responsive.pad(context);
          final isSmallScreen = Responsive.w(context) < 400;

          return SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 8 : horizontalPadding,
                  vertical: 4),
              itemCount: inv.categories.length,
              itemBuilder: (_, i) {
                final cat = inv.categories[i];
                final isSelected = cat == inv.selectedCategory;
                final chipPadding = isSmallScreen
                    ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
                    : const EdgeInsets.symmetric(horizontal: 14, vertical: 6);

                return Padding(
                  padding: EdgeInsets.only(right: isSmallScreen ? 6 : 8),
                  child: GestureDetector(
                    onTap: () => inv.setCategory(cat),
                    child: AnimatedContainer(
                      duration: 150.ms,
                      padding: chipPadding,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.bgCardElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.borderColor,
                        ),
                      ),
                      child: Text(cat,
                          style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontSize: isSmallScreen ? 11 : 12,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400)),
                    ),
                  ),
                );
              },
            ),
          );
        },
      );
    });
  }

  Widget _buildProductList({required String filterType}) {
    return Consumer<InventoryProvider>(builder: (_, inv, __) {
      if (inv.isLoading) {
        return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary));
      }

      List<Product> products;
      switch (filterType) {
        case 'low':
          products = inv.lowStockProducts;
          break;
        case 'out':
          products = inv.outOfStockProducts;
          break;
        default:
          products = inv.products;
      }

      if (products.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2_outlined,
                  color: AppTheme.textMuted, size: 56),
              const SizedBox(height: 16),
              Text('No products found',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppTheme.textMuted)),
            ],
          ),
        );
      }

      return Responsive.isWide(context)
          ? GridView.builder(
              padding: EdgeInsets.fromLTRB(
                  Responsive.pad(context), 8, Responsive.pad(context), 100),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridCols(context,
                    mobile: 1, tablet: 2, desktop: 3),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.8,
              ),
              itemCount: products.length,
              itemBuilder: (_, i) => _buildProductTile(products[i], i, inv),
            )
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(
                  Responsive.pad(context), 8, Responsive.pad(context), 100),
              itemCount: products.length,
              itemBuilder: (_, i) => _buildProductTile(products[i], i, inv),
            );
    });
  }

  Widget _buildProductTile(Product p, int index, InventoryProvider inv) {
    final statusColor = p.isOutOfStock
        ? AppTheme.accent
        : p.isLowStock
            ? AppTheme.warning
            : AppTheme.secondary;
    final statusLabel = p.isOutOfStock
        ? 'Out'
        : p.isLowStock
            ? 'Low'
            : 'OK';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: glassCard(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              p.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18),
            ),
          ),
        ),
        title: Text(p.name, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Row(
              children: [
                Flexible(
                  child: Text(p.sku,
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(p.category,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.isMobile(context)
                ? Responsive.w(context) * 0.25
                : Responsive.w(context) * 0.35,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currency.format(p.price),
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle, color: statusColor),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${p.stock} / $statusLabel',
                            style: TextStyle(
                                color: statusColor,
                                fontSize: Responsive.isMobile(context) ? 9 : 11,
                                fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppTheme.textMuted, size: 18),
                onPressed: () => _showProductOptions(p, inv),
                padding: const EdgeInsets.all(2),
                constraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: index * 30))
        .slideX(begin: -0.05, delay: Duration(milliseconds: index * 30));
  }

  void _showProductOptions(Product p, InventoryProvider inv) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  color: AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(2)),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppTheme.primary),
              title: const Text('Edit Product',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _showAddProductSheet(product: p);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.add_box_outlined, color: AppTheme.secondary),
              title: const Text('Adjust Stock',
                  style: TextStyle(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _showStockAdjustDialog(p, inv);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppTheme.accent),
              title: const Text('Delete Product',
                  style: TextStyle(color: AppTheme.accent)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(p, inv);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showStockAdjustDialog(Product p, InventoryProvider inv) {
    int adjustment = 0;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Adjust Stock: ${p.name}',
              style:
                  const TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Current Stock: ${p.stock}',
                  style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => setS(() => adjustment--),
                    icon: const Icon(Icons.remove_circle_outline,
                        color: AppTheme.accent, size: 28),
                  ),
                  Container(
                    width: 80,
                    alignment: Alignment.center,
                    child: Text(
                      adjustment >= 0 ? '+$adjustment' : '$adjustment',
                      style: TextStyle(
                        color: adjustment >= 0
                            ? AppTheme.secondary
                            : AppTheme.accent,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setS(() => adjustment++),
                    icon: const Icon(Icons.add_circle_outline,
                        color: AppTheme.secondary, size: 28),
                  ),
                ],
              ),
              Text('New Stock: ${p.stock + adjustment}',
                  style: const TextStyle(
                      color: AppTheme.primary, fontWeight: FontWeight.w600)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: adjustment != 0
                  ? () {
                      inv.adjustStock(p.id, adjustment);
                      Navigator.pop(ctx);
                    }
                  : null,
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Product p, InventoryProvider inv) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Text('Are you sure you want to delete "${p.name}"?',
            style: const TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              inv.deleteProduct(p.id);
              Navigator.pop(context);
            },
            child:
                const Text('Delete', style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
  }

  void _showAddProductSheet({Product? product}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _ProductFormSheet(
        product: product,
        onSave: (p) {
          final inv = context.read<InventoryProvider>();
          if (product != null) {
            inv.updateProduct(p);
          } else {
            inv.addProduct(p);
          }
        },
      ),
    );
  }
}

// ── Product Form Sheet ────────────────────────────────────────────────────────
class _ProductFormSheet extends StatefulWidget {
  final Product? product;
  final Function(Product) onSave;
  const _ProductFormSheet({this.product, required this.onSave});

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _form = GlobalKey<FormState>();
  late TextEditingController _name, _sku, _price, _cost, _stock, _category;

  final _categories = [
    'Electronics',
    'Beverages',
    'Snacks',
    'Dairy',
    'Personal Care',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _sku = TextEditingController(text: p?.sku ?? '');
    _price = TextEditingController(text: p?.price.toString() ?? '');
    _cost = TextEditingController(text: p?.costPrice.toString() ?? '');
    _stock = TextEditingController(text: p?.stock.toString() ?? '');
    _category = TextEditingController(text: p?.category ?? _categories[0]);
  }

  @override
  void dispose() {
    for (final c in [_name, _sku, _price, _cost, _stock, _category]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final now = DateTime.now();
    final p = Product(
      id: widget.product?.id ?? '',
      name: _name.text.trim(),
      sku: _sku.text.trim(),
      category: _category.text.trim(),
      price: double.parse(_price.text),
      costPrice: double.parse(_cost.text),
      stock: int.parse(_stock.text),
      createdAt: widget.product?.createdAt ?? now,
      updatedAt: now,
    );
    widget.onSave(p);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppTheme.borderLight,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.product != null ? 'Edit Product' : 'Add Product',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              _field(_name, 'Product Name', Icons.label_outline_rounded),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_sku, 'SKU', Icons.qr_code_rounded)),
                  if (!Responsive.isMobile(context)) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category.text.isNotEmpty &&
                                _categories.contains(_category.text)
                            ? _category.text
                            : _categories[0],
                        dropdownColor: AppTheme.bgCard,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                        items: _categories
                            .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c,
                                    style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontSize: 13))))
                            .toList(),
                        onChanged: (v) => _category.text = v ?? '',
                      ),
                    ),
                  ],
                ],
              ),
              if (Responsive.isMobile(context)) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category.text.isNotEmpty &&
                          _categories.contains(_category.text)
                      ? _category.text
                      : _categories[0],
                  dropdownColor: AppTheme.bgCard,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: _categories
                      .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c,
                              style: const TextStyle(
                                  color: AppTheme.textPrimary, fontSize: 13))))
                      .toList(),
                  onChanged: (v) => _category.text = v ?? '',
                ),
              ],
              const SizedBox(height: 12),
              if (Responsive.isMobile(context)) ...[
                // Mobile: 1 field per row
                _field(_price, 'Price (\$)', Icons.attach_money_rounded,
                    isNumber: true),
                const SizedBox(height: 12),
                _field(_cost, 'Cost (\$)', Icons.money_off_rounded,
                    isNumber: true),
                const SizedBox(height: 12),
                _field(_stock, 'Stock', Icons.inventory_rounded, isInt: true),
              ] else if (Responsive.isTablet(context)) ...[
                // Tablet: 2 fields per row
                Row(
                  children: [
                    Expanded(
                        child: _field(
                            _price, 'Price (\$)', Icons.attach_money_rounded,
                            isNumber: true)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field(
                            _cost, 'Cost (\$)', Icons.money_off_rounded,
                            isNumber: true)),
                  ],
                ),
                const SizedBox(height: 12),
                _field(_stock, 'Stock', Icons.inventory_rounded, isInt: true),
              ] else ...[
                // Desktop: 3 fields per row (original layout)
                Row(
                  children: [
                    Expanded(
                        child: _field(
                            _price, 'Price (\$)', Icons.attach_money_rounded,
                            isNumber: true)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field(
                            _cost, 'Cost (\$)', Icons.money_off_rounded,
                            isNumber: true)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _field(_stock, 'Stock', Icons.inventory_rounded,
                            isInt: true)),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(
                    widget.product != null ? 'Update Product' : 'Add Product',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {bool isNumber = false, bool isInt = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber || isInt
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration:
          InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 18)),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        if (isNumber && double.tryParse(v) == null) return 'Invalid';
        if (isInt && int.tryParse(v) == null) return 'Invalid';
        return null;
      },
    );
  }
}
