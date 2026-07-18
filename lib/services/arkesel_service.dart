import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Arkesel OTP integration (https://sms.arkesel.com).
/// Generate: POST /api/otp/generate — Verify: POST /api/otp/verify
/// Falls back to demo mode (any 6-digit code) when no API key is set.
class ArkeselService {
  static bool get demoMode =>
      kArkeselApiKey.isEmpty || kArkeselApiKey.contains('PASTE_YOUR');

  static Map<String, String> get _headers => {
        'api-key': kArkeselApiKey,
        'Content-Type': 'application/json',
      };

  /// Normalizes 024XXXXXXX → 23324XXXXXXX international format.
  static String normalize(String phone) {
    var p = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (p.startsWith('+')) p = p.substring(1);
    if (p.startsWith('0')) p = '233${p.substring(1)}';
    return p;
  }

  /// Sends a 6-digit OTP by SMS. Returns null on success, error text on failure.
  static Future<String?> sendOtp(String phone) async {
    if (demoMode) return null; // pretend sent
    try {
      final res = await http
          .post(
            Uri.parse('https://sms.arkesel.com/api/otp/generate'),
            headers: _headers,
            body: jsonEncode({
              'expiry': 5,
              'length': 6,
              'medium': 'sms',
              'message':
                  'Your FixIt verification code is %otp_code%. It expires in %expiry% minutes.',
              'number': normalize(phone),
              'sender_id': kArkeselSenderId,
              'type': 'numeric',
            }),
          )
          .timeout(const Duration(seconds: 30));
      final data = jsonDecode(res.body);
      if (data['code'] == '1000') return null;
      return 'SMS could not be sent (${data['message'] ?? res.statusCode}). Check your Arkesel key, sender ID and balance.';
    } catch (_) {
      return 'Could not reach the SMS service. Check your internet connection.';
    }
  }

  /// Verifies the code. Returns null on success, error text on failure.
  static Future<String?> verifyOtp(String phone, String code) async {
    if (demoMode) {
      return code.length == 6 ? null : 'Enter the full 6-digit code.';
    }
    try {
      final res = await http
          .post(
            Uri.parse('https://sms.arkesel.com/api/otp/verify'),
            headers: _headers,
            body: jsonEncode({'code': code, 'number': normalize(phone)}),
          )
          .timeout(const Duration(seconds: 30));
      final data = jsonDecode(res.body);
      if (data['code'] == '1100') return null;
      if (data['code'] == '1105') return 'This code has expired. Request a new one.';
      return 'Invalid code. Check the SMS and try again.';
    } catch (_) {
      return 'Could not reach the SMS service. Check your internet connection.';
    }
  }
}
