import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_provider.dart';
import '../../services/inventory_provider.dart';
import '../../services/database_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _currency = NumberFormat.currency(symbol: '\$');
  bool _isLoading = true;
  double _todayRevenue = 0;
  int _todayTransactions = 0;
  List<RevenuePoint> _chartData = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await context.read<InventoryProvider>().loadProducts();
    final stats = await DatabaseService.instance.getTodayStats();
    final txns = await DatabaseService.instance.getTransactions();

    final now = DateTime.now();
    final points = <RevenuePoint>[];
    for (var i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dayStr = DateFormat('yyyy-MM-dd').format(day);
      final dayTxns = txns
          .where((t) => DateFormat('yyyy-MM-dd').format(t.createdAt) == dayStr);
      final rev = dayTxns.fold(0.0, (s, t) => s + t.total);
      points.add(RevenuePoint(DateFormat('EEE').format(day), rev, rev * 0.3));
    }

    if (mounted) {
      setState(() {
        _todayRevenue = (stats['revenue'] as num?)?.toDouble() ?? 0;
        _todayTransactions = (stats['count'] as num?)?.toInt() ?? 0;
        _chartData = points;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final inv = context.watch<InventoryProvider>();
    final pad = Responsive.pad(context);
    final isWide = Responsive.isWide(context);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primary,
        backgroundColor: AppTheme.bgCard,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, auth),
            SliverPadding(
              padding: EdgeInsets.all(pad),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (_isLoading)
                    _buildLoadingSkeleton()
                  else ...[
                    _buildStatCards(context, inv),
                    SizedBox(height: pad),
                    if (isWide)
                      _buildWideMiddleRow(context, inv, pad)
                    else ...[
                      _buildRevenueChart(context),
                      SizedBox(height: pad),
                      _buildInventoryAlerts(context, inv),
                      SizedBox(height: pad),
                      _buildCategoryBreakdown(context, inv),
                    ],
                  ],
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AuthProvider auth) {
    final greeting = _getGreeting();
    final isWide = Responsive.isWide(context);
    return SliverAppBar(
      expandedHeight: isWide ? 100 : 120,
      floating: true,
      pinned: true,
      backgroundColor: AppTheme.bgDark,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [AppTheme.bgDark, Color(0xFF0D1428)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter),
          ),
          padding: EdgeInsets.fromLTRB(
              Responsive.pad(context), 48, Responsive.pad(context), 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(greeting,
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.secondary, fontSize: 13)),
                    Text(auth.currentUser?.name ?? 'User',
                        style: GoogleFonts.dmSans(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: isWide ? 24 : 20,
                            letterSpacing: -0.5),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient, shape: BoxShape.circle),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.bgCard,
                  child: Text(
                    auth.currentUser?.name.isNotEmpty == true
                        ? auth.currentUser!.name[0].toUpperCase()
                        : 'A',
                    style: GoogleFonts.dmSans(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning ☀️';
    if (h < 17) return 'Good Afternoon 🌤️';
    return 'Good Evening 🌙';
  }

  Widget _buildLoadingSkeleton() {
    return Column(
      children: [
        _skeletonGrid(),
        const SizedBox(height: 16),
        _skeletonBox(height: 220),
        const SizedBox(height: 16),
        _skeletonBox(height: 150),
      ],
    );
  }

  Widget _skeletonGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:
            Responsive.gridCols(context, mobile: 2, tablet: 2, desktop: 4),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => _skeletonBox(),
    );
  }

  Widget _skeletonBox({double? height}) => Container(
        height: height,
        decoration: BoxDecoration(
            color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16)),
      );

  Widget _buildStatCards(BuildContext context, InventoryProvider inv) {
    final cols = Responsive.gridCols(context, mobile: 2, tablet: 2, desktop: 4);
    final ratio = Responsive.isMobile(context) ? 1.4 : 1.6;

    final stats = [
      _StatData(
          "Today's Revenue",
          _currency.format(_todayRevenue),
          Icons.trending_up_rounded,
          AppTheme.primaryGradient,
          '$_todayTransactions transactions'),
      _StatData(
          'Total Products',
          inv.totalProducts.toString(),
          Icons.inventory_2_rounded,
          AppTheme.successGradient,
          '${inv.categories.length - 1} categories'),
      _StatData(
          'Low Stock',
          inv.lowStockProducts.length.toString(),
          Icons.warning_amber_rounded,
          AppTheme.warningGradient,
          'Need reorder'),
      _StatData(
          'Out of Stock',
          inv.outOfStockProducts.length.toString(),
          Icons.remove_shopping_cart_rounded,
          AppTheme.dangerGradient,
          'Unavailable'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: ratio),
      itemCount: stats.length,
      itemBuilder: (_, i) => _StatCard(data: stats[i])
          .animate()
          .slideY(begin: 0.2, delay: Duration(milliseconds: 80 * i))
          .fadeIn(delay: Duration(milliseconds: 80 * i)),
    );
  }

  // Desktop: chart on left, alerts+categories stacked on right
  Widget _buildWideMiddleRow(
      BuildContext context, InventoryProvider inv, double pad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _buildRevenueChart(context)),
        SizedBox(width: pad),
        Expanded(
            flex: 2,
            child: Column(children: [
              _buildInventoryAlerts(context, inv),
              SizedBox(height: pad),
              _buildCategoryBreakdown(context, inv),
            ])),
      ],
    );
  }

  Widget _buildRevenueChart(BuildContext context) {
    if (_chartData.isEmpty) return const SizedBox();
    final maxY = _chartData.fold(0.0, (m, p) => p.revenue > m ? p.revenue : m);
    final isSmall = Responsive.isMobile(context);

    return Container(
      padding: EdgeInsets.all(isSmall ? 14 : 20),
      decoration: glassCard(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Revenue Overview',
                style: GoogleFonts.dmSans(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: isSmall ? 15 : 17)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: glowDecoration(AppTheme.secondary),
              child: Text('7 Days',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.secondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: isSmall ? 140 : 180,
          child: BarChart(BarChartData(
            maxY: maxY > 0 ? maxY * 1.3 : 100,
            backgroundColor: Colors.transparent,
            gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppTheme.borderColor,
                    strokeWidth: 1,
                    dashArray: [4, 4])),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_chartData[v.toInt()].label,
                      style: GoogleFonts.spaceGrotesk(
                          color: AppTheme.textMuted, fontSize: 10)),
                ),
              )),
            ),
            barGroups: List.generate(
                _chartData.length,
                (i) => BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                            toY: _chartData[i].revenue,
                            gradient: AppTheme.primaryGradient,
                            width: isSmall ? 14 : 20,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6)))
                      ],
                    )),
          )),
        ),
      ]),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildInventoryAlerts(BuildContext context, InventoryProvider inv) {
    final alerts = [
      ...inv.outOfStockProducts.take(3),
      ...inv.lowStockProducts.take(3)
    ];
    if (alerts.isEmpty) return const SizedBox();
    final isSmall = Responsive.isMobile(context);

    return Container(
      padding: EdgeInsets.all(isSmall ? 14 : 20),
      decoration:
          glassCard(borderColor: AppTheme.warning.withValues(alpha: 0.4)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppTheme.warning, size: 18),
          const SizedBox(width: 8),
          Text('Stock Alerts',
              style: GoogleFonts.dmSans(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: isSmall ? 14 : 16)),
          const Spacer(),
          Text('${alerts.length} items',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.warning, fontSize: 12)),
        ]),
        const SizedBox(height: 12),
        ...alerts.take(5).map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.isOutOfStock
                            ? AppTheme.accent
                            : AppTheme.warning)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(p.name,
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color:
                          (p.isOutOfStock ? AppTheme.accent : AppTheme.warning)
                              .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(p.isOutOfStock ? 'Out' : '${p.stock} left',
                      style: GoogleFonts.spaceGrotesk(
                          color: p.isOutOfStock
                              ? AppTheme.accent
                              : AppTheme.warning,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            )),
      ]),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildCategoryBreakdown(BuildContext context, InventoryProvider inv) {
    final cats = inv.categoryProductCount;
    if (cats.isEmpty) return const SizedBox();
    final total = cats.values.fold(0, (a, b) => a + b);
    final colors = [
      AppTheme.primary,
      AppTheme.secondary,
      AppTheme.warning,
      AppTheme.accent,
      AppTheme.info
    ];
    final isSmall = Responsive.isMobile(context);

    return Container(
      padding: EdgeInsets.all(isSmall ? 14 : 20),
      decoration: glassCard(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Categories',
            style: GoogleFonts.dmSans(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: isSmall ? 14 : 16)),
        const SizedBox(height: 14),
        ...cats.entries.toList().asMap().entries.map((entry) {
          final idx = entry.key;
          final cat = entry.value;
          final pct = total > 0 ? cat.value / total : 0.0;
          final color = colors[idx % colors.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(cat.key,
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500))),
                Text('${cat.value}',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textMuted, fontSize: 12)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: AppTheme.bgCardElevated,
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 5),
              ),
            ]),
          );
        }),
      ]),
    ).animate().fadeIn(delay: 600.ms);
  }
}

class RevenuePoint {
  final String label;
  final double revenue, profit;
  RevenuePoint(this.label, this.revenue, this.profit);
}

class _StatData {
  final String label, value, subtitle;
  final IconData icon;
  final LinearGradient gradient;
  const _StatData(
      this.label, this.value, this.icon, this.gradient, this.subtitle);
}

class _StatCard extends StatelessWidget {
  final _StatData data;
  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isSmall = Responsive.isMobile(context);
    return Container(
      padding: EdgeInsets.all(isSmall ? 12 : 16),
      decoration: glassCard(),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  gradient: data.gradient,
                  borderRadius: BorderRadius.circular(10)),
              child:
                  Icon(data.icon, color: Colors.white, size: isSmall ? 14 : 16),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(data.value,
                    style: GoogleFonts.dmSans(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: isSmall ? 18 : 22)),
              ),
              Text(data.label,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary,
                      fontSize: isSmall ? 10 : 12),
                  overflow: TextOverflow.ellipsis),
              Text(data.subtitle,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textMuted, fontSize: 10),
                  overflow: TextOverflow.ellipsis),
            ]),
          ]),
    );
  }
}
