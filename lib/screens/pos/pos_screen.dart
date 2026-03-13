import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_provider.dart';
import '../../services/inventory_provider.dart';
import '../../services/pos_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchCtrl = TextEditingController();
  final _currency = NumberFormat.currency(symbol: '\$');
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<InventoryProvider>().loadProducts());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = Responsive.isWide(context);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Point of Sale'),
        actions: [
          Consumer<PosProvider>(builder: (_, pos, __) {
            if (pos.isEmpty) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: _showClearCartDialog,
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.accent, size: 18),
                label: const Text('Clear',
                    style: TextStyle(color: AppTheme.accent)),
              ),
            );
          }),
        ],
      ),
      body: isWide ? _buildWideLayout() : _buildNarrowLayout(),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      children: [
        Expanded(flex: 3, child: _buildProductPanel()),
        Container(width: 1, color: AppTheme.borderColor),
        Expanded(
            flex: 2,
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: _buildCartPanel())),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      children: [
        Expanded(child: _buildProductPanel()),
        _buildCartSummaryBar(),
      ],
    );
  }

  Widget _buildProductPanel() {
    return Consumer<InventoryProvider>(builder: (_, inv, __) {
      final cats = inv.categories;

      return Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search products or scan barcode...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          inv.setSearch('');
                        })
                    : null,
              ),
              onChanged: inv.setSearch,
            ),
          ),

          // Category tabs
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: cats.length,
              itemBuilder: (_, i) {
                final cat = cats[i];
                final isSelected = cat == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedCategory = cat);
                      inv.setCategory(cat);
                    },
                    child: AnimatedContainer(
                      duration: 200.ms,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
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
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          )),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Product grid
          Expanded(
            child: inv.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary))
                : inv.products.isEmpty
                    ? _buildEmptyState()
                    : LayoutBuilder(builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final cols = w < 380
                            ? 2
                            : w < 560
                                ? 2
                                : w < 800
                                    ? 3
                                    : 4;
                        final ratio = cols == 2
                            ? 1.0
                            : cols == 3
                                ? 1.15
                                : 1.2;
                        return GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: ratio,
                          ),
                          itemCount: inv.products.length,
                          itemBuilder: (_, i) =>
                              _buildProductCard(inv.products[i], i),
                        );
                      }),
          ),
        ],
      );
    });
  }

  Widget _buildProductCard(Product product, int index) {
    final isOutOfStock = product.isOutOfStock;
    return Consumer<PosProvider>(builder: (_, pos, __) {
      final inCart =
          pos.cart.where((c) => c.product.id == product.id).firstOrNull;

      return GestureDetector(
        onTap: isOutOfStock ? null : () => pos.addToCart(product),
        child: AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: inCart != null
                ? AppTheme.primary.withValues(alpha: 0.12)
                : AppTheme.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: inCart != null
                  ? AppTheme.primary.withValues(alpha: 0.4)
                  : AppTheme.borderColor,
              width: inCart != null ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: isOutOfStock
                          ? const LinearGradient(
                              colors: [Color(0xFF2A3044), Color(0xFF2A3044)])
                          : AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _categoryIcon(product.category),
                      color: isOutOfStock ? AppTheme.textMuted : Colors.white,
                      size: 18,
                    ),
                  ),
                  if (inCart != null)
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${inCart.quantity}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                product.name,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: isOutOfStock
                          ? AppTheme.textMuted
                          : AppTheme.textPrimary,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    NumberFormat.currency(symbol: '\$').format(product.price),
                    style: TextStyle(
                      color:
                          isOutOfStock ? AppTheme.textMuted : AppTheme.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isOutOfStock)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Out',
                          style: TextStyle(
                              color: AppTheme.accent,
                              fontSize: 9,
                              fontWeight: FontWeight.w600)),
                    )
                  else
                    Text(
                      'Stock: ${product.stock}',
                      style: TextStyle(
                        color: product.isLowStock
                            ? AppTheme.warning
                            : AppTheme.textMuted,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: index * 30)).scale(
            begin: const Offset(0.95, 0.95),
            delay: Duration(milliseconds: index * 30)),
      );
    });
  }

  IconData _categoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'electronics':
        return Icons.devices_rounded;
      case 'beverages':
        return Icons.local_drink_rounded;
      case 'snacks':
        return Icons.cookie_rounded;
      case 'dairy':
        return Icons.egg_alt_rounded;
      case 'personal care':
        return Icons.spa_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  Widget _buildCartPanel() {
    return Consumer2<PosProvider, AuthProvider>(
        builder: (context, pos, auth, _) {
      return Container(
        color: AppTheme.bgCard,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.shopping_cart_rounded,
                      color: AppTheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Text('Cart', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(width: 8),
                  if (!pos.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${pos.itemCount}',
                          style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Cart items
            Expanded(
              child: pos.isEmpty
                  ? _buildEmptyCart()
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: pos.cart.length,
                      itemBuilder: (_, i) => _buildCartItem(pos.cart[i], pos),
                    ),
            ),

            // Summary
            if (!pos.isEmpty) ...[
              const Divider(height: 1),
              _buildOrderSummary(pos, auth),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildCartItem(CartItem item, PosProvider pos) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgCardElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.product.name,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                onPressed: () => pos.removeFromCart(item.product.id),
                icon: const Icon(Icons.close_rounded, size: 16),
                color: AppTheme.textMuted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(_currency.format(item.product.price),
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12)),
              const Spacer(),
              // Qty control
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _qtyBtn(
                        Icons.remove_rounded,
                        () => pos.updateQuantity(
                            item.product.id, item.quantity - 1)),
                    Container(
                      width: 32,
                      alignment: Alignment.center,
                      child: Text('${item.quantity}',
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ),
                    _qtyBtn(
                        Icons.add_rounded,
                        () => pos.updateQuantity(
                            item.product.id, item.quantity + 1)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(_currency.format(item.total),
                  style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        child: Icon(icon, size: 14, color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _buildOrderSummary(PosProvider pos, AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _summaryRow('Subtotal', _currency.format(pos.subtotal)),
          if (pos.totalDiscount > 0)
            _summaryRow('Discount', '- ${_currency.format(pos.totalDiscount)}',
                color: AppTheme.secondary),
          _summaryRow('Tax (10%)', _currency.format(pos.tax)),
          const Divider(height: 16),
          _summaryRow('Total', _currency.format(pos.total),
              isBold: true, isLarge: true),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  pos.isProcessing ? null : () => _showPaymentDialog(pos, auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.secondary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: pos.isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.payment_rounded,
                            color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Charge ${_currency.format(pos.total)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {Color? color, bool isBold = false, bool isLarge = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: isLarge ? 14 : 12,
              )),
          Text(value,
              style: TextStyle(
                color: color ?? AppTheme.textPrimary,
                fontSize: isLarge ? 17 : 12,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              )),
        ],
      ),
    );
  }

  void _showPaymentDialog(PosProvider pos, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      isScrollControlled: true,
      builder: (_) => _PaymentSheet(
        pos: pos,
        auth: auth,
        currency: _currency,
        onComplete: (tx) {
          Navigator.pop(context);
          _showReceiptDialog(tx);
          context.read<InventoryProvider>().loadProducts();
        },
      ),
    );
  }

  void _showReceiptDialog(SaleTransaction tx) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: AppTheme.successGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 32),
              ),
              const SizedBox(height: 16),
              Text('Payment Successful!',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(tx.id,
                  style:
                      const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              const SizedBox(height: 16),
              _receiptRow('Items', '${tx.itemCount}'),
              _receiptRow('Total', _currency.format(tx.total)),
              _receiptRow('Paid', _currency.format(tx.amountPaid)),
              _receiptRow('Change', _currency.format(tx.change),
                  color: AppTheme.secondary),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptRow(String l, String v, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          Text(v,
              style: TextStyle(
                  color: color ?? AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildCartSummaryBar() {
    return Consumer<PosProvider>(builder: (_, pos, __) {
      if (pos.isEmpty) return const SizedBox();
      return GestureDetector(
        onTap: () => _showCartBottomSheet(),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: AppTheme.bgCard,
            border: Border(top: BorderSide(color: AppTheme.borderColor)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_cart_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${pos.itemCount} items in cart',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Text('Tap to view & checkout',
                        style:
                            TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                  ],
                ),
              ),
              Text(
                _currency.format(pos.total),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.primary, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => Consumer2<PosProvider, AuthProvider>(
          builder: (ctx, pos, auth, __) => Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: pos.cart
                      .map((item) => _buildCartItem(item, pos))
                      .toList(),
                ),
              ),
              _buildOrderSummary(pos, auth),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_cart_outlined,
              color: AppTheme.textMuted, size: 48),
          const SizedBox(height: 12),
          Text('Cart is empty',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textMuted)),
          const SizedBox(height: 4),
          const Text('Add products to get started',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded,
              color: AppTheme.textMuted, size: 48),
          const SizedBox(height: 12),
          Text('No products found',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  void _showClearCartDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Cart?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('All items will be removed from the cart.',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<PosProvider>().clearCart();
              Navigator.pop(context);
            },
            child:
                const Text('Clear', style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
  }
}

// ── Payment Sheet ────────────────────────────────────────────────────────────
class _PaymentSheet extends StatefulWidget {
  final PosProvider pos;
  final AuthProvider auth;
  final NumberFormat currency;
  final Function(SaleTransaction) onComplete;

  const _PaymentSheet({
    required this.pos,
    required this.auth,
    required this.currency,
    required this.onComplete,
  });

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  PaymentMethod _method = PaymentMethod.cash;
  final _amountCtrl = TextEditingController();
  double get _amountPaid => double.tryParse(_amountCtrl.text) ?? 0;
  double get _change =>
      (_amountPaid - widget.pos.total).clamp(0, double.infinity);

  @override
  void initState() {
    super.initState();
    _amountCtrl.text = widget.pos.total.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 20),
            Text('Payment', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),

            // Payment method
            Text('Method',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 12)),
            const SizedBox(height: 8),
            Row(
              children: PaymentMethod.values.map((m) {
                final labels = {
                  PaymentMethod.cash: ('Cash', Icons.payments_rounded),
                  PaymentMethod.card: ('Card', Icons.credit_card_rounded),
                  PaymentMethod.gcash: ('GCash', Icons.phone_android_rounded),
                  PaymentMethod.maya: ('Maya', Icons.smartphone_rounded),
                };
                final isSelected = _method == m;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _method = m),
                      child: AnimatedContainer(
                        duration: 150.ms,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary.withValues(alpha: 0.15)
                              : AppTheme.bgCardElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.borderColor,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(labels[m]!.$2,
                                color: isSelected
                                    ? AppTheme.primary
                                    : AppTheme.textSecondary,
                                size: 22),
                            const SizedBox(height: 4),
                            Text(labels[m]!.$1,
                                style: TextStyle(
                                    color: isSelected
                                        ? AppTheme.primary
                                        : AppTheme.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            if (_method == PaymentMethod.cash) ...[
              Text('Amount Tendered',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12)),
              const SizedBox(height: 8),
              TextField(
                controller: _amountCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
                decoration: const InputDecoration(
                  prefixText: '\$ ',
                  prefixStyle: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Change:',
                      style: TextStyle(color: AppTheme.textSecondary)),
                  Text(
                    widget.currency.format(_change),
                    style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  Text(
                    widget.currency.format(widget.pos.total),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canPay ? _processPayment : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Confirm Payment',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _canPay {
    if (_method == PaymentMethod.cash) {
      return _amountPaid >= widget.pos.total;
    }
    return true;
  }

  Future<void> _processPayment() async {
    final user = widget.auth.currentUser!;
    final tx = await widget.pos.processPayment(
      method: _method,
      amountPaid:
          _method == PaymentMethod.cash ? _amountPaid : widget.pos.total,
      cashier: user,
    );
    if (tx != null) widget.onComplete(tx);
  }
}
