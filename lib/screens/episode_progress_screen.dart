import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/movie_widgets.dart';
import 'detail_screen.dart';

class EpisodeProgressScreen extends StatefulWidget {
  const EpisodeProgressScreen({super.key});
  @override
  State<EpisodeProgressScreen> createState() => _EpisodeProgressScreenState();
}

class _EpisodeProgressScreenState extends State<EpisodeProgressScreen> {
  bool _loading = true;
  List<EpisodeProgress> _progressList = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await ProgressService.fetchAll();
    if (!mounted) return;
    setState(() {
      _progressList = ProgressService.allProgress;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Tontonan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : _progressList.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  color: AppTheme.accent,
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Stats
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(children: [
                          _Stat(
                            label: 'Sedang Ditonton',
                            value: '${_progressList.where((p) => !p.isCompleted).length}',
                            color: AppTheme.accent,
                          ),
                          Container(width: 0.5, height: 30, color: AppTheme.border),
                          _Stat(
                            label: 'Selesai',
                            value: '${_progressList.where((p) => p.isCompleted).length}',
                            color: AppTheme.accentGreen,
                          ),
                          Container(width: 0.5, height: 30, color: AppTheme.border),
                          _Stat(
                            label: 'Total',
                            value: '${_progressList.length}',
                            color: AppTheme.textSecondary,
                          ),
                        ]),
                      ),

                      // Sedang ditonton
                      if (_progressList.any((p) => !p.isCompleted)) ...[
                        const _Header(title: 'Sedang Ditonton'),
                        const SizedBox(height: 10),
                        ..._progressList
                            .where((p) => !p.isCompleted)
                            .map((p) => _ProgressCard(progress: p, onUpdate: _load)),
                        const SizedBox(height: 20),
                      ],

                      // Selesai
                      if (_progressList.any((p) => p.isCompleted)) ...[
                        const _Header(title: 'Selesai Ditonton'),
                        const SizedBox(height: 10),
                        ..._progressList
                            .where((p) => p.isCompleted)
                            .map((p) => _ProgressCard(progress: p, onUpdate: _load)),
                      ],

                      const SizedBox(height: 80),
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
          child: const Center(child: Icon(Icons.history_rounded,
            color: AppTheme.textMuted, size: 30)),
        ),
        const SizedBox(height: 14),
        const Text('Belum ada riwayat tontonan',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 15,
            fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        const Text('Update progress episode dari halaman detail film',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 13,
            height: 1.5)),
      ],
    ),
  );
}

class _ProgressCard extends StatelessWidget {
  final EpisodeProgress progress;
  final VoidCallback onUpdate;
  const _ProgressCard({required this.progress, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    final pct = progress.progressPercent;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Icon(Icons.movie_outlined,
                color: AppTheme.textMuted, size: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Film ID: ${progress.movieId}',
                  style: const TextStyle(color: AppTheme.textPrimary,
                    fontSize: 14, fontWeight: FontWeight.w600)),
                Text(
                  progress.isCompleted
                      ? 'Selesai ditonton ✅'
                      : 'Episode ${progress.currentEpisode} dari ${progress.totalEpisodes}',
                  style: TextStyle(
                    color: progress.isCompleted
                        ? AppTheme.accentGreen
                        : AppTheme.textSecondary,
                    fontSize: 12)),
              ],
            )),
            // Update episode button
            if (!progress.isCompleted)
              GestureDetector(
                onTap: () => _showUpdateDialog(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Update',
                    style: TextStyle(color: AppTheme.accent, fontSize: 12,
                      fontWeight: FontWeight.w600)),
                ),
              ),
          ]),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppTheme.bgSurface,
              valueColor: AlwaysStoppedAnimation(
                progress.isCompleted ? AppTheme.accentGreen : AppTheme.accent),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${(pct * 100).round()}% selesai',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              if (progress.lastWatchedAt != null)
                Text(
                  'Terakhir: ${progress.lastWatchedAt!.day}/${progress.lastWatchedAt!.month}',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showUpdateDialog(BuildContext context) async {
    int episode = progress.currentEpisode;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Update Progress',
          style: TextStyle(color: AppTheme.textPrimary)),
        content: StatefulBuilder(
          builder: (ctx, setS) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Sedang di episode berapa?',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_rounded,
                      color: AppTheme.accent),
                    onPressed: episode > 1 ? () => setS(() => episode--) : null,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$episode',
                      style: const TextStyle(color: AppTheme.textPrimary,
                        fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_rounded,
                      color: AppTheme.accent),
                    onPressed: episode < progress.totalEpisodes
                        ? () => setS(() => episode++)
                        : null,
                  ),
                ],
              ),
              Text('dari ${progress.totalEpisodes} episode',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
              style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ProgressService.updateProgress(
                movieId: progress.movieId,
                currentEpisode: episode,
                totalEpisodes: progress.totalEpisodes,
              );
              onUpdate();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  const _Header({required this.title});
  @override
  Widget build(BuildContext context) => Text(title,
    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15,
      fontWeight: FontWeight.w700));
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(children: [
      Text(value, style: TextStyle(color: color, fontSize: 20,
        fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
        textAlign: TextAlign.center),
    ]),
  );
}
