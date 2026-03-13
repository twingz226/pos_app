import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../auth/login_screen.dart';
import 'dashboard_screen.dart';
import '../pos/pos_screen.dart';
import '../inventory/inventory_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../users/user_management_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  List<Widget> _getScreens(AuthProvider auth) {
    final screens = <Widget>[
      const DashboardScreen(),
      const PosScreen(),
      const InventoryScreen(),
      const ReportsScreen(),
    ];

    if (auth.isAdmin) {
      screens.add(const UserManagementScreen());
    }

    screens.add(const SettingsScreen());
    return screens;
  }

  List<_NavDef> _getNavItems(AuthProvider auth) {
    final items = [
      const _NavDef(
          Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
      const _NavDef(
          Icons.point_of_sale_rounded, Icons.point_of_sale_outlined, 'POS'),
      const _NavDef(
          Icons.inventory_2_rounded, Icons.inventory_2_outlined, 'Inventory'),
      const _NavDef(
          Icons.bar_chart_rounded, Icons.bar_chart_outlined, 'Reports'),
    ];

    if (auth.isAdmin) {
      items.add(const _NavDef(
          Icons.people_rounded, Icons.people_outline_rounded, 'Users'));
    }

    items.add(const _NavDef(
        Icons.settings_rounded, Icons.settings_outlined, 'Settings'));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isLoggedIn) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()));
          });
          return const Scaffold(
              backgroundColor: AppTheme.bgDark, body: SizedBox());
        }

        final useSide = Responsive.useSideNav(context);
        final screens = _getScreens(auth);
        final navItems = _getNavItems(auth);

        if (useSide) {
          return Scaffold(
            body: Row(
              children: [
                _SideRail(
                    items: navItems,
                    selected: _idx,
                    onSelect: (i) => setState(() => _idx = i),
                    auth: auth),
                const VerticalDivider(
                    width: 1, thickness: 1, color: AppTheme.borderColor),
                Expanded(child: screens[_idx]),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(index: _idx, children: screens),
          bottomNavigationBar: _BottomNav(
              items: navItems,
              selected: _idx,
              onSelect: (i) => setState(() => _idx = i)),
        );
      },
    );
  }
}

class _NavDef {
  final IconData activeIcon, icon;
  final String label;
  const _NavDef(this.activeIcon, this.icon, this.label);
}

// ─── Side Navigation Rail (tablet/desktop) ───────────────────────────────────
class _SideRail extends StatelessWidget {
  final List<_NavDef> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final AuthProvider auth;

  const _SideRail(
      {required this.items,
      required this.selected,
      required this.onSelect,
      required this.auth});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final width = isDesktop ? 220.0 : 72.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: width,
      color: AppTheme.bgCard,
      child: Column(
        children: [
          _buildLogo(isDesktop),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: items.length,
              itemBuilder: (_, i) => _SideNavItem(
                def: items[i],
                isSelected: selected == i,
                expanded: isDesktop,
                onTap: () => onSelect(i),
              ),
            ),
          ),
          const Divider(height: 1),
          _buildUserTile(context, isDesktop),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildLogo(bool expanded) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        mainAxisAlignment:
            expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8)
              ],
            ),
            child: const Icon(Icons.point_of_sale_rounded,
                color: Colors.white, size: 18),
          ),
          if (expanded) ...[
            const SizedBox(width: 10),
            Text('NexPOS',
                style: GoogleFonts.dmSans(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 18)),
          ],
        ],
      ),
    );
  }

  Widget _buildUserTile(BuildContext context, bool expanded) {
    final name = auth.currentUser?.name ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final role = auth.currentUser?.role.name ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () => _showUserMenu(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.bgCardElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Row(
            mainAxisAlignment:
                expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                    child: Text(initial,
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14))),
              ),
              if (expanded) ...[
                const SizedBox(width: 8),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name,
                        style: GoogleFonts.dmSans(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                        overflow: TextOverflow.ellipsis),
                    Text(role,
                        style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.textMuted, fontSize: 11)),
                  ],
                )),
                const Icon(Icons.more_vert_rounded,
                    color: AppTheme.textMuted, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showUserMenu(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(18)),
                child: Center(
                    child: Text(
                  (auth.currentUser?.name ?? '').isNotEmpty
                      ? auth.currentUser!.name[0].toUpperCase()
                      : '?',
                  style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 24),
                )),
              ),
              const SizedBox(height: 12),
              Text(auth.currentUser?.name ?? '',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18)),
              Text(auth.currentUser?.email ?? '',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(auth.currentUser?.role.name.toUpperCase() ?? '',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await auth.logout();
                    if (context.mounted) {
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen()));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.danger,
                      foregroundColor: Colors.white),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text('Sign Out',
                      style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final _NavDef def;
  final bool isSelected, expanded;
  final VoidCallback onTap;

  const _SideNavItem(
      {required this.def,
      required this.isSelected,
      required this.expanded,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: expanded ? '' : def.label,
      preferBelow: false,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding:
              EdgeInsets.symmetric(horizontal: expanded ? 12 : 8, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: AppTheme.primary.withValues(alpha: 0.2))
                : null,
          ),
          child: Row(
            mainAxisAlignment:
                expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(isSelected ? def.activeIcon : def.icon,
                  color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                  size: 22),
              if (expanded) ...[
                const SizedBox(width: 12),
                Expanded(
                    child: Text(def.label,
                        style: GoogleFonts.spaceGrotesk(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 14,
                        ))),
                if (isSelected)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Bottom Navigation Bar (mobile) ──────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final List<_NavDef> items;
  final int selected;
  final ValueChanged<int> onSelect;

  const _BottomNav(
      {required this.items, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.borderColor, width: 1)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
                items.length,
                (i) => _BottomNavItem(
                      def: items[i],
                      isSelected: selected == i,
                      onTap: () => onSelect(i),
                    )),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final _NavDef def;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem(
      {required this.def, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primary.withValues(alpha: 0.08)
                : Colors.transparent,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isSelected ? def.activeIcon : def.icon,
                  color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                  size: 22),
              const SizedBox(height: 2),
              Text(def.label,
                  style: GoogleFonts.spaceGrotesk(
                      color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400)),
            ],
          ),
        ),
      ),
    );
  }
}
