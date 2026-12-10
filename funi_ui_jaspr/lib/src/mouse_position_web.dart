import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:universal_web/web.dart' as web;

// package:web types `clientX` and `clientY` as `int`, but a browser gives
// fractions (a pointer event of a touch screen, a zoomed page, a scaled
// display): the `int` check of dart2js threw on them. Read as numbers.

/// The `clientX` of [event], fractions kept.
double mouseClientX(web.MouseEvent event) =>
    (event.getProperty<JSNumber>('clientX'.toJS)).toDartDouble;

/// The `clientY` of [event], fractions kept.
double mouseClientY(web.MouseEvent event) =>
    (event.getProperty<JSNumber>('clientY'.toJS)).toDartDouble;
