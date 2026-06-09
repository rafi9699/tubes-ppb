import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/movie_service.dart';
import '../services/watchlist_service.dart';
import '../services/watch_history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/movie_widgets.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;
  final List<Movie> allMovies;
  const DetailScreen({super.key, required this.movie, this.allMovies = const []});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late bool _saved;
  List<Movie> _similar = [];

  @override
  void initState() {
    super.initState();
    _saved = WatchlistService.isBookmarked(widget.movie.id);
    _loadSimilar();
  }

  Future<void> _loadSimilar() async {
    List<Movie> similar;
    if (widget.allMovies.isNotEmpty) {
      similar = widget.allMovies
          .where((mv) => mv.id != widget.movie.id)
          .take(4)
          .toList();
    } else {
      final all = await MovieService.getAll();
      similar = all
          .where((mv) => mv.id != widget.movie.id)
          .take(4)
          .toList();
    }
    if (!mounted) return;
    setState(() => _similar = similar);
  }

  void _toggleBookmark() {
    final m = widget.movie;
    setState(() {
      _saved = !_saved;
      m.isBookmarked = _saved;
    });
    if (_saved) {
      WatchlistService.add(m);
    } else {
      WatchlistService.remove(m.id);
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_saved ? 'Ditambahkan ke Watchlist' : 'Dihapus dari Watchlist'),
      backgroundColor: AppTheme.bgSurface,
      duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.movie;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 290,
            pinned: true,
            backgroundColor: AppTheme.bg,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_rounded, size: 15, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: Icon(
                    _saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    size: 17,
                    color: _saved ? AppTheme.accent : Colors.white,
                  ),
                ),
                onPressed: _toggleBookmark,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    m.posterUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppTheme.bgSurface,
                      child: const Center(
                        child: Icon(Icons.movie_outlined, color: AppTheme.textMuted, size: 60),
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.4, 1.0],
                        colors: [Colors.transparent, AppTheme.bg],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text(m.genre,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    PlatformBadge(name: m.platform, color: m.platformColor),
                    RatingChip(rating: m.rating),
                    _pill(m.year.toString()),
                    _pill(m.duration),
                  ]),
                  const SizedBox(height: 18),
                  Text(m.description,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.6)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: m.tags.map((t) => TagChip(label: t)).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Tonton button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await WatchHistoryService.addToHistory(m);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Membuka ${m.platform}... Ditambahkan ke Riwayat'),
                          backgroundColor: m.platformColor,
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ));
                      },
                      icon: const Icon(Icons.play_circle_filled_rounded, size: 19),
                      label: Text('Tonton di ${m.platform}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: m.platformColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Watchlist button — sama dengan ikon di atas
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _toggleBookmark,
                      icon: Icon(
                        _saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 17,
                      ),
                      label: Text(_saved ? 'Tersimpan di Watchlist' : 'Simpan ke Watchlist'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _saved ? AppTheme.accent : AppTheme.textSecondary,
                        side: BorderSide(
                          color: _saved ? AppTheme.accent : AppTheme.border,
                          width: _saved ? 1.0 : 0.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Konten serupa
                  const Text('Konten serupa',
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _similar.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2),
                          ),
                        )
                      : SizedBox(
                          height: 285,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _similar.length,
                            itemBuilder: (ctx, i) {
                              final s = _similar[i];
                              return Padding(
                                padding: EdgeInsets.only(right: i < _similar.length - 1 ? 12 : 0),
                                child: MovieCardVertical(
                                  movie: s,
                                  onTap: () => Navigator.pushReplacement(
                                    ctx,
                                    MaterialPageRoute(
                                      builder: (_) => DetailScreen(
                                        movie: s,
                                        allMovies: _similar,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppTheme.bgSurface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
  );
}