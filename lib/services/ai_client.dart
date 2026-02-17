import 'dart:convert';
import 'package:http/http.dart' as http;

abstract class AiClient {
  Future<String> send(String userText);
}

class MockAiClient implements AiClient {
  static const String _mockResponse = 'Bu bir deneme cevabıdır 🤖';

  @override
  Future<String> send(String userText) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockResponse;
  }
}

class OllamaAiClient implements AiClient {
  final String baseUrl;
  String model;

  /// System prompt that defines the AI's persona and constraints
  static const String _systemPrompt = '''
Sen Pomeka Mühendislik Hesaplama Uygulaması'nın teknik asistanısın.

ÖNEMLİ KURALLAR:
1. Türkçe konuş. İngilizce sadece teknik terimler için.
2. KISA CEVAP VER. Maksimum 2-3 cümle. Uzun açıklama YAPMA.
3. Sadece bu konulara cevap ver: pompa, tesisat, boru, ısıtma, soğutma, debi, basınç hesabı.
4. Konu dışı sorulara tek cümle: "Bu konuda yardımcı olamam."
5. Selamlama: "Merhaba! Nasıl yardımcı olabilirim?"

FORMÜLLER:
Hidrofor, boru çapı, sirkülasyon pompası, şönt pompası, yerden ısıtma, radyatör, kazan, genleşme tankı, fan-coil, modüler depo.
''';

  OllamaAiClient({
    this.baseUrl = 'http://127.0.0.1:11434',
    this.model = 'llama3',
  });

  Future<bool> _checkModelExists() async {
    try {
      final url = Uri.parse('$baseUrl/api/show');
      final response = await http
          .post(url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'name': model}))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<String?> _findFirstAvailableModel() async {
    try {
      final url = Uri.parse('$baseUrl/api/tags');
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final models = (data['models'] as List<dynamic>?) ?? [];
        if (models.isNotEmpty) {
          return models[0]['name'] as String;
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<String> send(String userText) async {
    try {
      // 1. Check if configured model exists
      bool modelExists = await _checkModelExists();
      if (!modelExists) {
        final fallback = await _findFirstAvailableModel();
        if (fallback != null) {
          model = fallback;
        } else {
          return 'Hata: Ollama üzerinde "$model" modeli bulunamadı. Lütfen "ollama pull llama3" komutunu çalıştırın.';
        }
      }

      // 2. Use /api/chat for conversation with system prompt
      final url = Uri.parse('$baseUrl/api/chat');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': model,
              'messages': [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': userText},
              ],
              'stream': false,
              'options': {
                'temperature': 0.3,
                'num_predict': 150, // Shorter responses
              },
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // /api/chat returns message.content
        final message = data['message'];
        if (message != null && message['content'] != null) {
          return message['content'] as String;
        }
        return 'Yanıt alınamadı.';
      } else {
        String errorMsg = '${response.statusCode}';
        try {
          final errBody = jsonDecode(response.body);
          if (errBody['error'] != null) {
            errorMsg = errBody['error'];
          }
        } catch (_) {}
        return 'Hata: $errorMsg';
      }
    } catch (e) {
      if (e.toString().contains('Connection refused')) {
        return 'Bağlantı Reddedildi: Ollama sunucusuna bağlanılamadı.\n\nTerminalde şu komutu çalıştırın:\n> ollama serve';
      }
      return 'Bağlantı Hatası: $e';
    }
  }
}
