import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:streammatch/data/models/models.dart';
import 'package:streammatch/data/services/movie_service.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/core/widgets/movie_widgets.dart';
import 'package:streammatch/core/config/app_constants.dart';
import 'package:streammatch/features/admin/admin_form_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List<Movie> _movies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() => _loading = true);
    final movies = await MovieService.getAll();
    if (!mounted) return;
    setState(() {
      _movies = movies;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadMovies,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AdminMovieFormScreen()));
          _loadMovies();
        },
        backgroundColor: AppTheme.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Film'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : RefreshIndicator(
              color: AppTheme.accent,
              backgroundColor: AppTheme.bgCard,
              onRefresh: _loadMovies,
              child: _movies.isEmpty
                  ? const Center(
                      child: Text('Belum ada film',
                        style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _movies.length,
                      itemBuilder: (ctx, i) {
                        final m = _movies[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border, width: 0.5),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  m.posterUrl, width: 56, height: 74, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 56, height: 74, color: AppTheme.bgSurface,
                                    child: const Icon(Icons.movie_outlined,
                                      color: AppTheme.textMuted, size: 24)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.title, style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 3),
                                    Text(m.genre, style: const TextStyle(
                                      color: AppTheme.textSecondary, fontSize: 12)),
                                    const SizedBox(height: 5),
                                    Row(children: [
                                      PlatformBadge(name: m.platform,
                                        color: m.platformColor, small: true),
                                      const SizedBox(width: 8),
                                      RatingChip(rating: m.rating),
                                    ]),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_rounded,
                                      color: AppTheme.accent, size: 20),
                                    onPressed: () async {
                                      await Navigator.push(context,
                                        MaterialPageRoute(builder: (_) =>
                                          AdminMovieFormScreen(movie: m)));
                                      _loadMovies();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_rounded,
                                      color: AppTheme.error, size: 20),
                                    onPressed: () => _confirmDelete(m),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Future<void> _confirmDelete(Movie movie) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus film?',
          style: TextStyle(color: AppTheme.textPrimary)),
        content: Text('Film "${movie.title}" akan dihapus permanen.',
          style: const TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
              style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus',
              style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: AppConstants.keyToken);

    try {
      final res = await http.delete(
        Uri.parse('${AppConstants.baseUrl}/admin/movies/${movie.id}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (!mounted) return;
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Film berhasil dihapus'),
            backgroundColor: AppTheme.accentGreen,
            behavior: SnackBarBehavior.floating));
        _loadMovies();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: ${res.body}'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating));
    }
  }
}
