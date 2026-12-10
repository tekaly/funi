import 'package:meta/meta.dart';

import 'framework.dart';
import 'geometry.dart';
import 'painting.dart';

/// What the app knows of the platform, as a Flutter `MediaQueryData`: for
/// now its brightness (the dark mode of the device or the browser).
@immutable
class MediaQueryData {
  /// Creates the data.
  const MediaQueryData({
    this.size = Size.zero,
    this.platformBrightness = Brightness.light,
    this.alwaysUse24HourFormat = false,
    this.disableAnimations = false,
  });

  /// The size of the screen, in logical pixels: Flutter's view, the window
  /// of a browser (followed when resized; 800 x 600 on the VM, as Flutter's
  /// test view).
  final Size size;

  /// Light or dark: the setting of the device, `prefers-color-scheme` in a
  /// browser.
  final Brightness platformBrightness;

  /// Whether the device writes the time on 24 hours whatever its locale
  /// (a setting of a phone; false in a browser, where the locale decides).
  final bool alwaysUse24HourFormat;

  /// Whether the person asked the system for less motion: animations
  /// should be reduced or left out. The setting of the device (Flutter's
  /// accessibility features), `prefers-reduced-motion: reduce` in a browser
  /// (followed when it changes; false on the VM).
  ///
  /// The implicit animations (`AnimatedOpacity`, `AnimatedPositioned`,
  /// `AnimatedScale`, `AnimatedSlide`) follow it without being asked:
  /// Flutter runs them in a twentieth of their duration, a browser shows
  /// the new value at once. What moves by other means (a timer, a sequence
  /// of states) reads it and adapts.
  final bool disableAnimations;

  /// A copy with the given fields replaced.
  MediaQueryData copyWith({
    Size? size,
    Brightness? platformBrightness,
    bool? alwaysUse24HourFormat,
    bool? disableAnimations,
  }) => MediaQueryData(
    size: size ?? this.size,
    platformBrightness: platformBrightness ?? this.platformBrightness,
    alwaysUse24HourFormat: alwaysUse24HourFormat ?? this.alwaysUse24HourFormat,
    disableAnimations: disableAnimations ?? this.disableAnimations,
  );

  @override
  bool operator ==(Object other) =>
      other is MediaQueryData &&
      other.size == size &&
      other.platformBrightness == platformBrightness &&
      other.alwaysUse24HourFormat == alwaysUse24HourFormat &&
      other.disableAnimations == disableAnimations;

  @override
  int get hashCode => Object.hash(
    size,
    platformBrightness,
    alwaysUse24HourFormat,
    disableAnimations,
  );
}

/// Gives its subtree the [data] of the platform, as a Flutter `MediaQuery`:
/// the renderers put one above the app (and above a `FuniWidget` in a
/// Flutter app).
class MediaQuery extends InheritedWidget {
  /// Gives [data] to [child].
  const MediaQuery({super.key, required this.data, required super.child});

  /// The data.
  final MediaQueryData data;

  /// The data of the nearest [MediaQuery]; throws without one.
  static MediaQueryData of(BuildContext context) {
    final data = maybeOf(context);
    if (data == null) {
      throw StateError('No MediaQuery above ${context.widget}.');
    }
    return data;
  }

  /// The data of the nearest [MediaQuery], null without one.
  static MediaQueryData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MediaQuery>()?.data;

  /// The size of the screen; throws without a [MediaQuery].
  static Size sizeOf(BuildContext context) => of(context).size;

  /// The size of the screen, null without a [MediaQuery].
  static Size? maybeSizeOf(BuildContext context) => maybeOf(context)?.size;

  /// Whether the time is written on 24 hours whatever the locale, false
  /// without a [MediaQuery].
  static bool alwaysUse24HourFormatOf(BuildContext context) =>
      maybeOf(context)?.alwaysUse24HourFormat ?? false;

  /// The brightness of the platform, light without a [MediaQuery].
  static Brightness platformBrightnessOf(BuildContext context) =>
      maybePlatformBrightnessOf(context) ?? Brightness.light;

  /// The brightness of the platform, null without a [MediaQuery].
  static Brightness? maybePlatformBrightnessOf(BuildContext context) =>
      maybeOf(context)?.platformBrightness;

  /// Whether the person asked the system for less motion
  /// ([MediaQueryData.disableAnimations]), false without a [MediaQuery]
  /// above [context].
  static bool disableAnimationsOf(BuildContext context) =>
      maybeDisableAnimationsOf(context) ?? false;

  /// Whether the person asked the system for less motion, null without a
  /// [MediaQuery] above [context].
  static bool? maybeDisableAnimationsOf(BuildContext context) =>
      maybeOf(context)?.disableAnimations;

  @override
  bool updateShouldNotify(MediaQuery oldWidget) => data != oldWidget.data;
}
