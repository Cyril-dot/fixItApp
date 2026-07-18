import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

/// Calls the NVIDIA NIM chat completions API directly from the app.
/// Uses the key baked into the project above; a key saved in Settings
/// overrides it if present.
class AiService {
  static const _url = 'https://integrate.api.nvidia.com/v1/chat/completions';
  static const _model = 'minimaxai/minimax-m3';

  static const systemPrompt =
      'You are FixIt Assistant, the in-app helper for FixIt — a Ghanaian managed '
      'local-labor marketplace with escrow-protected payments, verified workers '
      '(Ghana Card ID scan), evidence-based dispute resolution, and secure in-app chat. '
      'Help users write good job posts, understand how escrow and disputes work, '
      'estimate fair budgets in Ghana cedis (GHS), and stay safe. Be warm, concise, '
      'and practical. Never advise off-platform payments or sharing personal contacts.';

  final String apiKey;
  AiService(String key)
      : apiKey = key.trim().isNotEmpty ? key.trim() : kDefaultNvidiaApiKey;

  bool get _keyMissing =>
      apiKey.isEmpty || apiKey.contains('PASTE_YOUR_KEY_HERE');

  Future<String> chat(List<Map<String, String>> history) async {
    if (_keyMissing) {
      return 'No API key found. Open lib/services/ai_service.dart and paste your NVIDIA key into kDefaultNvidiaApiKey, or set one in Profile → NVIDIA API key.';
    }
    try {
      final response = await http
          .post(
            Uri.parse(_url),
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                ...history,
              ],
              'temperature': 1,
              'top_p': 0.95,
              'max_tokens': 8192,
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        return 'The assistant could not respond (HTTP ${response.statusCode}). '
            'Check that your API key is valid in Settings.';
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['choices']?[0]?['message']?['content'];
      return (content is String && content.trim().isNotEmpty)
          ? content.trim()
          : 'The assistant returned an empty reply. Try again.';
    } catch (e) {
      return 'Could not reach the assistant. Check your internet connection and try again.';
    }
  }
}
