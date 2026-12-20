import 'backend.dart';
import 'browser_backend.dart';

/// The backend of the browser.
AudioBackend defaultAudioBackend() => BrowserAudioBackend();

/// The browser backend, [assetPrefix] put before the key of an asset.
AudioBackend? createBrowserAudioBackend({String assetPrefix = ''}) =>
    BrowserAudioBackend(assetPrefix: assetPrefix);
