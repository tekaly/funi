import 'package:flutter_test/flutter_test.dart';
import 'package:funi_audio/funi_audio_backend.dart';
import 'package:funi_audio_flutter/funi_audio_flutter.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

/// Counts the native players asked for.
class _CountingPlatform extends JustAudioPlatform {
  var inits = 0;

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async {
    inits++;
    throw StateError('No native player in this test');
  }
}

void main() {
  test('install sets the just_audio backend', () async {
    final platform = _CountingPlatform();
    JustAudioPlatform.instance = platform;
    final before = audioBackend;
    addTearDown(() => audioBackend = before);

    funiAudioFlutter.install();
    expect(audioBackend, isA<JustAudioBackend>());
    // Nothing native until a channel opens.
    await Future<void>.delayed(Duration.zero);
    expect(platform.inits, 0);
  });
}
