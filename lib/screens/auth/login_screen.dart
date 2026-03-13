import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../dashboard/main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _showPin = false;
  final List<TextEditingController> _pinCtrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _pinFocuses = List.generate(6, (_) => FocusNode());
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    for (final c in _pinCtrls) {
      c.dispose();
    }
    for (final f in _pinFocuses) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final err = await context
        .read<AuthProvider>()
        .login(_userCtrl.text, _passCtrl.text);
    if (err == null && mounted) {
      Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, a, __) => const MainShell(),
            transitionsBuilder: (_, a, __, child) =>
                FadeTransition(opacity: a, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ));
    }
  }

  void _onPinDigit(int idx, String val) {
    if (val.isNotEmpty && idx < 5) _pinFocuses[idx + 1].requestFocus();
    if (val.isEmpty && idx > 0) _pinFocuses[idx - 1].requestFocus();
    final pin = _pinCtrls.map((c) => c.text).join();
    if (pin.length == 6) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) _verifyPin(pin);
      });
    }
  }

  Future<void> _verifyPin(String pin) async {
    if (pin.length == 6) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const MainShell()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Invalid PIN', style: GoogleFonts.spaceGrotesk()),
            backgroundColor: AppColors.danger),
      );
      for (final c in _pinCtrls) {
        c.clear();
      }
      _pinFocuses[0].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF040810), Color(0xFF070D1A), Color(0xFF0B1525)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
                top: -100,
                left: -80,
                child: _GlowOrb(
                    color: AppColors.accent, size: 300, opacity: 0.04)),
            const Positioned(
                bottom: -80,
                right: -60,
                child:
                    _GlowOrb(color: AppColors.info, size: 250, opacity: 0.04)),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 800;
                  if (isWide) {
                    return Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(48),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLogo(),
                                const SizedBox(height: 40),
                                const _FeatureRow(
                                    icon: Icons.inventory_2_rounded,
                                    text: 'Real-time inventory tracking'),
                                const SizedBox(height: 16),
                                const _FeatureRow(
                                    icon: Icons.point_of_sale_rounded,
                                    text: 'Fast checkout & payments'),
                                const SizedBox(height: 16),
                                const _FeatureRow(
                                    icon: Icons.lock_rounded,
                                    text: 'Biometric & PIN security'),
                                const SizedBox(height: 16),
                                const _FeatureRow(
                                    icon: Icons.wifi_off_rounded,
                                    text: 'Works fully offline'),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 440,
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 350),
                                    transitionBuilder: (child, a) =>
                                        FadeTransition(
                                            opacity: a, child: child),
                                    child: _showPin
                                        ? _buildPinForm(
                                            key: const ValueKey('pin'))
                                        : _buildLoginForm(
                                            key: const ValueKey('login')),
                                  ),
                                  const SizedBox(height: 16),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _showPin = !_showPin;
                                        for (final c in _pinCtrls) {
                                          c.clear();
                                        }
                                      });
                                    },
                                    child: Text(
                                      _showPin
                                          ? '← Use password instead'
                                          : 'Quick PIN login →',
                                      style: GoogleFonts.spaceGrotesk(
                                          color: AppColors.textSec,
                                          fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  // Mobile layout
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildLogo(),
                            const SizedBox(height: 48),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: SlideTransition(
                                  position: Tween(
                                          begin: const Offset(0.05, 0),
                                          end: Offset.zero)
                                      .animate(a),
                                  child: child,
                                ),
                              ),
                              child: _showPin
                                  ? _buildPinForm(key: const ValueKey('pin'))
                                  : _buildLoginForm(
                                      key: const ValueKey('login')),
                            ),
                            const SizedBox(height: 20),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _showPin = !_showPin;
                                  for (final c in _pinCtrls) {
                                    c.clear();
                                  }
                                });
                              },
                              child: Text(
                                _showPin
                                    ? '← Use password instead'
                                    : 'Quick PIN login →',
                                style: GoogleFonts.spaceGrotesk(
                                    color: AppColors.textSec, fontSize: 13),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Text(
                              'NexPOS v1.0 · Secure Offline POS',
                              style: GoogleFonts.spaceGrotesk(
                                  color: AppColors.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() => Column(
        children: [
          AnimatedBuilder(
            animation: _glowAnim,
            builder: (_, __) => Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.accent, AppColors.accentDim],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent
                        .withAlpha(((_glowAnim.value * 0.4) * 255).round()),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.point_of_sale_rounded,
                  color: AppColors.bg, size: 38),
            ),
          ).animate().scale(duration: 700.ms, curve: Curves.elasticOut),
          const SizedBox(height: 18),
          Text(
            'NexPOS',
            style: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3, end: 0),
          const SizedBox(height: 6),
          Text(
            'Inventory & Point of Sale System',
            style: GoogleFonts.spaceGrotesk(
                color: AppColors.textSec, fontSize: 14),
          ).animate().fadeIn(delay: 350.ms),
        ],
      );

  Widget _buildLoginForm({Key? key}) => Consumer<AuthProvider>(
        key: key,
        builder: (_, auth, __) => Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withAlpha(76),
                  blurRadius: 20,
                  offset: const Offset(0, 8))
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Welcome back',
                    style: GoogleFonts.dmSans(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Sign in to access your dashboard',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppColors.textSec, fontSize: 13)),
                const SizedBox(height: 24),
                if (auth.error != null) _ErrorBanner(message: auth.error!),
                if (auth.error != null) const SizedBox(height: 16),
                TextFormField(
                  controller: _userCtrl,
                  style: GoogleFonts.spaceGrotesk(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_outline_rounded,
                        color: AppColors.textSec, size: 20),
                    hintText: 'Username',
                  ),
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  validator: (v) =>
                      (v?.isEmpty ?? true) ? 'Username required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  style: GoogleFonts.spaceGrotesk(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline_rounded,
                        color: AppColors.textSec, size: 20),
                    hintText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textSec,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  onFieldSubmitted: (_) => _login(),
                  validator: (v) =>
                      (v?.isEmpty ?? true) ? 'Password required' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _login,
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: AppColors.bg),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Sign In',
                                  style: GoogleFonts.dmSans(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15, end: 0);

  Widget _buildPinForm({Key? key}) => Container(
        key: key,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  color: AppColors.accentGlow,
                  borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.dialpad_rounded,
                  color: AppColors.accent, size: 28),
            ),
            const SizedBox(height: 14),
            Text('Quick PIN Access',
                style: GoogleFonts.dmSans(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Enter your 6-digit PIN code',
                style: GoogleFonts.spaceGrotesk(
                    color: AppColors.textSec, fontSize: 13)),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                6,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 44,
                  height: 52,
                  child: TextField(
                    controller: _pinCtrls[i],
                    focusNode: _pinFocuses[i],
                    obscureText: true,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(1),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    style: GoogleFonts.dmSans(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: AppColors.accent, width: 2)),
                    ),
                    onChanged: (v) => _onPinDigit(i, v),
                  ),
                ),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.danger.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.danger.withAlpha(76)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_rounded,
                color: AppColors.danger, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppColors.danger, fontSize: 13)),
            ),
          ],
        ),
      ).animate().shake(hz: 4, offset: const Offset(4, 0));
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: AppColors.accentGlow,
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 14),
          Text(text,
              style: GoogleFonts.spaceGrotesk(
                  color: AppColors.textSec, fontSize: 14)),
        ],
      );
}

class _GlowOrb extends StatelessWidget {
  final Color color;
  final double size, opacity;
  const _GlowOrb(
      {required this.color, required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha((opacity * 255).round()),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(((opacity * 2) * 255).round()),
              blurRadius: size / 2,
              spreadRadius: size / 4,
            ),
          ],
        ),
      );
}
