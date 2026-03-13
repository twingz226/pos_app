import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../services/database_service.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _currency = NumberFormat.currency(symbol: '\$');
  List<SaleTransaction> _transactions = [];
  bool _isLoading = true;
  String _period = 'Today';
  final _periods = ['Today', 'Week', 'Month'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    DateTime from;
    final now = DateTime.now();
    switch (_period) {
      case 'Week':
        from = now.subtract(const Duration(days: 7));
        break;
      case 'Month':
        from = DateTime(now.year, now.month, 1);
        break;
      default:
        from = DateTime(now.year, now.month, now.day);
    }
    final txns = await DatabaseService.instance.getTransactions(
      from: from,
      to: now.add(const Duration(days: 1)),
    );
    if (mounted) {
      setState(() {
        _transactions = txns;
        _isLoading = false;
      });
    }
  }

  double get _totalRevenue => _transactions.fold(0.0, (s, t) => s + t.total);
  double get _totalTax => _transactions.fold(0.0, (s, t) => s + t.tax);
  int get _totalItems => _transactions.fold(0, (s, t) => s + t.itemCount);

  Map<String, double> get _paymentMethodBreakdown {
    final map = <String, double>{};
    for (final t in _transactions) {
      final key = t.paymentMethod.name;
      map[key] = (map[key] ?? 0) + t.total;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          // Period selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: _periods.map((p) {
                final isSelected = _period == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _period = p);
                      _load();
                    },
                    child: AnimatedContainer(
                      duration: 150.ms,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.bgCardElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.borderColor),
                      ),
                      child: Text(p,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            fontSize: 13,
                          )),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary))
                : _transactions.isEmpty
                    ? _buildEmpty()
                    : _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final isWide = Responsive.isWide(context);
    return ListView(
      padding: EdgeInsets.all(Responsive.pad(context)),
      children: [
        _buildSummaryCards(),
        const SizedBox(height: 20),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildPaymentChart()),
              const SizedBox(width: 16),
              Expanded(child: _buildRecentTransactions()),
            ],
          )
        else ...[
          _buildPaymentChart(),
          const SizedBox(height: 20),
          _buildRecentTransactions(),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      (
        'Total Revenue',
        _currency.format(_totalRevenue),
        AppTheme.primaryGradient,
        Icons.attach_money_rounded
      ),
      (
        'Transactions',
        '${_transactions.length}',
        AppTheme.successGradient,
        Icons.receipt_long_rounded
      ),
      (
        'Items Sold',
        '$_totalItems',
        AppTheme.warningGradient,
        Icons.shopping_bag_rounded
      ),
      (
        'Tax Collected',
        _currency.format(_totalTax),
        AppTheme.dangerGradient,
        Icons.account_balance_rounded
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final cols = constraints.maxWidth < 500 ? 2 : 4;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: constraints.maxWidth < 500 ? 1.6 : 1.8,
        ),
        itemCount: cards.length,
        itemBuilder: (_, i) {
          final c = cards[i];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: gradientCard(c.$3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(c.$4, color: Colors.white70, size: 22),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.$2,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800)),
                    Text(c.$1,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: i * 80));
        },
      );
    });
  }

  Widget _buildPaymentChart() {
    final breakdown = _paymentMethodBreakdown;
    if (breakdown.isEmpty) return const SizedBox();
    final total = breakdown.values.fold(0.0, (s, v) => s + v);
    final colors = [AppTheme.primary, AppTheme.secondary, AppTheme.warning];
    final sections = breakdown.entries.toList().asMap().entries.map((e) {
      final idx = e.key;
      final entry = e.value;
      final pct = total > 0 ? entry.value / total * 100 : 0;
      return PieChartSectionData(
        color: colors[idx % colors.length],
        value: entry.value,
        title: '${pct.toStringAsFixed(0)}%',
        radius: 60,
        titleStyle: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment Methods',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                height: 140,
                width: 140,
                child: PieChart(PieChartData(
                  sections: sections,
                  centerSpaceRadius: 30,
                  sectionsSpace: 2,
                )),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: breakdown.entries.toList().asMap().entries.map((e) {
                    final idx = e.key;
                    final entry = e.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: colors[idx % colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entry.key.toUpperCase(),
                                  style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 11)),
                              Text(_currency.format(entry.value),
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Transactions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ..._transactions.take(20).map((tx) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: glassCard(),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.receipt_rounded,
                        color: AppTheme.primary, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tx.id,
                            style: Theme.of(context).textTheme.titleSmall,
                            overflow: TextOverflow.ellipsis),
                        Text(
                          '${tx.itemCount} items · ${tx.cashierName} · ${tx.paymentMethod.name}',
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 11),
                        ),
                        Text(
                          DateFormat('MMM dd, hh:mm a').format(tx.createdAt),
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Text(_currency.format(tx.total),
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bar_chart_outlined,
              color: AppTheme.textMuted, size: 56),
          const SizedBox(height: 16),
          Text('No transactions for $_period',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppTheme.textMuted)),
          const SizedBox(height: 8),
          const Text('Start making sales to see reports',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}
