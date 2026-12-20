import 'package:funi_audio/funi_audio.dart';

import 'waveforms.g.dart';

AudioTrack _track(String id, String title) => AudioTrack(
  id: id,
  source: AudioSource.asset('audio/$id.mp3', package: 'playlr_asset_example'),
  title: title,
  waveform: AudioWaveform.fromJsonText(demoWaveformJson[id]!),
);

/// The four sounds of the demo, their previews parsed once from the JSON
/// of `waveforms.g.dart`.
final List<AudioTrack> demoTracks = List.unmodifiable([
  _track('short_song_5s', 'Short song'),
  _track('example1_8s', 'Example 1'),
  _track('free_test_data_15s', 'Free test data'),
  _track('soundhelix_song_30s', 'SoundHelix song'),
]);

/// The track of [id], null when unknown.
AudioTrack? demoTrackOf(String id) {
  for (final track in demoTracks) {
    if (track.id == id) {
      return track;
    }
  }
  return null;
}
