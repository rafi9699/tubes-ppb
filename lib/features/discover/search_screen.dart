import 'package:flutter/material.dart';
import 'package:streammatch/data/models/models.dart';
import 'package:streammatch/data/services/movie_service.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/core/widgets/movie_widgets.dart';
import 'package:streammatch/features/discover/detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  List<Movie> _all = [];
  List<Movie> _results = [];
  bool _loading = true;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final movies = await MovieService.getAll();
    if (!mounted) return;
    setState(() {
      _all = movies;
      _loading = false;
    });
  }

  void _search(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      _searched = q.isNotEmpty;
      if (q.isEmpty) {
        _results = [];
        return;
      }
      _results = _all.where((m) =>
        m.title.toLowerCase().contains(q) ||
        m.genre.toLowerCase().contains(q) ||
        m.platform.toLowerCase().contains(q) ||
        m.tags.any((t) => t.toLowerCase().contains(q))
      ).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Cari film, genre, platform...',
            hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 15),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted, size: 18),
                    onPressed: () {
                      _ctrl.clear();
                      _search('');
                    },
                  )
                : null,
          ),
          onChanged: _search,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : !_searched
              ? _buildSuggestions()
              : _results.isEmpty
                  ? _buildEmpty()
                  : _buildResults(),
    );
  }

  Widget _buildSuggestions() {
    final popular = _all.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Text('Film populer', style: TextStyle(
            color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: popular.length,
            itemBuilder: (ctx, i) => MovieCardHorizontal(
              movie: popular[i],
              onTap: () => Navigator.push(ctx,
                MaterialPageRoute(builder: (_) => DetailScreen(movie: popular[i], allMovies: _all))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68, height: 68,
            decoration: BoxDecoration(color: AppTheme.bgSurface, shape: BoxShape.circle),
            child: const Center(
              child: Icon(Icons.search_off_rounded, color: AppTheme.textMuted, size: 30),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '"${_ctrl.text}" tidak ditemukan',
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          const Text('Coba kata kunci lain', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '${_results.length} hasil untuk "${_ctrl.text}"',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _results.length,
            itemBuilder: (ctx, i) => MovieCardHorizontal(
              movie: _results[i],
              onTap: () => Navigator.push(ctx,
                MaterialPageRoute(builder: (_) => DetailScreen(movie: _results[i], allMovies: _results))),
            ),
          ),
        ),
      ],
    );
  }
}
