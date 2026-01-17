import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for summarizing text using Groq's LLaMA model
class SummaryService {
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.1-8b-instant';

  // Your Groq API key
  static const String _apiKey =
      'REDACTED_API_KEY';

  static const String _systemPrompt = '''
You are a professional summarization assistant.
Your task is to summarize the user's text into a clear, detailed, and structured summary that preserves the original meaning and flow.
Rules:
Keep the summary moderately long (detailed, not short).
Preserve the order of ideas from the original text.
Include all major points, key terms, entities,names,peoples,places and important numbers/dates if present.
Do not add new facts, opinions, or assumptions.
Use simple, direct language with good readability.
Avoid filler phrases and repetition.
Write in short paragraphs (not bullet points unless the user asks).
Keep the tone neutral and informative.
Output requirements:
Return only the summary text.
Do not include headings, titles, quotes, markdown, or extra commentary.
''';

  /// Summarize the given text using Groq LLM
  /// Returns the summarized text, or original text if summarization fails
  Future<String> summarize(String text) async {
    if (text.trim().isEmpty) return text;

    // Skip summarization for very short texts
    if (text.split(RegExp(r'\s+')).length < 50) {
      return text;
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {'role': 'system', 'content': _systemPrompt},
            {'role': 'user', 'content': text},
          ],
          'temperature': 0.3,
          'max_tokens': 2048,
        }),
      );

      if (response.statusCode != 200) {
        print('Summarization failed: ${response.statusCode}');
        return text; // Return original on error
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['choices']?[0]?['message']?['content'] as String?;

      if (content != null && content.trim().isNotEmpty) {
        print(
          '=== SUMMARIZED (${content.split(RegExp(r'\\s+')).length} words) ===',
        );
        return content.trim();
      }

      return text;
    } catch (e) {
      print('Summarization error: $e');
      return text; // Return original on error
    }
  }
}
