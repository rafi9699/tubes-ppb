import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class EpisodeProgress {
  final String movieId;
  final int currentEpisode;
  final int totalEpisodes;
  final bool isCompleted;
  final DateTime? lastWatchedAt;

  EpisodeProgress({
    required this.movieId,
    required this.currentEpisode,
    required this.totalEpisodes,
    required this.isCompleted,
    this.lastWatchedAt,
  });

  factory EpisodeProgress.fromJson(Map<String, dynamic> j) => EpisodeProgress(
    movieId:        j['movie_id'].toString(),
    currentEpisode: j['current_episode'] ?? 1,
    totalEpisodes:  j['total_episodes'] ?? 1,
    isCompleted:    j['is_completed'] == true || j['is_completed'] == 1,
    lastWatchedAt:  j['last_watched_at'] != null
        ? DateTime.tryParse(j['last_watched_at'].toString())
        : null,
  );

  double get progressPercent =>
      totalEpisodes > 0 ? (currentEpisode / totalEpisodes).clamp(0.0, 1.0) : 0;
}

class ProgressService {
  static const _storage = FlutterSecureStorage();
  static final Map<String, EpisodeProgress> _cache = {};

  static Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Ambil semua progress dari server
  static Future<void> fetchAll() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/progress'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        _cache.clear();
        for (final item in data) {
          final p = EpisodeProgress.fromJson(item);
          _cache[p.movieId] = p;
        }
      }
    } catch (_) {}
  }

  // Update / buat progress baru
  static Future<void> updateProgress({
    required String movieId,
    required int currentEpisode,
    int totalEpisodes = 1,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/progress/$movieId'),
        headers: await _headers(),
        body: jsonEncode({
          'current_episode': currentEpisode,
          'total_episodes': totalEpisodes,
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        _cache[movieId] = EpisodeProgress.fromJson(jsonDecode(res.body));
      }
    } catch (_) {}
  }

  // Hapus progress
  static Future<void> removeProgress(String movieId) async {
    try {
      await http.delete(
        Uri.parse('${AppConstants.baseUrl}/progress/$movieId'),
        headers: await _headers(),
      );
      _cache.remove(movieId);
    } catch (_) {}
  }

  static EpisodeProgress? getProgress(String movieId) => _cache[movieId];
  static List<EpisodeProgress> get allProgress => _cache.values.toList()
    ..sort((a, b) => (b.lastWatchedAt ?? DateTime(0))
        .compareTo(a.lastWatchedAt ?? DateTime(0)));
  static void clear() => _cache.clear();
}
