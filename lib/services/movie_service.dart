import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';
import '../utils/constants.dart';

class MovieService {
  static const _storage = FlutterSecureStorage();

  static Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Color _parseColor(String hex) {
    return Color(int.parse(hex.replaceAll('#', '0xFF')));
  }

  // ── Fix poster URL — support relative path & full URL ──────────────────
  static String _buildPosterUrl(String raw) {
    if (raw.startsWith('http')) return raw; // sudah full URL (Unsplash dll)
    // relative path → gabungkan dengan base server
    final server = AppConstants.baseUrl.replaceAll('/api', '');
    return '$server/$raw';
  }

  static Movie fromJson(Map<String, dynamic> j) {
    return Movie(
      id:            j['id'].toString(),
      title:         j['title'],
      genre:         j['genre'],
      platform:      j['platform'],
      platformColor: _parseColor(j['platform_color']),
      rating:        (j['rating'] as num).toDouble(),
      year:          j['year'],
      duration:      j['duration'],
      description:   j['description'],
      posterUrl:     _buildPosterUrl(j['poster_url']),
      tags:          List<String>.from(
        j['tags'] is String ? jsonDecode(j['tags']) : j['tags'],
      ),
      isBookmarked: false,
    );
  }

  static Future<List<Movie>> getAll() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/movies'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => fromJson(j)).toList();
      }
      return [];
    } catch (e) { return []; }
  }

  static Future<List<Movie>> getTrending() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/movies/trending'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => fromJson(j)).toList();
      }
      return [];
    } catch (e) { return []; }
  }

  static Future<List<Movie>> getByMood(String mood) async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/movies/mood/$mood'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => fromJson(j)).toList();
      }
      return [];
    } catch (e) { return []; }
  }
}
