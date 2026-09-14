import 'package:flutter/material.dart';
import 'package:streammatch/data/models/models.dart';
import 'package:streammatch/data/dummy/sample_data.dart';
import 'package:streammatch/data/services/movie_service.dart';
import 'package:streammatch/data/services/analytics_service.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/core/widgets/movie_widgets.dart';
import 'package:streammatch/features/discover/detail_screen.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});
  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  int? _mood;
  int _dur = 1;
  bool _results = false;
  bool _loadingResults = false;
  List<Movie> _moodMovies = [];

  static const _durs = ['< 30 menit', '~1 jam', '> 2 jam', 'Bebas'];

  Future<void> _getRecommendations() async {
    if (_mood == null) return;
    setState(() { _loadingResults = true; _results = true; });

    final moodLabel = SampleData.moods[_mood!].label;
    final durLabel  = _durs[_dur];

    await AnalyticsService.recordMood(moodLabel, duration: durLabel);

    final movies = await MovieService.getByMood(moodLabel);

    if (!mounted) return;
    setState(() {
      _moodMovies = movies;
      _loadingResults = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _results ? _buildResults() : _buildPicker();
  }

  Widget _buildPicker() => Scaffold(
    appBar: AppBar(title: const Text('Mau nonton apa?')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('AI StreamMatch', style: TextStyle(
                  color: AppTheme.accent, fontSize: 12,
                  fontWeight: FontWeight.w600)),
                SizedBox(height: 8),
                Text('Ceritakan suasana hati kamu,\nkami carikan tontonan terbaik.',
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 19,
                    fontWeight: FontWeight.w700, height: 1.3)),
                SizedBox(height: 5),
                Text('Dari semua platform yang kamu punya.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 26),

          const Text('Mood kamu sekarang?', style: TextStyle(
            color: AppTheme.textPrimary, fontSize: 15,
            fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 10,
              mainAxisSpacing: 10, childAspectRatio: 1.9),
            itemCount: SampleData.moods.length,
            itemBuilder: (_, i) {
              final m = SampleData.moods[i];
              final sel = _mood == i;
              return GestureDetector(
                onTap: () => setState(() => _mood = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sel ? m.color.withOpacity(0.15) : AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: sel ? m.color : AppTheme.border,
                      width: sel ? 1.5 : 0.5),
                  ),
                  child: Row(children: [
                    Text(m.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(m.label, style: TextStyle(
                          color: sel ? m.color : AppTheme.textPrimary,
                          fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(m.description, style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 11),
                          maxLines: 1),
                      ],
                    )),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          const Text('Waktu yang kamu punya?', style: TextStyle(
            color: AppTheme.textPrimary, fontSize: 15,
            fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: _durs.asMap().entries.map((e) {
              final sel = _dur == e.key;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _dur = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.only(right: e.key < 3 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppTheme.accent.withOpacity(0.15)
                          : AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sel ? AppTheme.accent : AppTheme.border,
                        width: sel ? 1.5 : 0.5),
                    ),
                    child: Text(e.value, textAlign: TextAlign.center,
                      style: TextStyle(
                        color: sel ? AppTheme.accent : AppTheme.textSecondary,
                        fontSize: 11,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _mood != null ? _getRecommendations : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                disabledBackgroundColor: AppTheme.bgSurface,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                _mood == null ? 'Pilih mood dulu 👆' : 'Carikan tontonan!',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    ),
  );

  Widget _buildResults() {
    final mood = SampleData.moods[_mood!];
    return Scaffold(
      appBar: AppBar(title: const Text('Rekomendasi')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: mood.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: mood.color.withOpacity(0.3), width: 0.5),
            ),
            child: Row(children: [
              Text(mood.emoji, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mood ${mood.label}', style: TextStyle(
                    color: mood.color, fontSize: 14,
                    fontWeight: FontWeight.w600)),
                  Text(
                    _loadingResults
                        ? 'Mencari tontonan...'
                        : '${_moodMovies.length} tontonan ditemukan',
                    style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12)),
                ],
              )),
              GestureDetector(
                onTap: () => setState(() {
                  _results = false;
                  _moodMovies = [];
                }),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.refresh_rounded,
                    color: AppTheme.textSecondary, size: 15),
                ),
              ),
            ]),
          ),

          Expanded(
            child: _loadingResults
                ? const Center(child: CircularProgressIndicator(
                    color: AppTheme.accent))
                : _moodMovies.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(mood.emoji,
                              style: const TextStyle(fontSize: 48)),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada film untuk mood ${mood.label}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 14)),
                            const SizedBox(height: 8),
                            const Text(
                              'Coba mood lain atau minta admin tambah film',
                              style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _moodMovies.length,
                        itemBuilder: (ctx, i) => MovieCardHorizontal(
                          movie: _moodMovies[i],
                          onTap: () => Navigator.push(ctx,
                            MaterialPageRoute(builder: (_) => DetailScreen(
                              movie: _moodMovies[i],
                              allMovies: _moodMovies))),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
