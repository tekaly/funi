// MarkdownBody drawn by the jaspr renderer on the VM (jaspr_test): the
// blocks, the inline styles, the links.
@TestOn('vm')
library;

import 'package:funi_markdown/funi_markdown.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui/funi_ui_renderer.dart';
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr/jaspr.dart' show DomComponent;
import 'package:jaspr_test/jaspr_test.dart';

void _pump(ComponentTester tester, funi.Widget body) => tester.pumpComponent(
  funiUiJaspr.component(funi.MaterialApp(home: funi.Scaffold(body: body))),
);

/// The dom element of the [index]th (innermost first) [tag] around [text].
DomComponent _around(String text, String tag, [int index = 0]) =>
    find
            .ancestor(of: find.text(text), matching: find.tag(tag))
            .evaluate()
            .elementAt(index)
            .component
        as DomComponent;

/// The link around [text], null when it is not one.
DomComponent? _link(String text) {
  for (var element
      in find
          .ancestor(of: find.text(text), matching: find.tag('span'))
          .evaluate()) {
    var component = element.component as DomComponent;
    if (component.attributes?['role'] == 'link') {
      return component;
    }
  }
  return null;
}

void main() {
  late FuniMemoryPlatformServices services;
  setUp(() {
    var saved = funiPlatformServices;
    addTearDown(() => funiPlatformServices = saved);
    funiPlatformServices = services = FuniMemoryPlatformServices();
  });

  test('markdownLinkUri: the urls a link may open', () {
    for (var href in [
      'https://example.com/a?b=c#d',
      'http://example.com',
      'HTTPS://example.com',
      'mailto:someone@example.com',
      'tel:+33100000000',
    ]) {
      expect(markdownLinkUri(href), Uri.parse(href), reason: href);
    }
    for (var href in [
      null,
      '',
      'javascript:alert(1)',
      ' JavaScript:alert(1)',
      'data:text/html,<script>alert(1)</script>',
      '/relative/path',
      'page.html',
      'https://',
      'mailto:',
      'ftp://example.com',
    ]) {
      expect(markdownLinkUri(href), isNull, reason: href);
    }
  });

  testComponents('the blocks and the inline styles', (tester) async {
    _pump(
      tester,
      const MarkdownBody(
        data: '''
# Le festival

Du **gras**, de l'*italique*, du ~~barré~~ et du `code`,
sur deux lignes.

## Venir

- en train
- à vélo

3. trois
4. quatre

> Une citation

```
x = 1
```

---
Fin''',
      ),
    );
    await tester.pump();
    expect(_around('Le festival', 'h1'), isNotNull);
    expect(_around('Venir', 'h2'), isNotNull);
    expect(_around('gras', 'span').styles?.properties, {'font-weight': '700'});
    expect(_around('italique', 'span').styles?.properties, {
      'font-style': 'italic',
    });
    expect(_around('barré', 'span').styles?.properties, {
      'text-decoration-line': 'line-through',
    });
    expect(
      _around('code', 'span').styles?.properties['font-family'],
      contains('monospace'),
    );
    // A soft line break is a space.
    expect(find.text(',\nsur deux lignes.'), findsNothing);
    expect(find.text(', sur deux lignes.'), findsOneComponent);
    // The lists: bullets, numbers from the first one.
    expect(find.text('•'), findsNComponents(2));
    expect(find.text('en train'), findsOneComponent);
    expect(find.text('3.'), findsOneComponent);
    expect(find.text('4.'), findsOneComponent);
    expect(find.text('Une citation'), findsOneComponent);
    expect(find.text('x = 1'), findsOneComponent);
    expect(
      find.byComponentPredicate(
        (component) =>
            component is DomComponent &&
            (component.classes ?? '').contains('funi-divider'),
      ),
      findsOneComponent,
    );
    expect(find.text('Fin'), findsOneComponent);
  });

  testComponents('html is text', (tester) async {
    _pump(
      tester,
      const MarkdownBody(
        data:
            '<script>alert(1)</script>\n\nUn <b>mot</b> <img src=x> Tom &amp; Jerry',
      ),
    );
    await tester.pump();
    expect(find.tag('script'), findsNothing);
    expect(find.tag('b'), findsNothing);
    expect(find.tag('img'), findsNothing);
    expect(find.text('<script>alert(1)</script>'), findsOneComponent);
    // Entities decoded, as in html.
    expect(
      find.text('Un <b>mot</b> <img src=x> Tom & Jerry'),
      findsOneComponent,
    );
  });

  testComponents('links: opened in the browser, the unsafe ones plain', (
    tester,
  ) async {
    _pump(
      tester,
      const MarkdownBody(
        data:
            'Voir [le programme](https://example.com/p "Programme"), '
            '[écrire](mailto:contact@example.com), '
            '[un script](javascript:alert(1)), [une page](/page) '
            'et https://example.org.',
      ),
    );
    await tester.pump();
    var programme = _link('le programme');
    expect(programme, isNotNull);
    expect(_link('écrire'), isNotNull);
    expect(_link('un script'), isNull);
    expect(find.text('un script'), findsOneComponent);
    expect(_link('une page'), isNull);
    // A bare url is a link too.
    expect(_link('https://example.org'), isNotNull);

    await tester.click(
      find
          .ancestor(of: find.text('le programme'), matching: find.tag('span'))
          .first,
    );
    await tester.click(
      find
          .ancestor(
            of: find.text('https://example.org'),
            matching: find.tag('span'),
          )
          .first,
    );
    expect(services.launchedUrls, [
      Uri.parse('https://example.com/p'),
      Uri.parse('https://example.org'),
    ]);
  });

  testComponents('onTapLink in place of opening', (tester) async {
    var tapped = <List<String?>>[];
    _pump(
      tester,
      MarkdownBody(
        data: '[le programme](https://example.com/p "Programme")',
        onTapLink: (text, href, title) => tapped.add([text, href, title]),
      ),
    );
    await tester.pump();
    await tester.click(
      find
          .ancestor(of: find.text('le programme'), matching: find.tag('span'))
          .first,
    );
    expect(tapped, [
      ['le programme', 'https://example.com/p', 'Programme'],
    ]);
    expect(services.launchedUrls, isEmpty);
  });

  testComponents('a style sheet of the caller', (tester) async {
    _pump(
      tester,
      funi.Builder(
        builder: (context) => MarkdownBody(
          data: 'Un texte',
          styleSheet: MarkdownStyleSheet.fromTheme(
            funi.Theme.of(context),
          ).copyWith(p: const funi.TextStyle(fontSize: 21)),
        ),
      ),
    );
    await tester.pump();
    // The span of the text (the first around it holds its glyphs).
    expect(
      _around('Un texte', 'span', 1).styles?.properties['font-size'],
      '21px',
    );
  });
}
