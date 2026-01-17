import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/utils/logger.dart';
import 'secrets_service.dart';

/// Service for summarizing text using Groq's LLaMA model
class SummaryService {
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.1-8b-instant';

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

  /// Summarize large text by chunking and processing sequentially
  Future<String> summarizeLargeText(
    String text, {
    Function(double progress)? onProgress,
  }) async {
    if (text.trim().isEmpty) return text;

    // Use smaller chunk size to stay well within token limits (approx 4000 tokens ~ 16k chars)
    // Using 12000 to be safe and leave room for system prompt
    const int chunkSize = 12000;

    if (text.length <= chunkSize) {
      onProgress?.call(0.5);
      final result = await summarize(text);
      onProgress?.call(1.0);
      return result;
    }

    final chunks = <String>[];
    for (int i = 0; i < text.length; i += chunkSize) {
      int end = i + chunkSize;
      if (end > text.length) end = text.length;
      chunks.add(text.substring(i, end));
    }

    final buffer = StringBuffer();
    for (int i = 0; i < chunks.length; i++) {
      final chunk = chunks[i];
      // Delay to avoid rate limits (2 second per chunk)
      if (i > 0) {
        await Future.delayed(const Duration(seconds: 2));
      }

      Logger.debug(
        'Processing chunk ${i + 1}/${chunks.length}...',
        'SummaryService',
      );
      final summary = await _summarizeWithRetry(chunk);
      buffer.writeln(summary);
      buffer.writeln(); // Spacing

      onProgress?.call((i + 1) / chunks.length);
    }

    return buffer.toString().trim();
  }

  /// Wrapper for summarize with retry logic for rate limits
  Future<String> _summarizeWithRetry(String text, {int retries = 3}) async {
    for (int i = 0; i < retries; i++) {
      try {
        final result = await summarize(text);
        // If result is same as text (error fallback) and we suspect rate limit
        // Wait, the inner summarize currently catches errors and returns text.
        // We should check if we can detect the 429 inside summarize.
        // Refactoring summarize to throw or return explicit error would be better,
        // but to minimize changes, let's rely on internal retry in summarize or modify summarize to handle 429.
        return result;
      } catch (e) {
        if (i == retries - 1) rethrow;
        await Future.delayed(Duration(seconds: (i + 1) * 2));
      }
    }
    return text;
  }

  /// Summarize the given text using Groq LLM
  Future<String> summarize(String text) async {
    if (text.trim().isEmpty) return text;
    if (text.split(RegExp(r'\s+')).length < 50) return text;

    int attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      try {
        final apiKey = await SecretsService.getGroqApiKey();
        final response = await http.post(
          Uri.parse(_baseUrl),
          headers: {
            'Authorization': 'Bearer $apiKey',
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

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final content =
              data['choices']?[0]?['message']?['content'] as String?;
          if (content != null && content.trim().isNotEmpty) {
            Logger.success(
              'Summarized chunk (${content.split(RegExp(r'\s+')).length} words)',
              'SummaryService',
            );
            return content.trim();
          }
          return text;
        } else if (response.statusCode == 429) {
          // Rate limit - wait and retry
          attempts++;
          if (attempts < maxAttempts) {
            final waitSeconds = (attempts * 2) + 1;
            Logger.warning(
              'Rate limit (429) hit. Waiting $waitSeconds seconds...',
              'SummaryService',
            );
            await Future.delayed(Duration(seconds: waitSeconds));
            continue; // Retry
          } else {
            Logger.error(
              'Summarization failed: 429 (Max retries reached)',
              'SummaryService',
            );
            return text;
          }
        } else {
          Logger.error(
            'Summarization failed: ${response.statusCode}',
            'SummaryService',
          );
          return text;
        }
      } catch (e) {
        Logger.error('Summarization error: $e', 'SummaryService');
        return text;
      }
    }
    return text;
  }
}
