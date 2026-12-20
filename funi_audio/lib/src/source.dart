import 'package:tekartik_audio_waveform/audio_waveform.dart' show AudioWaveform;

/// Where the sound is: an url, or an asset of a package.
sealed class AudioSource {
  /// A sound at [url].
  const factory AudioSource.url(Uri url) = AudioUrlSource;

  /// A sound bundled with the app, or with [package].
  const factory AudioSource.asset(String name, {String? package}) =
      AudioAssetSource;
}

/// A sound at an url.
final class AudioUrlSource implements AudioSource {
  /// A sound at [url].
  const AudioUrlSource(this.url);

  /// The url of the sound.
  final Uri url;

  @override
  bool operator ==(Object other) => other is AudioUrlSource && other.url == url;

  @override
  int get hashCode => url.hashCode;

  @override
  String toString() => 'AudioSource.url($url)';
}

/// A sound bundled with the app, or with a package.
final class AudioAssetSource implements AudioSource {
  /// An asset [name], of [package] when given.
  const AudioAssetSource(this.name, {this.package});

  /// The name of the asset, as declared in the pubspec.
  final String name;

  /// The package owning the asset, null for the app's own.
  final String? package;

  /// The key of the asset in the bundle: `packages/<package>/<name>`, or
  /// the name alone.
  String get key => package == null ? name : 'packages/$package/$name';

  @override
  bool operator ==(Object other) =>
      other is AudioAssetSource &&
      other.name == name &&
      other.package == package;

  @override
  int get hashCode => Object.hash(name, package);

  @override
  String toString() => 'AudioSource.asset($key)';
}

/// A track: what the views show, what the backend plays.
class AudioTrack {
  /// A track, identified by [id].
  const AudioTrack({
    required this.id,
    required this.source,
    required this.title,
    this.artist,
    this.artworkUrl,
    this.duration,
    this.waveform,
  });

  /// The key of its one playback in the session.
  final String id;

  /// Where the sound is.
  final AudioSource source;

  /// The title shown.
  final String title;

  /// The artist shown, if any.
  final String? artist;

  /// The url of the cover, if any.
  final String? artworkUrl;

  /// The duration, known before the sound loads: shown, and the seek range.
  final Duration? duration;

  /// A preview of the sound; null draws a flat line.
  final AudioWaveform? waveform;
}

/// A sound that cannot play: a play the browser refuses, a source not found.
class AudioException implements Exception {
  /// An exception saying [message].
  AudioException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => 'AudioException: $message';
}
