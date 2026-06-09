import 'package:flutter_secure_storage/flutter_secure_storage.dart'
    as flutter_secure_storage;
import '../utils/constants.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});
  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _formKey  = GlobalKey<FormState>();
  bool _nameLoading   = false;
  bool _avatarLoading = false;
  String _name        = '';
  String _email       = '';
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final name      = await AuthService.getUserName();
    final storage   = const flutter_secure_storage.FlutterSecureStorage();
    final email     = await storage.read(key: AppConstants.keyUserEmail);
    final avatarUrl = await UserService.getAvatarUrl();
    setState(() {
      _name      = name ?? '';
      _email     = email ?? '';
      _avatarUrl = avatarUrl;
      _nameCtrl.text = _name;
    });
  }

  Future<void> _updateName() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _nameLoading = true);
    final res = await UserService.updateName(_nameCtrl.text.trim());
    if (!mounted) return;
    setState(() { _nameLoading = false; _name = _nameCtrl.text.trim(); });
    _showSnack(res['message'] ?? 'Nama diupdate', error: res['success'] != true);
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 400, maxHeight: 400, imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _avatarLoading = true);
    final res = await UserService.updateAvatar(File(picked.path));
    if (!mounted) return;
    setState(() {
      _avatarLoading = false;
      if (res['success'] == true) _avatarUrl = res['avatar_url'];
    });
    _showSnack(res['success'] == true ? 'Foto profil diupdate!' : res['message'],
      error: res['success'] != true);
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Akun?',
          style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'Semua data kamu termasuk watchlist akan dihapus permanen. Tindakan ini tidak bisa dibatalkan.',
          style: TextStyle(color: AppTheme.textSecondary, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
              style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus Akun',
              style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final res = await UserService.deleteAccount();
    if (!mounted) return;

    if (res['success'] == true) {
      await AuthService.logout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } else {
      _showSnack(res['message'] ?? 'Gagal menghapus akun', error: true);
    }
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
      appBar: AppBar(title: const Text('Pengaturan Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Avatar ──────────────────────────────────────────────────
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickAvatar,
                    child: Stack(
                      children: [
                        Container(
                          width: 88, height: 88,
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.accent.withOpacity(0.4), width: 2),
                          ),
                          child: ClipOval(
                            child: _avatarUrl != null
                                ? Image.network(_avatarUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Text(_initials,
                                        style: const TextStyle(
                                          color: AppTheme.accent,
                                          fontSize: 30, fontWeight: FontWeight.w700)),
                                    ))
                                : Center(
                                    child: Text(_initials,
                                      style: const TextStyle(
                                        color: AppTheme.accent,
                                        fontSize: 30, fontWeight: FontWeight.w700)),
                                  ),
                          ),
                        ),
                        Positioned(
                          right: 0, bottom: 0,
                          child: Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              color: AppTheme.accent,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.bg, width: 2),
                            ),
                            child: _avatarLoading
                                ? const Padding(
                                    padding: EdgeInsets.all(5),
                                    child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                                : const Icon(Icons.camera_alt_rounded,
                                    color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tap untuk ganti foto profil',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Update nama ──────────────────────────────────────────────
            const Text('Nama', style: TextStyle(
              color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameCtrl,
                      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'Nama lengkap kamu',
                        prefixIcon: Icon(Icons.person_outline_rounded,
                          color: AppTheme.textMuted, size: 18),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Nama wajib diisi';
                        if (v.trim().length < 2) return 'Minimal 2 karakter';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _nameLoading ? null : _updateName,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16)),
                      child: _nameLoading
                          ? const SizedBox(width: 18, height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Email (read only) ─────────────────────────────────────────
            const Text('Email', style: TextStyle(
              color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: Row(children: [
                const Icon(Icons.email_outlined, color: AppTheme.textMuted, size: 18),
                const SizedBox(width: 12),
                Expanded(child: Text(_email,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('via Firebase',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                ),
              ]),
            ),
            const SizedBox(height: 32),

            // ── Danger zone ──────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.error.withOpacity(0.3), width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Danger Zone',
                    style: TextStyle(color: AppTheme.error, fontSize: 13,
                      fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  const Text(
                    'Menghapus akun akan menghapus semua data kamu secara permanen.',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12,
                      height: 1.5)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _deleteAccount,
                      icon: const Icon(Icons.delete_forever_rounded, size: 17),
                      label: const Text('Hapus Akun Saya'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: const BorderSide(color: AppTheme.error, width: 0.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}