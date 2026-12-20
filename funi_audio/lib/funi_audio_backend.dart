/// The backend api of funi_audio: for the packages giving a platform its
/// player, and for the tests.
library;

export 'src/backend.dart'
    show
        AudioBackend,
        AudioChannel,
        AudioChannelEvent,
        AudioChannelEventKind,
        audioBackend,
        createBrowserAudioBackend;
export 'src/memory_backend.dart' show MemoryAudioBackend, MemoryAudioChannel;
export 'src/source.dart'
    show AudioAssetSource, AudioException, AudioSource, AudioUrlSource;
