import 'dart:convert';
import 'package:flutter/services.dart';

/// Loads secrets from assets/secrets.json (root asset: secrets.json)
class SecretsService {
  static Map<String, dynamic>? _cache;

  static Future<void> _load() async {
    final raw = await rootBundle.loadString('secrets.json');
    final data = jsonDecode(raw);
    if (data is Map<String, dynamic>) {
      _cache = data;
    } else {
      throw Exception('Invalid secrets.json format');
    }
  }

  static Future<String> getGroqApiKey() async {
    if (_cache == null) {
      await _load();
    }
    final key = _cache?['GROQ_API_KEY'] as String?;
    if (key == null || key.trim().isEmpty) {
      throw Exception('GROQ_API_KEY missing in secrets.json');
    }
    return key.trim();
  }

  static Future<String> getFirecrawlApiKey() async {
    if (_cache == null) {
      await _load();
    }
    final key = _cache?['FIRECRAWL_API_KEY'] as String?;
    if (key == null || key.trim().isEmpty) {
      throw Exception('FIRECRAWL_API_KEY missing in secrets.json');
    }
    return key.trim();
  }
}
