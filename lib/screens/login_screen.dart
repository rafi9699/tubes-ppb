import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';
import 'register_screen.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  bool _obscure     = true;
  bool _loading     = false;
  bool _googleLoad  = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    final res = await AuthService.login(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (res['success'] == true) {
      _goHome();
    } else {
      setState(() => _error = res['message']);
    }
  }

  Future<void> _googleLogin() async {
    setState(() { _googleLoad = true; _error = null; });
    final res = await AuthService.loginWithGoogle();
    if (!mounted) return;
    setState(() => _googleLoad = false);
    if (res['success'] == true) {
      _goHome();
    } else {
      setState(() => _error = res['message']);
    }
  }

  void _goHome() => Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => const MainShell(),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 400),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // ── Header ───────────────────────────────────────────
                FadeInDown(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(children: [
                          TextSpan(text: 'Stream', style: TextStyle(color: AppTheme.textPrimary, fontSize: 28, fontWeight: FontWeight.w800)),
                          TextSpan(text: 'Match', style: TextStyle(color: AppTheme.accent, fontSize: 28, fontWeight: FontWeight.w800)),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      const Text('Masuk ke akunmu', style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // ── Error banner ─────────────────────────────────────
                if (_error != null) ...[
                  ErrorBanner(message: _error!),
                  const SizedBox(height: 16),
                ],

                // ── Email ────────────────────────────────────────────
                FadeInUp(delay: const Duration(milliseconds: 100), child:
                  AuthTextField(
                    controller: _emailCtrl,
                    label: 'Email',
                    hint: 'nama@email.com',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email wajib diisi';
                      if (!v.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // ── Password ─────────────────────────────────────────
                FadeInUp(delay: const Duration(milliseconds: 150), child:
                  AuthTextField(
                    controller: _passCtrl,
                    label: 'Password',
                    hint: '••••••••',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppTheme.textMuted,
                        size: 18,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password wajib diisi';
                      if (v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 8),

                // ── Forgot password ──────────────────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Lupa password?', style: TextStyle(color: AppTheme.accent, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 8),

                // ── Login button ─────────────────────────────────────
                FadeInUp(delay: const Duration(milliseconds: 200), child:
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Masuk'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Divider ──────────────────────────────────────────
                const AuthDivider(text: 'atau masuk dengan'),
                const SizedBox(height: 20),

                // ── Google button ────────────────────────────────────
                FadeInUp(delay: const Duration(milliseconds: 250), child:
                  GoogleSignInButton(
                    loading: _googleLoad,
                    onTap: _googleLogin,
                  ),
                ),
                const SizedBox(height: 40),

                // ── Register link ────────────────────────────────────
                FadeIn(delay: const Duration(milliseconds: 300), child:
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Belum punya akun? ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                        child: const Text('Daftar sekarang', style: TextStyle(color: AppTheme.accent, fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
