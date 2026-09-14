import 'package:flutter/material.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/core/widgets/movie_widgets.dart';
import 'package:streammatch/data/services/watchlist_service.dart';
import 'package:streammatch/features/discover/detail_screen.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});
  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  bool _loading = true;

  static const _platformColors = {
    'Netflix': Color(0xFFE50914),
    'Disney+': Color(0xFF113CCF),
    'Vidio':   Color(0xFF00B4FF),
    'Prime':   Color(0xFF00A8E1),
  };

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    setState(() => _loading = true);
    await WatchlistService.fetchAll();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final list = WatchlistService.all;
    final platforms = list.map((m) => m.platform).toSet().toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlist'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${list.length} judul',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : RefreshIndicator(
              color: AppTheme.accent,
              backgroundColor: AppTheme.bgCard,
              onRefresh: _loadWatchlist,
              child: list.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 68, height: 68,
                                  decoration: BoxDecoration(
                                    color: AppTheme.bgSurface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.bookmark_border_rounded,
                                      color: AppTheme.textMuted, size: 30),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text('Watchlist masih kosong',
                                  style: TextStyle(color: AppTheme.textPrimary,
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 5),
                                const Text(
                                  'Simpan film & series favoritmu\nbiar tidak ketinggalan',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppTheme.textSecondary,
                                    fontSize: 13, height: 1.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(children: [
                            _Stat(label: 'Disimpan', value: '${list.length}'),
                            Container(width: 0.5, height: 30, color: AppTheme.border),
                            _Stat(label: 'Platform', value: '${platforms.length}'),
                            Container(width: 0.5, height: 30, color: AppTheme.border),
                            const _Stat(label: 'Selesai', value: '0'),
                          ]),
                        ),

                        ...platforms.map((platform) {
                          final items = list.where((m) => m.platform == platform).toList();
                          if (items.isEmpty) return const SizedBox.shrink();
                          final color = _platformColors[platform] ?? AppTheme.accent;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: Row(children: [
                                  Container(
                                    width: 7, height: 7,
                                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(platform, style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                                ]),
                              ),
                              ...items.map((m) => MovieCardHorizontal(
                                movie: m,
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(
                                    builder: (_) => DetailScreen(movie: m, allMovies: list)));
                                  _loadWatchlist();
                                },
                              )),
                            ],
                          );
                        }),
                        const SizedBox(height: 80),
                      ],
                    ),
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(
        color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
    ]),
  );
}
