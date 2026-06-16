import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'groq_service.g.dart';

class GroqService {
  final Dio _dio;
  final String? _apiKey = dotenv.env['GROQ_API_KEY'];
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  GroqService(this._dio);

  Future<String?> polishPrompt(String body) async {
    if (_apiKey == null || _apiKey!.isEmpty) return null;

    try {
      final response = await _dio.post(
        _baseUrl,
        options: Options(headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        }),
        data: {
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "system", "content": "You are a prompt engineering expert. Refine the given AI prompt to be more effective, clearer, and professional. Return ONLY the refined prompt text."},
            {"role": "user", "content": body}
          ],
        },
      );

      if (response.statusCode == 200) {
        return response.data['choices'][0]['message']['content'] as String;
      }
    } catch (_) {}
    return null;
  }

  Future<List<String>> generateTags(String body) async {
    if (_apiKey == null || _apiKey!.isEmpty) return [];

    try {
      final response = await _dio.post(
        _baseUrl,
        options: Options(headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        }),
        data: {
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "system", "content": "Analyze the prompt and generate 3-5 relevant, trending hashtags/tags. Return ONLY the tags separated by commas, no # symbols."},
            {"role": "user", "content": body}
          ],
        },
      );

      if (response.statusCode == 200) {
        final content = response.data['choices'][0]['message']['content'] as String;
        return content.split(',').map((e) => e.trim().toLowerCase()).toList();
      }
    } catch (_) {}
    return [];
  }
}

@riverpod
GroqService groqService(GroqServiceRef ref) {
  return GroqService(Dio());
}
