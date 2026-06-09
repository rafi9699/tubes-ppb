import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/watch_history_service.dart';
import '../theme/app_theme.dart';

class WatchAnalyticsScreen extends StatefulWidget {
  const WatchAnalyticsScreen({super.key});

  @override
  State<WatchAnalyticsScreen> createState() => _WatchAnalyticsScreenState();
}

class _WatchAnalyticsScreenState extends State<WatchAnalyticsScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final history = await WatchHistoryService.fetchHistory();
    if (mounted) {
      setState(() {
        _history = history;
        _loading = false;
      });
    }
  }

  // Menghitung total durasi dalam jam
  double _calculateTotalHours() {
    double totalHours = 0;
    for (var entry in _history) {
      final Movie movie = entry['movie'];
      totalHours += _parseDurationToHours(movie.duration);
    }
    return totalHours;
  }

  double _parseDurationToHours(String duration) {
    try {
      final clean = duration.trim().toLowerCase();
      if (clean.contains('eps')) {
        // Asumsi rata-rata episode 45 menit (0.75 jam)
        final epsNum = double.tryParse(clean.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
        return epsNum * 0.75;
      }
      
      double hours = 0;
      // Ambil jam
      if (clean.contains('j')) {
        final parts = clean.split('j');
        hours += double.tryParse(parts[0].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        
        // Ambil menit dari sisa
        if (parts.length > 1 && parts[1].contains('m')) {
          hours += (double.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0) / 60.0;
        }
      } else if (clean.contains('m')) {
        hours += (double.tryParse(clean.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0) / 60.0;
      } else {
        // Fallback default jika format tidak dikenal
        return 1.8;
      }
      return hours;
    } catch (_) {
      return 1.5; // default fallback
    }
  }

  // Distribusi platform
  Map<String, int> _getPlatformDistribution() {
    final Map<String, int> dist = {};
    for (var entry in _history) {
      final Movie movie = entry['movie'];
      dist[movie.platform] = (dist[movie.platform] ?? 0) + 1;
    }
    return dist;
  }

  // Genre teratas
  List<MapEntry<String, int>> _getTopGenres() {
    final Map<String, int> counts = {};
    for (var entry in _history) {
      final Movie movie = entry['movie'];
      // Bersihkan dan pisahkan genre jika ditulis gabung
      final genres = movie.genre.split(RegExp(r'·|,|/')).map((g) => g.trim());
      for (var genre in genres) {
        if (genre.isNotEmpty && genre != '-') {
          counts[genre] = (counts[genre] ?? 0) + 1;
        }
      }
    }
    final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted;
  }

  // Mood analisis berdasarkan tags
  Map<String, double> _getMoodAnalytics() {
    // Mapping tag kata kunci ke kategori mood
    final moodTags = {
      '😌 Santai': ['ringan', 'keluarga', 'romansa', 'santai', 'biasa', 'relatable', 'lokal'],
      '🔥 Seru': ['seru', 'aksi', 'tegang', 'sci-fi', 'tantangan', 'epik', 'petualangan'],
      '🥹 Emosional': ['emosional', 'drama', 'sedih', 'menyentuh', 'sejarah', 'serius'],
      '😂 Ketawa': ['komedi', 'lucu', 'humor', 'parodi', 'unik'],
      '🕵️ Misteri': ['misteri', 'thriller', 'teka-teki', 'gelap', 'intens', 'mencekam'],
      '✨ Inspiratif': ['inspiratif', 'motivasi', 'nyata', 'realistis', 'artistik', 'visual memukau'],
    };

    final Map<String, double> moodCounts = {
      '😌 Santai': 0,
      '🔥 Seru': 0,
      '🥹 Emosional': 0,
      '😂 Ketawa': 0,
      '🕵️ Misteri': 0,
      '✨ Inspiratif': 0,
    };

    double totalWeighted = 0;

    for (var entry in _history) {
      final Movie movie = entry['movie'];
      for (var tag in movie.tags) {
        final cleanTag = tag.trim().toLowerCase();
        
        moodTags.forEach((mood, keywords) {
          for (var kw in keywords) {
            if (cleanTag.contains(kw) || kw.contains(cleanTag)) {
              moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
              totalWeighted++;
            }
          }
        });
      }
    }

    if (totalWeighted > 0) {
      moodCounts.forEach((key, value) {
        moodCounts[key] = (value / totalWeighted) * 100;
      });
    }

    return moodCounts;
  }

  @override
  Widget build(BuildContext context) {
    final totalMovies = _history.length;
    final totalHours = _calculateTotalHours();
    final platformDist = _getPlatformDistribution();
    final topGenres = _getTopGenres();
    final moodAnalytics = _getMoodAnalytics();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analitik Tontonan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : RefreshIndicator(
              color: AppTheme.accent,
              backgroundColor: AppTheme.bgCard,
              onRefresh: _loadData,
              child: _history.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Summary Metrics ────────────────────────────────
                          _buildSummaryCards(totalMovies, totalHours),
                          const SizedBox(height: 24),

                          // ── Platform Distribution ────────────────────────
                          const Text(
                            'Preferensi Platform',
                            style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          _buildPlatformChart(platformDist, totalMovies),
                          const SizedBox(height: 28),

                          // ── Favorite Genres ──────────────────────────────
                          const Text(
                            'Genre Terfavorit',
                            style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          _buildGenreChart(topGenres, totalMovies),
                          const SizedBox(height: 28),

                          // ── Mood History Breakdown ──────────────────────
                          const Text(
                            'Kecenderungan Mood',
                            style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Analisis suasana hati berdasarkan film yang Anda selesaikan.',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                          ),
                          const SizedBox(height: 14),
                          _buildMoodAnalyticsGrid(moodAnalytics),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppTheme.bgCard,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.analytics_outlined, color: AppTheme.accent, size: 36),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum ada data analisis',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tonton minimal 1 film untuk mengaktifkan\nhalaman statistik premium ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(int totalMovies, double totalHours) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.movie_rounded, color: AppTheme.accent, size: 24),
                const SizedBox(height: 14),
                Text(
                  '$totalMovies',
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Judul Ditonton',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.access_time_filled_rounded, color: AppTheme.accentAlt, size: 24),
                const SizedBox(height: 14),
                Text(
                  totalHours.toStringAsFixed(1),
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Estimasi Jam Nonton',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlatformChart(Map<String, int> dist, int total) {
    if (dist.isEmpty) return const SizedBox.shrink();

    final platformColors = {
      'Netflix': AppTheme.netflix,
      'Disney+': AppTheme.disney,
      'Vidio': AppTheme.vidio,
      'Prime': AppTheme.prime,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          // Bar gabungan
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 16,
              child: Row(
                children: dist.entries.map((entry) {
                  final color = platformColors[entry.key] ?? AppTheme.accent;
                  final percentage = entry.value / total;
                  return Expanded(
                    flex: (percentage * 100).round(),
                    child: Container(color: color),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Legend / Detail list
          Column(
            children: dist.entries.map((entry) {
              final color = platformColors[entry.key] ?? AppTheme.accent;
              final percent = (entry.value / total) * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      entry.key,
                      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(
                      '${entry.value}x (${percent.toStringAsFixed(0)}%)',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGenreChart(List<MapEntry<String, int>> genres, int total) {
    if (genres.isEmpty) return const SizedBox.shrink();
    
    // Ambil maksimal 4 genre teratas
    final topList = genres.take(4).toList();
    final maxVal = genres.first.value;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: topList.map((entry) {
          final ratio = entry.value / maxVal;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${entry.value} kali',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: AppTheme.bgSurface,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMoodAnalyticsGrid(Map<String, double> moodAnalytics) {
    final colors = {
      '😌 Santai': const Color(0xFF4FC3F7),
      '🔥 Seru': const Color(0xFFFF6B35),
      '🥹 Emosional': const Color(0xFFEC407A),
      '😂 Ketawa': const Color(0xFFFFD54F),
      '🕵️ Misteri': const Color(0xFF7C6FF7),
      '✨ Inspiratif': const Color(0xFF1DB954),
    };

    // Filter mood yang memiliki nilai > 0 (jika semuanya 0, tampilkan default 0%)
    final totalSum = moodAnalytics.values.reduce((a, b) => a + b);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.8,
      ),
      itemCount: moodAnalytics.length,
      itemBuilder: (_, i) {
        final key = moodAnalytics.keys.elementAt(i);
        final value = totalSum == 0 ? 0.0 : moodAnalytics[key]!;
        final color = colors[key] ?? AppTheme.accent;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                key,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: value / 100.0,
                        minHeight: 5,
                        backgroundColor: AppTheme.bgSurface,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${value.toStringAsFixed(0)}%',
                    style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
