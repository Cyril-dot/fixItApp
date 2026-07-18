import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Arkesel SMS OTP (https://sms.arkesel.com).
///
/// Uses the plain Send-SMS endpoint (billed from your SMS credit balance)
/// instead of the OTP API (which bills the Main balance). The 6-digit code
/// is generated in-app, sent by SMS, and verified locally with a 5-minute
/// expiry. Falls back to demo mode (any 6-digit code) when no key is set.
class ArkeselService {
  static bool get demoMode =>
      kSmsProxyUrl.isEmpty &&
      (kArkeselApiKey.isEmpty || kArkeselApiKey.contains('PASTE_YOUR'));

  static String? _activeCode;
  static String? _activePhone;
  static DateTime? _expiresAt;

  /// Normalizes 0536064739 → 233536064739 international format.
  static String normalize(String phone) {
    var p = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (p.startsWith('+')) p = p.substring(1);
    if (p.startsWith('0')) p = '233${p.substring(1)}';
    return p;
  }

  /// Generates and sends a 6-digit OTP by SMS.
  /// Returns null on success, error text on failure.
  static Future<String?> sendOtp(String phone) async {
    if (demoMode) return null; // pretend sent; any 6 digits verify
    final code = (100000 + Random.secure().nextInt(900000)).toString();
    final message =
        'Your FixIt verification code is $code. It expires in 5 minutes. '
        'Do not share this code with anyone.';
    try {
      // Web browsers block sms.arkesel.com directly (CORS), so when a proxy
      // URL is configured we send through it; the proxy adds CORS headers and
      // holds the API key server-side. Direct calls still work on Android/iOS.
      final Uri uri;
      if (kSmsProxyUrl.isNotEmpty) {
        final base = Uri.parse(kSmsProxyUrl);
        uri = base.replace(queryParameters: {
          'to': normalize(phone),
          'sms': message,
        });
      } else {
        uri = Uri.https('sms.arkesel.com', '/sms/api', {
          'action': 'send-sms',
          'api_key': kArkeselApiKey,
          'to': normalize(phone),
          'from': kArkeselSenderId,
          'sms': message,
        });
      }
      final res = await http.get(uri).timeout(const Duration(seconds: 30));
      final data = jsonDecode(res.body);
      final ok = (data['code']?.toString().toLowerCase() == 'ok');
      if (ok) {
        _activeCode = code;
        _activePhone = normalize(phone);
        _expiresAt = DateTime.now().add(const Duration(minutes: 5));
        return null;
      }
      return 'SMS could not be sent (${data['message'] ?? res.statusCode}). '
          'Check your Arkesel sender ID and SMS balance.';
    } catch (_) {
      return 'Could not reach the SMS service. Check your internet connection.';
    }
  }

  /// Verifies the code locally. Returns null on success, error text on failure.
  static Future<String?> verifyOtp(String phone, String code) async {
    if (demoMode) {
      return code.length == 6 ? null : 'Enter the full 6-digit code.';
    }
    if (_activeCode == null || _activePhone != normalize(phone)) {
      return 'No code was sent to this number. Tap "Resend code".';
    }
    if (_expiresAt != null && DateTime.now().isAfter(_expiresAt!)) {
      return 'This code has expired. Request a new one.';
    }
    if (code.trim() != _activeCode) {
      return 'Invalid code. Check the SMS and try again.';
    }
    _activeCode = null; // single use
    return null;
  }
}
