# funi-ui-theme: more examples

Examples of the [funi-ui-theme](../SKILL.md) skill, each a complete file.

## A theme with its tokens and component themes

```dart
import 'package:funi_ui/funi_ui_material.dart';

class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({required this.radius, required this.accentSoft});

  final double radius;
  final Color accentSoft;

  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>() ??
      const AppTokens(radius: 12, accentSoft: Color(0x1F6750A4));

  @override
  AppTokens copyWith({double? radius, Color? accentSoft}) => AppTokens(
    radius: radius ?? this.radius,
    accentSoft: accentSoft ?? this.accentSoft,
  );

  @override
  AppTokens lerp(AppTokens? other, double t) => other == null
      ? this
      : AppTokens(
          radius: radius + (other.radius - radius) * t,
          accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is AppTokens &&
      other.radius == radius &&
      other.accentSoft == accentSoft;

  @override
  int get hashCode => Object.hash(radius, accentSoft);
}

ThemeData appTheme(Color seed, Brightness brightness, {double radius = 16}) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: scheme.surfaceContainerLow,
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      centerTitle: false,
      titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    listTileTheme: ListTileThemeData(iconColor: scheme.primary),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
    ),
    iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 22),
    extensions: [
      AppTokens(
        radius: radius,
        accentSoft: scheme.primary.withValues(alpha: 0.12),
      ),
    ],
  );
}

/// Reads the tokens of the theme around.
Widget pill(BuildContext context, String label) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: AppTokens.of(context).accentSoft,
    borderRadius: BorderRadius.circular(AppTokens.of(context).radius),
  ),
  child: Text(label, style: Theme.of(context).textTheme.labelLarge),
);
```
