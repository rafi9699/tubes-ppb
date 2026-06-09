import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/movie_service.dart';
import '../theme/app_theme.dart';
import '../widgets/movie_widgets.dart';
import 'detail_screen.dart';
import 'mood_screen.dart';
import 'search_screen.dart';
import 'swipe_match_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedPlatform = -1;
  List<Movie> _allMovies = [];
  List<Movie> _trending = [];
  bool _loading = true;

  static const _platforms = ['Netflix', 'Disney+', 'Vidio', 'Prime'];

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() => _loading = true);
    final all      = await MovieService.getAll();
    final trending = await MovieService.getTrending();
    if (!mounted) return;
    setState(() {
      _allMovies = all;
      _trending  = trending.isEmpty ? all.take(4).toList() : trending;
      _loading   = false;
    });
  }

  List<Movie> get _filtered {
    if (_selectedPlatform == -1) return _allMovies;
    if (_selectedPlatform >= _platforms.length) return _allMovies;
    final name = _platforms[_selectedPlatform];
    return _allMovies.where((m) => m.platform == name).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : RefreshIndicator(
              color: AppTheme.accent,
              backgroundColor: AppTheme.bgCard,
              onRefresh: _loadMovies,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    floating: true,
                    backgroundColor: AppTheme.bg,
                    expandedHeight: 64,
                    flexibleSpace: FlexibleSpaceBar(
                      titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: const TextSpan(children: [
                              TextSpan(text: 'Stream', style: TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                              TextSpan(text: 'Match', style: TextStyle(color: AppTheme.accent, fontSize: 22, fontWeight: FontWeight.w800)),
                            ]),
                          ),
                          // ── Search button ──────────────────────────
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SearchScreen()),
                            ),
                            child: Container(
                              width: 34, height: 34,
                              decoration: BoxDecoration(
                                color: AppTheme.bgSurface,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: const Center(
                                child: Icon(Icons.search_rounded, color: AppTheme.textSecondary, size: 18),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // Mood banner
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const MoodScreen())),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.bgCard,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppTheme.accent.withOpacity(0.3), width: 0.5),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42, height: 42,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accent.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(child: Text('🎯', style: TextStyle(fontSize: 20))),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Mau nonton apa malam ini?',
                                        style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
                                      SizedBox(height: 2),
                                      Text('Pilih mood, AI carikan tontonan terbaik',
                                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.accent, size: 14),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Swipe Match banner
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const SwipeMatchScreen())),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.accent.withOpacity(0.85),
                                  const Color(0xFF5A4FCF).withOpacity(0.85),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accent.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42, height: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(child: Text('⚡', style: TextStyle(fontSize: 20))),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Swipe Match',
                                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                                      SizedBox(height: 2),
                                      Text('Cari film seru dengan swipe kanan-kiri!',
                                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Platform filter
                        const Padding(
                          padding: EdgeInsets.only(left: 20, bottom: 10),
                          child: Text('Platform kamu',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                        ),
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            children: [
                              _chip(-1, 'Semua'),
                              ..._platforms.asMap().entries.map((e) => _chip(e.key, e.value)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Trending
                        const _SectionHeader(title: 'Trending minggu ini'),
                        const SizedBox(height: 12),
                        _trending.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: Text('Belum ada data', style: TextStyle(color: AppTheme.textMuted)),
                              )
                            : SizedBox(
                                height: 285,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  itemCount: _trending.length,
                                  itemBuilder: (ctx, i) {
                                    final m = _trending[i];
                                    return Padding(
                                      padding: EdgeInsets.only(right: i < _trending.length - 1 ? 12 : 0),
                                      child: MovieCardVertical(
                                        movie: m,
                                        onTap: () => Navigator.push(context, MaterialPageRoute(
                                          builder: (_) => DetailScreen(movie: m, allMovies: _allMovies))),
                                      ),
                                    );
                                  },
                                ),
                              ),
                        const SizedBox(height: 26),

                        // All / filtered
                        _SectionHeader(
                          title: _selectedPlatform == -1 ? 'Semua konten' : _platforms[_selectedPlatform],
                        ),
                        const SizedBox(height: 12),
                        _filtered.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: Text('Tidak ada film untuk platform ini',
                                    style: TextStyle(color: AppTheme.textMuted)),
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  children: _filtered.map((m) => MovieCardHorizontal(
                                    movie: m,
                                    onTap: () => Navigator.push(context, MaterialPageRoute(
                                      builder: (_) => DetailScreen(movie: m, allMovies: _allMovies))),
                                  )).toList(),
                                ),
                              ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _chip(int idx, String label) {
    final sel = _selectedPlatform == idx;
    return GestureDetector(
      onTap: () => setState(() => _selectedPlatform = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? AppTheme.accent.withOpacity(0.15) : AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: sel ? AppTheme.accent : AppTheme.border,
            width: sel ? 1.0 : 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: sel ? AppTheme.accent : AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Text(title,
      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
  );
}