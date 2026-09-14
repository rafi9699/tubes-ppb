class AppConstants {
  static const bool isProduction = bool.fromEnvironment(
    'IS_PRODUCTION',
    defaultValue: false,
  );
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: isProduction
        ? 'https://domain-kamu.com/api'
        : 'http://IP_LAPTOP_KAMU:8000/api',
  );

  static const String midtransClientKey = String.fromEnvironment(
    'MIDTRANS_CLIENT_KEY',
    defaultValue: 'Mid-client-xxxx-isi-dari-dashboard-midtrans',
  );
  static const String midtransSnapUrl =
      'https://app.sandbox.midtrans.com/snap/v1/transactions';

  static const int premiumPriceIDR = 15000;

  static const String keyToken     = 'auth_token';
  static const String keyUserId    = 'user_id';
  static const String keyUserName  = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyIsPremium = 'is_premium';
  static const String keyIsAdmin   = 'is_admin';
  static const String keyAvatarUrl = 'avatar_url';
}
