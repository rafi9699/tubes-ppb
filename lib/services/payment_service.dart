import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class PaymentService {
  static const _storage = FlutterSecureStorage();

  /// Minta Snap Token dari Laravel backend (bukan langsung ke Midtrans
  /// karena server key tidak boleh ada di client)
  static Future<Map<String, dynamic>> createSnapToken() async {
    try {
      final token  = await _storage.read(key: AppConstants.keyToken);
      final userId = await _storage.read(key: AppConstants.keyUserId);
      final name   = await _storage.read(key: AppConstants.keyUserName);
      final email  = await _storage.read(key: AppConstants.keyUserEmail);

      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/payment/snap-token'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'user_id': userId,
          'name': name,
          'email': email,
          'amount': AppConstants.premiumPriceIDR,
          'order_id': 'SM-PREMIUM-$userId-${DateTime.now().millisecondsSinceEpoch}',
          'item_name': 'StreamMatch Premium',
        }),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        return {'success': true, 'snap_token': data['snap_token'], 'redirect_url': data['redirect_url']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal membuat transaksi'};
    } catch (e) {
      return {'success': false, 'message': 'Koneksi ke server gagal'};
    }
  }

  /// Verifikasi status pembayaran & update premium di backend
  static Future<Map<String, dynamic>> verifyPayment(String orderId) async {
    try {
      final token = await _storage.read(key: AppConstants.keyToken);
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/payment/verify'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'order_id': orderId}),
      );

      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['is_premium'] == true) {
        await _storage.write(key: AppConstants.keyIsPremium, value: 'true');
        return {'success': true};
      }
      return {'success': false, 'message': data['message'] ?? 'Pembayaran belum selesai'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal verifikasi'};
    }
  }
}
