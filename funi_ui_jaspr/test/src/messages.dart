import 'package:funi_ui/funi_ui_material.dart';

/// The messages of the localization tests, as gen-l10n's.
class TestMessages {
  /// The messages, [hello] in a language.
  const TestMessages(this.hello);

  /// `Hello`, `Bonjour`, `Hallo`.
  final String hello;

  /// The messages of the app.
  static TestMessages of(BuildContext context) =>
      Localizations.of<TestMessages>(context, TestMessages)!;
}

/// The delegate of [TestMessages] (fr, en, de).
class TestMessagesDelegate extends LocalizationsDelegate<TestMessages> {
  /// Loads at once, or after a while ([later]: a file to read).
  const TestMessagesDelegate({this.later = false});

  /// Loaded after a while, else at once.
  final bool later;

  @override
  bool isSupported(Locale locale) =>
      const ['fr', 'en', 'de'].contains(locale.languageCode);

  @override
  Future<TestMessages> load(Locale locale) {
    final messages = TestMessages(switch (locale.languageCode) {
      'fr' => 'Bonjour',
      'de' => 'Hallo',
      _ => 'Hello',
    });
    return later
        ? Future.delayed(const Duration(milliseconds: 10), () => messages)
        : SynchronousFuture(messages);
  }

  @override
  bool shouldReload(TestMessagesDelegate old) => false;
}

/// Its message and its locale: `Bonjour fr`.
class TestHello extends StatelessWidget {
  /// Creates the text.
  const TestHello({super.key});

  @override
  Widget build(BuildContext context) => Text(
    '${TestMessages.of(context).hello} ${Localizations.localeOf(context)}',
  );
}
