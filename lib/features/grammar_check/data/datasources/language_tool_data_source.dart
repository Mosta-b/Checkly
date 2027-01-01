import 'dart:convert';
import 'dart:io';

import 'package:checkly/features/grammar_check/domain/entities/grammar_issue.dart';

/// Free public LanguageTool API: needs internet, sends the text to their
/// servers. Only call it when the user asks.
class LanguageToolDataSource {
  static final _url = Uri.parse('https://api.languagetool.org/v2/check');

  Future<List<GrammarIssue>> check(String text) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.postUrl(_url);
      request.headers.contentType =
          ContentType('application', 'x-www-form-urlencoded', charset: 'utf-8');
      request.write(Uri(queryParameters: {'language': 'fr', 'text': text}).query);
      final response = await request.close().timeout(const Duration(seconds: 15));
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final matches = (jsonDecode(body) as Map<String, dynamic>)['matches'] as List;
      return [
        for (final m in matches)
          GrammarIssue(
            offset: m['offset'] as int,
            length: m['length'] as int,
            message: m['message'] as String,
            replacements: [
              for (final r in (m['replacements'] as List).take(3)) r['value'] as String,
            ],
          ),
      ];
    } finally {
      client.close(force: true);
    }
  }
}
