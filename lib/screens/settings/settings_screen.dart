import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: EdgeInsets.all(Responsive.pad(context)),
            children: [
              // Profile card
              _ProfileCard(user: user),
              const SizedBox(height: 20),

              // Security section
              const _SectionHeader(title: 'Security'),
              _SettingsTile(
                icon: Icons.lock_outline_rounded,
                color: AppTheme.primary,
                title: 'Change Password',
                subtitle: 'Update your account password',
                onTap: () => _showChangePassword(context),
              ),
              _SettingsTile(
                icon: Icons.pin_outlined,
                color: AppTheme.secondary,
                title: 'Set PIN',
                subtitle: 'Quick 4-digit PIN access',
                onTap: () => _showSetPin(context, auth),
              ),
              if (auth.biometricAvailable)
                _SettingsTile(
                  icon: Icons.fingerprint_rounded,
                  color: AppTheme.info,
                  title: 'Biometric Login',
                  subtitle:
                      user?.biometricEnabled == true ? 'Enabled' : 'Disabled',
                  trailing: Switch(
                    value: user?.biometricEnabled ?? false,
                    onChanged: (v) {},
                    activeThumbColor: AppTheme.secondary,
                  ),
                ),
              const SizedBox(height: 16),

              // About section
              const _SectionHeader(title: 'About'),
              const _SettingsTile(
                icon: Icons.info_outline_rounded,
                color: AppTheme.textSecondary,
                title: 'App Version',
                subtitle: 'NexPOS v1.0.0',
              ),
              const _SettingsTile(
                icon: Icons.storage_outlined,
                color: AppTheme.textSecondary,
                title: 'Storage Mode',
                subtitle: 'Local SQLite Database',
              ),
              const SizedBox(height: 16),

              // Role badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: glassCard(),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.badge_outlined,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Role',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                        Text(
                          _roleLabel(user?.role),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: glowDecoration(AppTheme.primary),
                      child: Text(_roleLabel(user?.role),
                          style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Logout
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _logout(context, auth),
                  icon:
                      const Icon(Icons.logout_rounded, color: AppTheme.accent),
                  label: const Text('Sign Out',
                      style: TextStyle(
                          color: AppTheme.accent, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.accent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabel(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.manager:
        return 'Manager';
      default:
        return 'Cashier';
    }
  }

  void _logout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              auth.logout();
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false);
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
  }

  void _showChangePassword(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Change Password',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            const TextField(
              obscureText: true,
              style: TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                  labelText: 'Current Password',
                  prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: 12),
            const TextField(
              obscureText: true,
              style: TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                  labelText: 'New Password',
                  prefixIcon: Icon(Icons.lock_reset_rounded)),
            ),
            const SizedBox(height: 12),
            const TextField(
              obscureText: true,
              style: TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: Icon(Icons.check_circle_outline)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Update Password'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSetPin(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _PinSetupSheet(auth: auth),
    );
  }
}

class _PinSetupSheet extends StatefulWidget {
  final AuthProvider auth;
  const _PinSetupSheet({required this.auth});

  @override
  State<_PinSetupSheet> createState() => _PinSetupSheetState();
}

class _PinSetupSheetState extends State<_PinSetupSheet> {
  String _pin = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Set PIN', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          const Text('Enter a 4-digit PIN for quick access',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 24),
          // PIN display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                4,
                (i) => Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _pin.length
                            ? AppTheme.primary
                            : AppTheme.bgCardElevated,
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                    )),
          ),
          const SizedBox(height: 24),
          // PIN pad
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.8,
            children: [
              ...[1, 2, 3, 4, 5, 6, 7, 8, 9].map((n) => _pinButton('$n')),
              const SizedBox(),
              _pinButton('0'),
              _pinButton('⌫', isDelete: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pinButton(String label, {bool isDelete = false}) {
    return GestureDetector(
      onTap: () {
        if (isDelete) {
          if (_pin.isNotEmpty) {
            setState(() => _pin = _pin.substring(0, _pin.length - 1));
          }
        } else if (_pin.length < 4) {
          setState(() => _pin += label);
          if (_pin.length == 4) {
            // TODO: save pin
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) Navigator.pop(context);
            });
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDelete
              ? AppTheme.accent.withValues(alpha: 0.1)
              : AppTheme.bgCardElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                color: isDelete ? AppTheme.accent : AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final AppUser? user;
  const _ProfileCard({this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: gradientCard(AppTheme.primaryGradient),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user?.name.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 24),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? 'User',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                Text(user?.email ?? '',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text('@${user?.username ?? ''}',
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.verified_rounded, color: Colors.white70),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(title.toUpperCase(),
          style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: glassCard(),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: subtitle != null
            ? Text(subtitle!,
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
            : null,
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right_rounded,
                    color: AppTheme.textMuted, size: 20)
                : null),
      ),
    );
  }
}
