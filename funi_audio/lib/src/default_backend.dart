import 'backend.dart';
import 'memory_backend.dart';

/// The backend without the browser: the memory one.
AudioBackend defaultAudioBackend() => MemoryAudioBackend();

/// No browser backend on the VM.
AudioBackend? createBrowserAudioBackend({String assetPrefix = ''}) => null;
