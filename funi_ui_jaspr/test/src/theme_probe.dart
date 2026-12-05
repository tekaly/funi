import 'package:funi_ui/funi_ui_material.dart';

/// The tokens of a test theme.
class TestTokens extends ThemeExtension<TestTokens> {
  /// Tokens named [name].
  const TestTokens(this.name);

  /// `light`, `dark`.
  final String name;

  @override
  TestTokens copyWith({String? name}) => TestTokens(name ?? this.name);

  @override
  TestTokens lerp(TestTokens? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// An app whose theme mode follows [mode]: a light and a dark theme, each
/// with its tokens.
Widget testThemedApp(ValueNotifier<ThemeMode> mode) => ListenableBuilder(
  listenable: mode,
  builder: (context, child) => MaterialApp(
    theme: ThemeData(extensions: const [TestTokens('light')]),
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      extensions: const [TestTokens('dark')],
    ),
    themeMode: mode.value,
    home: child,
  ),
  child: const TestThemeProbe(),
);

/// `<theme brightness> <platform brightness> <tokens>`.
class TestThemeProbe extends StatelessWidget {
  /// Creates the probe.
  const TestThemeProbe({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      '${theme.brightness.name} '
      '${MediaQuery.platformBrightnessOf(context).name} '
      '${theme.extension<TestTokens>()?.name}',
    );
  }
}
