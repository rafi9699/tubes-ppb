class AppConstants {
  // ── Laravel Backend ────────────────────────────────────────────────────
  // Ganti sesuai kondisi:
  //   Emulator Android  → http://10.0.2.2:8000/api
  //   Device fisik      → http://IP_WIFI_LAPTOP:8000/api
  //   Production        → https://domain-kamu.com/api
  static const bool isProduction = false;
  static const String baseUrl = isProduction
      ? 'https://api.streammatch.com/api'
      : 'http://192.168.1.10:8000/api';

  // ── Midtrans Sandbox ───────────────────────────────────────────────────
  static const String midtransClientKey = 'Mid-client-DVruCcGVHP4p-U35';
  static const String midtransSnapUrl =
      'https://app.sandbox.midtrans.com/snap/v1/transactions';

  // ── Premium ────────────────────────────────────────────────────────────
  static const int premiumPriceIDR = 15000;

  // ── Storage keys ───────────────────────────────────────────────────────
  static const String keyToken     = 'auth_token';
  static const String keyUserId    = 'user_id';
  static const String keyUserName  = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyIsPremium = 'is_premium';
  static const String keyIsAdmin   = 'is_admin';
  static const String keyAvatarUrl = 'avatar_url'; // ← tambahan
}
