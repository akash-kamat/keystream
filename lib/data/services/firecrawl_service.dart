import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/utils/logger.dart';
import 'secrets_service.dart';

class FirecrawlService {
  static const String _baseUrl = 'https://api.firecrawl.dev/v2/scrape';

  Future<String> scrapeToCleanText(
    String url, {
    bool onlyMainContent = true,
    int maxAgeMs = 172800000,
  }) async {
    final apiKey = await SecretsService.getFirecrawlApiKey();

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'url': url,
        'onlyMainContent': onlyMainContent,
        'maxAge': maxAgeMs,
        'formats': ['markdown'],
      }),
    );

    if (response.statusCode != 200) {
      Logger.error(
        'Firecrawl error ${response.statusCode}: ${response.body}',
        'FirecrawlService',
      );
      throw Exception('Firecrawl request failed');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final markdown = data['data']?['markdown'] as String?;
    if (markdown == null || markdown.trim().isEmpty) {
      throw Exception('Firecrawl returned empty content');
    }

    return _cleanMarkdown(markdown);
  }

  String _cleanMarkdown(String markdown) {
    var text = markdown;

    // Remove images
    text = text.replaceAll(RegExp(r'!\[[^\]]*\]\([^\)]*\)'), '');

    // Convert links to text
    text = text.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\(([^\)]+)\)'),
      (m) => m.group(1) ?? '',
    );

    // Drop navigation-like lines (short link lists, menus)
    final lines = text.split('\n');
    final cleaned = <String>[];
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        cleaned.add('');
        continue;
      }
      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        // Remove list items that are just short nav labels
        final content = trimmed.replaceFirst(RegExp(r'^[-*]\s+'), '');
        if (_looksLikeNavItem(content)) continue;
      }
      if (_looksLikeNavItem(trimmed)) continue;
      cleaned.add(trimmed);
    }

    text = cleaned.join('\n');

    // Remove repeated headers and excessive whitespace
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');

    return text.trim();
  }

  bool _looksLikeNavItem(String line) {
    final lower = line.toLowerCase();
    if (lower.length <= 3) return true;
    if (lower.contains('subscribe') ||
        lower.contains('privacy') ||
        lower.contains('terms') ||
        lower.contains('donate') ||
        lower.contains('contact') ||
        lower.contains('share') ||
        lower.contains('follow') ||
        lower.contains('watch') ||
        lower.contains('sign in') ||
        lower.contains('sign up') ||
        lower.contains('newsletter') ||
        lower.contains('menu') ||
        lower.contains('skip to content')) {
      return true;
    }
    // Drop lines that are mostly URLs or social handles
    final urlLike = RegExp(r'https?:\/\/');
    if (urlLike.hasMatch(line)) return true;
    return false;
  }
}
