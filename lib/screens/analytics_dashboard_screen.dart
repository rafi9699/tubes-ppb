import 'package:flutter/material.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});
  @override
  State<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await AnalyticsService.getPlatformStats();
    if (!mounted) return;
    setState(() { _stats = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Intelligence'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : _stats == null
              ? const Center(child: Text('Gagal memuat data',
                  style: TextStyle(color: AppTheme.textMuted)))
              : RefreshIndicator(
                  color: AppTheme.accent, onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.accent.withOpacity(0.2)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.insights_rounded,
                            color: AppTheme.accent, size: 28),
                          const SizedBox(width: 14),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('B2B Data Intelligence',
                                style: TextStyle(color: AppTheme.textPrimary,
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                              Text('${_stats!['active_users'] ?? 0} pengguna aktif',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 13)),
                            ],
                          )),
                        ]),
                      ),

                      // Platform Stats
                      _sectionTitle('Distribusi Platform'),
                      const SizedBox(height: 10),
                      ...(_stats!['platform_stats'] as List? ?? []).map((p) {
                        final name  = p['platform'] as String? ?? '';
                        final total = p['total_bookmarks'] as int? ?? 0;
                        final color = _platformColor(name);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border, width: 0.5),
                          ),
                          child: Row(children: [
                            Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Center(child: Text(
                                name.isNotEmpty ? name[0] : '?',
                                style: TextStyle(color: color,
                                  fontWeight: FontWeight.w700))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(name,
                              style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 14))),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('$total bookmarks',
                                style: TextStyle(color: color,
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                          ]),
                        );
                      }),
                      const SizedBox(height: 20),

                      // Mood Stats
                      _sectionTitle('Distribusi Mood Penonton'),
                      const SizedBox(height: 10),
                      ...(_stats!['mood_stats'] as List? ?? []).map((m) {
                        final mood  = m['mood'] as String? ?? '';
                        final total = m['total'] as int? ?? 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border, width: 0.5),
                          ),
                          child: Row(children: [
                            Text(_moodEmoji(mood),
                              style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(mood,
                              style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 14))),
                            Text('$total sesi',
                              style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13)),
                          ]),
                        );
                      }),
                      const SizedBox(height: 20),

                      // Top Movies
                      _sectionTitle('Film Terpopuler (by Bookmark)'),
                      const SizedBox(height: 10),
                      ...(_stats!['top_movies'] as List? ?? [])
                          .take(5).toList().asMap().entries.map((e) {
                        final m     = e.value;
                        final rank  = e.key + 1;
                        final title = m['title'] as String? ?? '';
                        final platform = m['platform'] as String? ?? '';
                        final count = m['bookmark_count'] as int? ?? 0;
                        final color = _platformColor(platform);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border, width: 0.5),
                          ),
                          child: Row(children: [
                            Container(
                              width: 28, height: 28,
                              decoration: BoxDecoration(
                                color: rank <= 3
                                    ? AppTheme.accent.withOpacity(0.15)
                                    : AppTheme.bgSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Center(child: Text('$rank',
                                style: TextStyle(
                                  color: rank <= 3
                                      ? AppTheme.accent
                                      : AppTheme.textMuted,
                                  fontSize: 12, fontWeight: FontWeight.w700))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: const TextStyle(
                                  color: AppTheme.textPrimary, fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                                Text(platform, style: TextStyle(
                                  color: color, fontSize: 12)),
                              ],
                            )),
                            Text('$count ⭐',
                              style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 13)),
                          ]),
                        );
                      }),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16,
      fontWeight: FontWeight.w700));

  Color _platformColor(String name) {
    switch (name) {
      case 'Netflix':  return const Color(0xFFE50914);
      case 'Disney+':  return const Color(0xFF113CCF);
      case 'Vidio':    return const Color(0xFF00B4FF);
      case 'Prime':    return const Color(0xFF00A8E1);
      default:         return AppTheme.accent;
    }
  }

  String _moodEmoji(String mood) {
    const map = {
      'Santai': '😌', 'Seru': '🔥', 'Emosional': '🥹',
      'Ketawa': '😂', 'Misteri': '🕵️', 'Inspiratif': '✨',
    };
    return map[mood] ?? '🎯';
  }
}
