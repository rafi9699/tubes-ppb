import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class AnalyticsService {
  static const _storage = FlutterSecureStorage();

  static Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Kirim mood yang dipilih user ke server
  static Future<void> recordMood(String mood, {String? duration}) async {
    try {
      await http.post(
        Uri.parse('${AppConstants.baseUrl}/analytics/mood'),
        headers: await _headers(),
        body: jsonEncode({
          'mood': mood,
          'duration_preference': duration,
        }),
      );
    } catch (_) {}
  }

  // Ambil riwayat mood user
  static Future<List<Map<String, dynamic>>> getMoodHistory() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/analytics/mood-history'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (e) { return []; }
  }

  // B2B: ambil statistik platform (admin only)
  static Future<Map<String, dynamic>?> getPlatformStats() async {
    try {
      final res = await http.get(
        Uri.parse('${AppConstants.baseUrl}/analytics/platform-stats'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
      return null;
    } catch (e) { return null; }
  }
}
