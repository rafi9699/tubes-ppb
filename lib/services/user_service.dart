import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class UserService {
  static const _storage = FlutterSecureStorage();

  static Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Update nama user
  static Future<Map<String, dynamic>> updateName(String name) async {
    try {
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/user/update-name'),
        headers: await _headers(),
        body: jsonEncode({'name': name}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        // Update nama di storage
        await _storage.write(key: AppConstants.keyUserName, value: name);
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal update nama'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal'};
    }
  }

  // Upload avatar
  static Future<Map<String, dynamic>> updateAvatar(File imageFile) async {
    try {
      final token = await _storage.read(key: AppConstants.keyToken);
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/user/update-avatar'),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('avatar', imageFile.path),
      );

      final streamed = await request.send();
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        // Simpan avatar_url ke storage
        final server = AppConstants.baseUrl.replaceAll('/api', '');
        final avatarUrl = '$server/${data['avatar_url']}';
        await _storage.write(key: AppConstants.keyAvatarUrl, value: avatarUrl);
        return {'success': true, 'avatar_url': avatarUrl};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal upload avatar'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal'};
    }
  }

  // Hapus akun
  static Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final res = await http.delete(
        Uri.parse('${AppConstants.baseUrl}/user/delete-account'),
        headers: await _headers(),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        await _storage.deleteAll();
        return {'success': true};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal hapus akun'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi gagal'};
    }
  }

  static Future<String?> getAvatarUrl() =>
      _storage.read(key: AppConstants.keyAvatarUrl);
}
