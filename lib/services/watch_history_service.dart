import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'movie_service.dart';

class WatchHistoryEntry {
  final String movieId;
  final DateTime watchedAt;

  WatchHistoryEntry({required this.movieId, required this.watchedAt});

  Map<String, dynamic> toJson() => {
        'movie_id': movieId,
        'watched_at': watchedAt.toIso8601String(),
      };

  factory WatchHistoryEntry.fromJson(Map<String, dynamic> json) => WatchHistoryEntry(
        movieId: json['movie_id'] ?? '',
        watchedAt: DateTime.parse(json['watched_at'] ?? DateTime.now().toIso8601String()),
      );
}

class WatchHistoryService {
  static const String _keyHistory = 'watch_history_entries';

  // Tambah ke riwayat tontonan
  static Future<bool> addToHistory(Movie movie) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_keyHistory) ?? [];
      
      // Hapus yang lama jika sudah ada (supaya taruh yang paling baru di atas)
      list.removeWhere((item) {
        try {
          final map = jsonDecode(item);
          return map['movie_id'] == movie.id;
        } catch (_) {
          return false;
        }
      });

      final entry = WatchHistoryEntry(
        movieId: movie.id,
        watchedAt: DateTime.now(),
      );

      list.add(jsonEncode(entry.toJson()));
      return await prefs.setStringList(_keyHistory, list);
    } catch (_) {
      return false;
    }
  }

  // Ambil seluruh riwayat tontonan (diurutkan dari yang paling baru)
  static Future<List<Map<String, dynamic>>> fetchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_keyHistory) ?? [];
      final entries = rawList.map((item) => WatchHistoryEntry.fromJson(jsonDecode(item))).toList();
      
      // Urutkan dari yang terbaru ke terlama
      entries.sort((a, b) => b.watchedAt.compareTo(a.watchedAt));

      final allMovies = await MovieService.getAll();
      final List<Map<String, dynamic>> results = [];

      for (var entry in entries) {
        final movie = allMovies.firstWhere(
          (m) => m.id == entry.movieId,
          orElse: () => Movie(
            id: entry.movieId,
            title: 'Film Tidak Ditemukan',
            genre: '-',
            platform: 'Unknown',
            platformColor: const Color(0xFF8E8EA0),
            rating: 0.0,
            year: 0,
            duration: '-',
            description: '-',
            posterUrl: '',
            tags: [],
          ),
        );
        
        if (movie.title != 'Film Tidak Ditemukan') {
          results.add({
            'movie': movie,
            'watched_at': entry.watchedAt,
          });
        }
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  // Cek apakah film sudah ditonton
  static Future<bool> isWatched(String movieId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_keyHistory) ?? [];
      return list.any((item) {
        try {
          final map = jsonDecode(item);
          return map['movie_id'] == movieId;
        } catch (_) {
          return false;
        }
      });
    } catch (_) {
      return false;
    }
  }

  // Hapus dari riwayat
  static Future<bool> removeFromHistory(String movieId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_keyHistory) ?? [];
      list.removeWhere((item) {
        try {
          final map = jsonDecode(item);
          return map['movie_id'] == movieId;
        } catch (_) {
          return false;
        }
      });
      return await prefs.setStringList(_keyHistory, list);
    } catch (_) {
      return false;
    }
  }

  // Hapus semua riwayat
  static Future<bool> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_keyHistory);
    } catch (_) {
      return false;
    }
  }
}
