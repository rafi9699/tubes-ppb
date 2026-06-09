import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../services/watchlist_service.dart';

class AuthService {
  static final _auth   = FirebaseAuth.instance;
  static final _google = GoogleSignIn();
  static const _storage = FlutterSecureStorage();

  // ── Register ──────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user!.updateDisplayName(name);
      final idToken = await cred.user!.getIdToken();

      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'firebase_uid': cred.user!.uid,
          'firebase_token': idToken,
        }),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 201) {
        await _saveSession(data);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': data['message'] ?? 'Registrasi gagal'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseError(e.code)};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi ke server gagal. Cek URL backend.'};
    }
  }

  // ── Login email/password ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final idToken = await cred.user!.getIdToken();

      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'firebase_token': idToken}),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        await _saveSession(data);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': data['message'] ?? 'Login gagal'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseError(e.code)};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi ke server gagal.'};
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> loginWithGoogle() async {
    try {
      final googleUser = await _google.signIn();
      if (googleUser == null) return {'success': false, 'message': 'Dibatalkan'};

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await _auth.signInWithCredential(credential);
      final idToken = await cred.user!.getIdToken();

      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/auth/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': cred.user!.displayName,
          'email': cred.user!.email,
          'firebase_uid': cred.user!.uid,
          'firebase_token': idToken,
          'avatar': cred.user!.photoURL,
        }),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) {
        await _saveSession(data);
        return {'success': true, 'data': data};
      }
      return {'success': false, 'message': data['message'] ?? 'Google login gagal'};
    } catch (e) {
      return {'success': false, 'message': 'Google Sign-In gagal: $e'};
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    if (token != null) {
      await http.post(
        Uri.parse('${AppConstants.baseUrl}/auth/logout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
    }
    await _auth.signOut();
    await _google.signOut();
    WatchlistService.clear(); // clear watchlist cache saat logout
    await _storage.deleteAll();
  }

  // ── Save session ──────────────────────────────────────────────────────────
  static Future<void> _saveSession(Map data) async {
    await _storage.write(key: AppConstants.keyToken,     value: data['token'] ?? '');
    await _storage.write(key: AppConstants.keyUserId,    value: data['user']?['id']?.toString() ?? '');
    await _storage.write(key: AppConstants.keyUserName,  value: data['user']?['name'] ?? '');
    await _storage.write(key: AppConstants.keyUserEmail, value: data['user']?['email'] ?? '');
    await _storage.write(key: AppConstants.keyIsPremium, value: (data['user']?['is_premium'] ?? false).toString());
    await _storage.write(key: AppConstants.keyIsAdmin,   value: (data['user']?['is_admin'] ?? false).toString());
  }

  // ── Getters ───────────────────────────────────────────────────────────────
  static Future<String?> getToken()    => _storage.read(key: AppConstants.keyToken);
  static Future<String?> getUserName() => _storage.read(key: AppConstants.keyUserName);

  static Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: AppConstants.keyToken);
    return token != null && token.isNotEmpty;
  }

  static Future<bool> isPremium() async {
    final val = await _storage.read(key: AppConstants.keyIsPremium);
    return val == 'true';
  }

  static Future<bool> isAdmin() async {
    final val = await _storage.read(key: AppConstants.keyIsAdmin);
    return val == 'true';
  }

  // ── Firebase error messages ───────────────────────────────────────────────
  static String _firebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':  return 'Email sudah terdaftar';
      case 'invalid-email':         return 'Format email tidak valid';
      case 'weak-password':         return 'Password minimal 6 karakter';
      case 'user-not-found':        return 'Akun tidak ditemukan';
      case 'wrong-password':        return 'Password salah';
      case 'too-many-requests':     return 'Terlalu banyak percobaan. Coba lagi nanti';
      default:                      return 'Autentikasi gagal: $code';
    }
  }
}