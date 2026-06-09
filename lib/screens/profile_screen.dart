import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/payment_service.dart';
import '../services/user_service.dart';
import '../screens/payment_webview_screen.dart';
import '../screens/login_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/account_settings_screen.dart';
import '../screens/mood_history_screen.dart';
import '../screens/episode_progress_screen.dart';
import '../screens/analytics_dashboard_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name      = '';
  String _email     = '';
  String? _avatarUrl;
  bool _isPremium   = false;
  bool _isAdmin     = false;
  bool _payLoading  = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUser(); // refresh setiap kali screen aktif
  }

  Future<void> _loadUser() async {
    final storage   = const FlutterSecureStorage();
    final name      = await AuthService.getUserName();
    final email     = await storage.read(key: AppConstants.keyUserEmail);
    final premium   = await AuthService.isPremium();
    final admin     = await AuthService.isAdmin();
    final avatarUrl = await UserService.getAvatarUrl();
    if (!mounted) return;
    setState(() {
      _name      = name ?? 'Pengguna';
      _email     = email ?? '';
      _isPremium = premium;
      _isAdmin   = admin;
      _avatarUrl = avatarUrl;
    });
  }

  Future<void> _startPayment() async {
    setState(() => _payLoading = true);
    final res = await PaymentService.createSnapToken();
    setState(() => _payLoading = false);
    if (!mounted) return;

    if (res['success'] != true) {
      _showSnack(res['message'] ?? 'Gagal memuat pembayaran', error: true);
      return;
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentWebViewScreen(
          snapToken: res['snap_token'],
          orderId: res['redirect_url'] ?? '',
        ),
      ),
    );
    if (result == true) {
      setState(() => _isPremium = true);
      _showSnack('Selamat! Kamu sekarang Premium ⭐');
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar?',
          style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('Kamu akan keluar dari akun ini.',
          style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
              style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar',
              style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppTheme.error : AppTheme.accentGreen,
      behavior: SnackBarBehavior.floating,
    ));
  }

  String get _initials {
    final parts = _name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return _name.isNotEmpty ? _name[0].toUpperCase() : 'U';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded,
              color: AppTheme.textSecondary),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Profile card ────────────────────────────────────────────
            GestureDetector(
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const AccountSettingsScreen()));
                _loadUser();
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(children: [
                  // Avatar
                  Container(
                    width: 58, height: 58,
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.accent.withOpacity(0.4), width: 1.5),
                    ),
                    child: ClipOval(
                      child: _avatarUrl != null
                          ? Image.network(_avatarUrl!, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(_initials, style: const TextStyle(
                                  color: AppTheme.accent, fontSize: 22,
                                  fontWeight: FontWeight.w700))))
                          : Center(child: Text(_initials, style: const TextStyle(
                              color: AppTheme.accent, fontSize: 22,
                              fontWeight: FontWeight.w700))),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_name, style: const TextStyle(
                        color: AppTheme.textPrimary, fontSize: 17,
                        fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(_email, style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
                      const SizedBox(height: 6),
                      Row(children: [
                        _badge(
                          _isPremium ? '⭐ Premium' : 'Free',
                          _isPremium ? AppTheme.accent : AppTheme.textMuted,
                          _isPremium
                              ? AppTheme.accent.withOpacity(0.15)
                              : AppTheme.bgSurface,
                        ),
                        if (_isAdmin) ...[
                          const SizedBox(width: 8),
                          _badge('👑 Admin', const Color(0xFFFF6B35),
                            const Color(0xFFFF6B35).withOpacity(0.15)),
                        ],
                      ]),
                    ],
                  )),
                  const Icon(Icons.edit_outlined,
                    color: AppTheme.textMuted, size: 16),
                ]),
              ),
            ),
            const SizedBox(height: 16),

            // ── Admin Panel ──────────────────────────────────────────────
            if (_isAdmin) ...[
              _actionCard(
                icon: Icons.admin_panel_settings_rounded,
                iconColor: const Color(0xFFFF6B35),
                bgColor: const Color(0xFFFF6B35).withOpacity(0.08),
                borderColor: const Color(0xFFFF6B35).withOpacity(0.3),
                title: 'Admin Panel',
                subtitle: 'Kelola film, poster & konten',
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminScreen())),
              ),
              _actionCard(
                icon: Icons.insights_rounded,
                iconColor: AppTheme.accentAlt,
                bgColor: AppTheme.accentAlt.withOpacity(0.08),
                borderColor: AppTheme.accentAlt.withOpacity(0.3),
                title: 'Data Intelligence',
                subtitle: 'Analitik penonton & platform (B2B)',
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(
                    builder: (_) => const AnalyticsDashboardScreen())),
              ),
              const SizedBox(height: 4),
            ],

            // ── Premium card ─────────────────────────────────────────────
            if (!_isPremium)
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.accent.withOpacity(0.3), width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.auto_awesome_rounded,
                          color: AppTheme.accent, size: 18),
                      ),
                      const SizedBox(width: 12),
                      const Text('StreamMatch Premium', style: TextStyle(
                        color: AppTheme.textPrimary, fontSize: 16,
                        fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 14),
                    ...[
                      'Rekomendasi AI tanpa batas',
                      'Bebas iklan sepenuhnya',
                      'Sinkronisasi watchlist semua device',
                      'Mood history & analitik tontonan',
                    ].map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(children: [
                        const Icon(Icons.check_circle_rounded,
                          color: AppTheme.accentGreen, size: 15),
                        const SizedBox(width: 8),
                        Text(f, style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                      ]),
                    )),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _payLoading ? null : _startPayment,
                        child: _payLoading
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                            : const Text('Upgrade Rp 15.000/bulan'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(child: Text(
                      'Bayar via Transfer Bank, QRIS, GoPay, OVO, dll',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 11))),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.accent.withOpacity(0.25), width: 0.5),
                ),
                child: Row(children: [
                  const Icon(Icons.auto_awesome_rounded,
                    color: AppTheme.accent, size: 28),
                  const SizedBox(width: 14),
                  const Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kamu adalah pengguna Premium', style: TextStyle(
                        color: AppTheme.textPrimary, fontSize: 14,
                        fontWeight: FontWeight.w600)),
                      SizedBox(height: 3),
                      Text('Nikmati semua fitur tanpa batas!', style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  )),
                ]),
              ),

            // ── Menu items ─────────────────────────────────────────────
            _menuItem(
              icon: Icons.history_rounded,
              label: 'Riwayat Tontonan',
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => const EpisodeProgressScreen())),
            ),
            _menuItem(
              icon: Icons.auto_awesome_outlined,
              label: 'Riwayat Mood',
              onTap: () => Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => const MoodHistoryScreen())),
            ),
            _menuItem(
              icon: Icons.manage_accounts_outlined,
              label: 'Pengaturan Akun',
              onTap: () async {
                await Navigator.push(context,
                  MaterialPageRoute(
                    builder: (_) => const AccountSettingsScreen()));
                _loadUser();
              },
            ),
            _menuItem(
              icon: Icons.notifications_outlined,
              label: 'Notifikasi Rilis Terbaru',
              onTap: () => _showSnack('Fitur notifikasi segera hadir!'),
            ),
            _menuItem(
              icon: Icons.privacy_tip_outlined,
              label: 'Kebijakan Privasi',
              onTap: () => _showPrivacyPolicy(),
            ),
            _menuItem(
              icon: Icons.help_outline_rounded,
              label: 'Bantuan & FAQ',
              onTap: () => _showFAQ(),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color textColor, Color bgColor) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: textColor.withOpacity(0.3), width: 0.5),
    ),
    child: Text(text, style: TextStyle(
      color: textColor, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  Widget _actionCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppTheme.textPrimary,
              fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(
              color: AppTheme.textSecondary, fontSize: 12)),
          ],
        )),
        Icon(Icons.arrow_forward_ios_rounded, color: iconColor, size: 14),
      ]),
    ),
  );

  Widget _menuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(children: [
        Icon(icon, color: AppTheme.textSecondary, size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(
          color: AppTheme.textPrimary, fontSize: 14))),
        const Icon(Icons.arrow_forward_ios_rounded,
          color: AppTheme.textMuted, size: 13),
      ]),
    ),
  );

  void _showPrivacyPolicy() => showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.bgCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Kebijakan Privasi', style: TextStyle(
            color: AppTheme.textPrimary, fontSize: 18,
            fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          const Text(
            'StreamMatch mengumpulkan data penggunaan (mood, watchlist, preferensi platform) '
            'untuk meningkatkan kualitas rekomendasi. Data kamu tidak dijual ke pihak ketiga. '
            'Insight analitik yang dibagikan ke mitra B2B bersifat anonim dan agregat.\n\n'
            'Data yang kami simpan:\n'
            '• Nama dan email (dari Firebase Auth)\n'
            '• Riwayat mood dan preferensi tontonan\n'
            '• Watchlist dan progress episode\n\n'
            'Kamu bisa menghapus akun kapan saja dari halaman Pengaturan Akun.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13,
              height: 1.6)),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );

  void _showFAQ() => showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.bgCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (_, ctrl) => ListView(
        controller: ctrl,
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Bantuan & FAQ', style: TextStyle(
            color: AppTheme.textPrimary, fontSize: 18,
            fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          ...[
            ('Apa itu StreamMatch?',
              'StreamMatch adalah aplikasi rekomendasi film berbasis AI yang membantu kamu '
              'menemukan tontonan terbaik dari semua platform streaming yang kamu miliki, '
              'berdasarkan mood dan waktu luangmu.'),
            ('Bagaimana cara kerja Mood AI?',
              'Pilih mood kamu (santai, seru, emosional, dll) dan durasi waktu yang tersedia. '
              'StreamMatch akan mencarikan film atau series yang paling cocok dari semua '
              'platform yang kamu aktifkan.'),
            ('Apa bedanya Free vs Premium?',
              'Pengguna Free bisa menggunakan semua fitur dasar. Premium memberikan '
              'rekomendasi AI tanpa batas, bebas iklan, sinkronisasi watchlist multi-device, '
              'dan akses ke mood history & analitik tontonan.'),
            ('Bagaimana cara upgrade ke Premium?',
              'Buka halaman Profil → tap tombol "Upgrade Rp 15.000/bulan" → '
              'pilih metode pembayaran (Transfer Bank, QRIS, GoPay, OVO, dll).'),
            ('Apakah data saya aman?',
              'Ya. StreamMatch menggunakan Firebase Authentication dan enkripsi data. '
              'Data analitik yang dibagikan ke mitra hanya bersifat anonim dan agregat.'),
          ].map((faq) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(faq.$1, style: const TextStyle(
                  color: AppTheme.textPrimary, fontSize: 14,
                  fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(faq.$2, style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13, height: 1.5)),
              ],
            ),
          )),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}
