import 'package:flutter/material.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';

class MoodHistoryScreen extends StatefulWidget {
  const MoodHistoryScreen({super.key});
  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  static const _moodEmojis = {
    'Santai':     '😌',
    'Seru':       '🔥',
    'Emosional':  '🥹',
    'Ketawa':     '😂',
    'Misteri':    '🕵️',
    'Inspiratif': '✨',
  };

  static const _moodColors = {
    'Santai':     Color(0xFF4FC3F7),
    'Seru':       Color(0xFFFF6B35),
    'Emosional':  Color(0xFFEC407A),
    'Ketawa':     Color(0xFFFFD54F),
    'Misteri':    Color(0xFF7C6FF7),
    'Inspiratif': Color(0xFF1DB954),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await AnalyticsService.getMoodHistory();
    if (!mounted) return;
    setState(() { _history = data; _loading = false; });
  }

  // Hitung mood terfavorit
  Map<String, int> get _moodCounts {
    final counts = <String, int>{};
    for (final item in _history) {
      final mood = item['mood'] as String? ?? '';
      counts[mood] = (counts[mood] ?? 0) + 1;
    }
    return counts;
  }

  String get _favoriteMood {
    final counts = _moodCounts;
    if (counts.isEmpty) return '-';
    return counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Mood'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : _history.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  color: AppTheme.accent,
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Stats card
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Analitik Mood Kamu',
                              style: TextStyle(color: AppTheme.textPrimary,
                                fontSize: 14, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 14),
                            Row(children: [
                              _StatBox(
                                label: 'Total Sesi',
                                value: '${_history.length}',
                                icon: Icons.history_rounded,
                                color: AppTheme.accent,
                              ),
                              const SizedBox(width: 10),
                              _StatBox(
                                label: 'Mood Favorit',
                                value: _moodEmojis[_favoriteMood] ?? '🎯',
                                icon: Icons.favorite_rounded,
                                color: _moodColors[_favoriteMood] ?? AppTheme.accent,
                                subtitle: _favoriteMood,
                              ),
                              const SizedBox(width: 10),
                              _StatBox(
                                label: 'Jenis Mood',
                                value: '${_moodCounts.length}',
                                icon: Icons.auto_awesome_rounded,
                                color: AppTheme.accentGreen,
                              ),
                            ]),
  
                            // Mood bar chart
                            const SizedBox(height: 16),
                            ...(_moodCounts.entries.toList()
                              ..sort((a, b) => b.value.compareTo(a.value)))
                              .take(4).map((e) {
                                final total = _history.length;
                                final pct   = total > 0 ? e.value / total : 0.0;
                                final color = _moodColors[e.key] ?? AppTheme.accent;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(children: [
                                    Text(_moodEmojis[e.key] ?? '🎯',
                                      style: const TextStyle(fontSize: 16)),
                                    const SizedBox(width: 8),
                                    Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e.key, style: const TextStyle(
                                          color: AppTheme.textSecondary, fontSize: 12)),
                                        const SizedBox(height: 3),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: pct,
                                            backgroundColor: AppTheme.bgSurface,
                                            valueColor: AlwaysStoppedAnimation(color),
                                            minHeight: 6,
                                          ),
                                        ),
                                      ],
                                    )),
                                    const SizedBox(width: 8),
                                    Text('${(pct * 100).round()}%',
                                      style: const TextStyle(
                                        color: AppTheme.textMuted, fontSize: 11)),
                                  ]),
                                );
                              }).toList(),
                          ],
                        ),
                      ),

                      // List history
                      const Text('Histori', style: TextStyle(
                        color: AppTheme.textPrimary, fontSize: 16,
                        fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      ..._history.map((item) {
                        final mood    = item['mood'] as String? ?? '';
                        final dur     = item['duration_preference'] as String?;
                        final date    = DateTime.tryParse(
                          item['created_at'] as String? ?? '');
                        final color   = _moodColors[mood] ?? AppTheme.accent;
                        final emoji   = _moodEmojis[mood] ?? '🎯';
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
                              width: 42, height: 42,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(child: Text(emoji,
                                style: const TextStyle(fontSize: 20))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(mood, style: TextStyle(
                                  color: color, fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                                if (dur != null)
                                  Text('Durasi: $dur', style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 12)),
                              ],
                            )),
                            if (date != null)
                              Text(
                                '${date.day}/${date.month}/${date.year}',
                                style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 11),
                              ),
                          ]),
                        );
                      }),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 68, height: 68,
          decoration: BoxDecoration(
            color: AppTheme.bgSurface, shape: BoxShape.circle),
          child: const Center(child: Text('🎯',
            style: TextStyle(fontSize: 30))),
        ),
        const SizedBox(height: 14),
        const Text('Belum ada riwayat mood',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 15,
            fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        const Text('Coba pilih mood di tab Mood AI dulu!',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      ],
    ),
  );
}

class _StatBox extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final String? subtitle;
  const _StatBox({required this.label, required this.value,
    required this.icon, required this.color, this.subtitle});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: color, fontSize: 20,
            fontWeight: FontWeight.w700)),
          if (subtitle != null)
            Text(subtitle!, style: const TextStyle(
              color: AppTheme.textMuted, fontSize: 10)),
          Text(label, style: const TextStyle(
            color: AppTheme.textMuted, fontSize: 10)),
        ],
      ),
    ),
  );
}
