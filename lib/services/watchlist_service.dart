import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../services/movie_service.dart';

class WatchlistService {
  static const _storage = FlutterSecureStorage();
  static final List<Movie> _cache = [];
  static bool _loaded = false;

  static Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Ambil semua watchlist dari database
  static Future<List<Movie>> fetchAll() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/watchlist'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        _cache.clear();
        _cache.addAll(data.map((j) => MovieService.fromJson(j)).toList());
        _loaded = true;
        return List.unmodifiable(_cache);
      }
      return [];
    } catch (e) {
      return List.unmodifiable(_cache);
    }
  }

  // Tambah ke watchlist
  static Future<bool> add(Movie movie) async {
    try {
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/watchlist'),
        headers: await _headers(),
        body: jsonEncode({'movie_id': int.parse(movie.id)}),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        if (!_cache.any((m) => m.id == movie.id)) {
          _cache.add(movie);
        }
        return true;
      }
      return false;
    } catch (e) {
      // Fallback ke cache lokal
      if (!_cache.any((m) => m.id == movie.id)) {
        _cache.add(movie);
      }
      return false;
    }
  }

  // Hapus dari watchlist
  static Future<bool> remove(String movieId) async {
    try {
      final res = await http.delete(
        Uri.parse('${AppConstants.baseUrl}/watchlist/$movieId'),
        headers: await _headers(),
      );
      _cache.removeWhere((m) => m.id == movieId);
      return res.statusCode == 200;
    } catch (e) {
      _cache.removeWhere((m) => m.id == movieId);
      return false;
    }
  }

  // Cek apakah film ada di watchlist
  static bool isBookmarked(String movieId) {
    return _cache.any((m) => m.id == movieId);
  }

  // Cek dari API
  static Future<bool> checkFromApi(String movieId) async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/watchlist/check/$movieId'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['is_bookmarked'] == true;
      }
      return false;
    } catch (e) {
      return isBookmarked(movieId);
    }
  }

  static List<Movie> get all => List.unmodifiable(_cache);
  static bool get isLoaded => _loaded;

  // Reset cache (saat logout)
  static void clear() {
    _cache.clear();
    _loaded = false;
  }
}