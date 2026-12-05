import 'dart:convert';

import 'package:http/http.dart' as http;

import 'model.dart';

/// Where the app reads its content.
abstract interface class SylvoraRepository {
  /// Loads all the content.
  Future<SylvoraContent> load();
}

/// Content published by a static site as json files (`content/news.json`,
/// `content/events.json`, `content/home.json`): the formats of
/// [SylvoraNews.fromJson], [SylvoraEvent.fromJson] and
/// [SylvoraHome.fromJson]. On the web the site must allow the origin of the
/// app (cors).
class SylvoraRemoteRepository implements SylvoraRepository {
  /// Reads the content of the site at [base].
  SylvoraRemoteRepository({required this.base, this.client});

  /// The site, its relative urls are resolved against it.
  final Uri base;

  /// The http client, a new one per call when null.
  final http.Client? client;

  Future<Object?> _json(String name, {required String bust}) async {
    final uri = base.resolve('content/$name.json?t=$bust');
    final client = this.client;
    final response = client == null
        ? await http.get(uri)
        : await client.get(uri);
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  @override
  Future<SylvoraContent> load() async {
    // A new url each time: no stale copy from a cache.
    final bust = '${DateTime.now().millisecondsSinceEpoch}';
    final (news, events, home) = await (
      _json('news', bust: bust),
      _json('events', bust: bust),
      _json('home', bust: bust),
    ).wait;
    return SylvoraContent(
      news: [
        if (news is List)
          for (final item in news) ?SylvoraNews.fromJson(item, base: base),
      ],
      events: [
        if (events is List)
          for (final item in events) ?SylvoraEvent.fromJson(item),
      ],
      home: SylvoraHome.fromJson(home, base: base),
    );
  }
}

/// Content in memory (tests, demos).
class SylvoraMemoryRepository implements SylvoraRepository {
  /// Serves [content].
  const SylvoraMemoryRepository(this.content);

  /// The content served.
  final SylvoraContent content;

  @override
  Future<SylvoraContent> load() async => content;
}
