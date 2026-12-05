/// The content of the app, as the site publishes it (`content/*.json`).
library;

/// A news article (`content/news.json`).
class SylvoraNews {
  /// Creates a news article.
  const SylvoraNews({
    required this.id,
    required this.date,
    required this.title,
    this.tag = '',
    this.summary = '',
    this.bodyHtml = '',
    this.cover,
    this.url,
  });

  /// Reads an article of `news.json`, null if invalid.
  static SylvoraNews? fromJson(Object? json, {required Uri base}) {
    if (json case {
      'id': final String id,
      'date': final String date,
      'title': final String title,
    } when title.trim().isNotEmpty) {
      final map = json as Map;
      return SylvoraNews(
        id: id,
        date: date,
        title: title,
        tag: _string(map['tag']),
        summary: _string(map['summary']),
        bodyHtml: _string(map['bodyHtml']),
        cover: _url(map['cover'], base),
        url: _url(map['url'], base),
      );
    }
    return null;
  }

  /// The id (`pub-...`).
  final String id;

  /// The day, `yyyy-mm-dd`.
  final String date;

  /// The category (`Actualité`, `Mobilisations`...).
  final String tag;

  /// The title.
  final String title;

  /// The summary shown in the list.
  final String summary;

  /// The article, in html (sanitized by the site's editor).
  final String bodyHtml;

  /// The absolute url of the cover image.
  final String? cover;

  /// The absolute url of the source.
  final String? url;
}

/// A date of the calendar (`content/events.json`).
class SylvoraEvent {
  /// Creates an event.
  const SylvoraEvent({
    required this.id,
    required this.date,
    required this.title,
    this.time = '',
    this.end = '',
    this.type = '',
    this.place = '',
    this.status = '',
  });

  /// Reads an event of `events.json`, null if invalid.
  static SylvoraEvent? fromJson(Object? json) {
    if (json case {
      'id': final String id,
      'date': final String date,
      'title': final String title,
    } when title.trim().isNotEmpty) {
      final map = json as Map;
      return SylvoraEvent(
        id: id,
        date: date,
        title: title,
        time: _string(map['time']),
        end: _string(map['end']),
        type: _string(map['type']),
        place: _string(map['place']),
        status: _string(map['status']),
      );
    }
    return null;
  }

  /// The day, `yyyy-mm-dd`.
  final String date;

  /// The id.
  final String id;

  /// The time, `hh:mm`, or empty.
  final String time;

  /// The last day, `yyyy-mm-dd`, or empty.
  final String end;

  /// The title.
  final String title;

  /// The kind (`Atelier`, `Concert`, `Rencontre`...).
  final String type;

  /// The place.
  final String place;

  /// Its status (`Confirmé`, `À confirmer`...).
  final String status;

  /// Whether the event is over on [today] (`yyyy-mm-dd`).
  bool isPast(String today) =>
      (end.isNotEmpty ? end : date).compareTo(today) < 0;
}

/// The banner of the home screen (`content/home.json`).
class SylvoraHome {
  /// Creates the home configuration.
  const SylvoraHome({this.banner, this.alt = ''});

  /// Reads `home.json`.
  factory SylvoraHome.fromJson(Object? json, {required Uri base}) {
    if (json is Map) {
      return SylvoraHome(
        banner: _url(json['banner'], base),
        alt: _string(json['alt']),
      );
    }
    return const SylvoraHome();
  }

  /// The absolute url of the banner image, if any.
  final String? banner;

  /// The description of the banner.
  final String alt;
}

/// All the content of the app.
class SylvoraContent {
  /// Creates the content.
  const SylvoraContent({
    this.news = const [],
    this.events = const [],
    this.home = const SylvoraHome(),
  });

  /// The news, the newest first.
  final List<SylvoraNews> news;

  /// The events, the soonest first.
  final List<SylvoraEvent> events;

  /// The home banner.
  final SylvoraHome home;

  /// The news, the newest first.
  List<SylvoraNews> get sortedNews =>
      [...news]..sort((a, b) => b.date.compareTo(a.date));

  /// The events to come on [today] (`yyyy-mm-dd`), the soonest first.
  List<SylvoraEvent> upcomingEvents(String today) => [
    for (final event in events)
      if (!event.isPast(today)) event,
  ]..sort((a, b) => '${a.date}T${a.time}'.compareTo('${b.date}T${b.time}'));

  /// The article of [id], if any.
  SylvoraNews? newsById(String id) {
    for (final item in news) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  /// The categories of the news, in the order of the newest.
  List<String> get newsTags => {
    for (final item in sortedNews)
      if (item.tag.isNotEmpty) item.tag,
  }.toList();
}

String _string(Object? value) => value is String ? value.trim() : '';

/// An absolute http(s) url, relative ones resolved against [base].
String? _url(Object? value, Uri base) {
  final text = _string(value);
  if (text.isEmpty) {
    return null;
  }
  final uri = Uri.tryParse(text);
  if (uri == null) {
    return null;
  }
  final resolved = base.resolveUri(uri);
  return resolved.isScheme('https') || resolved.isScheme('http')
      ? resolved.toString()
      : null;
}
