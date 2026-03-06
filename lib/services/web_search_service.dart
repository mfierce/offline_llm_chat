import 'package:duckduckgo_search/duckduckgo_search.dart';
import 'package:flutter/foundation.dart';

class WebSearchResult {
  final String title;
  final String url;
  final String snippet;

  const WebSearchResult({
    required this.title,
    required this.url,
    required this.snippet,
  });
}

class WebSearchService {
  static const int _maxResults = 5;

  /// Detect if user prompt is asking for web search
  static bool needsWebSearch(String prompt) {
    final lower = prompt.toLowerCase();
    const triggers = [
      'search', 'look up', 'find', 'what is', 'who is', 'when did',
      'latest', 'recent', 'news', 'current', 'today', 'price',
      'weather', 'how much', 'where is', 'tell me about',
    ];
    return triggers.any((t) => lower.contains(t));
  }

  /// Perform a DuckDuckGo text search — no API key needed
  static Future<List<WebSearchResult>> search(String query) async {
    try {
      final searchInstance = DuckDuckGoSearch();
      final rawResults = await searchInstance.text(query);
      return rawResults
          .take(_maxResults)
          .map((r) => WebSearchResult(
                title: r.title,
                url: r.link,
                snippet: r.body,
              ))
          .toList();
    } catch (e) {
      debugPrint('Web search error: $e');
      return [];
    }
  }

  /// Quick answer (instant answer / knowledge panel)
  static Future<String?> quickAnswer(String query) async {
    try {
      final searchInstance = DuckDuckGoSearch();
      final answer = await searchInstance.answers(query);
      final abstract = answer.answerAbstract;
      if (abstract != null && abstract.isNotEmpty) return abstract;
    } catch (e) {
      debugPrint('Quick answer error: $e');
    }
    return null;
  }

  /// Build a context block from search results to inject into the LLM prompt
  static String formatResultsForPrompt(
      List<WebSearchResult> results, String query) {
    if (results.isEmpty) return '';
    final buffer = StringBuffer();
    buffer.writeln('[Web Search Results for: "$query"]');
    for (int i = 0; i < results.length; i++) {
      buffer.writeln('${i + 1}. ${results[i].title}');
      buffer.writeln('   ${results[i].snippet}');
      buffer.writeln('   Source: ${results[i].url}');
    }
    buffer.writeln('[/Web Search Results]');
    buffer.writeln(
        'Use the above search results to answer the user\'s question accurately. '
        'Cite sources when relevant.');
    return buffer.toString();
  }
}
