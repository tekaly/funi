// The url strategies of a router app in a real page (`dart test -p
// chrome`): the route in the hash or in the path (in the folder of a
// `<base href>`), the page enforcing one (`?url-strategy=`, `<meta
// name="url-strategy">`), the links of the app followed in the page.
@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import 'src/test_router.dart';

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 200));

String get _screen => web.document.querySelector('.funi-text')!.textContent!;

web.HTMLAnchorElement _link(String label) {
  final links = web.document.querySelectorAll('a.funi-anchor');
  for (var i = 0; i < links.length; i++) {
    final link = links.item(i)! as web.HTMLAnchorElement;
    if (link.textContent == label) {
      return link;
    }
  }
  throw StateError('no link $label');
}

String get _page {
  final page = web.window.location;
  return '${page.pathname}${page.search}${page.hash}';
}

/// Waits for the history move of [move] (`back`, `forward`).
Future<void> _history(void Function() move) async {
  final moved = Completer<void>();
  void onPop(web.Event _) {
    if (!moved.isCompleted) {
      moved.complete();
    }
  }

  final listener = onPop.toJS;
  web.window.addEventListener('popstate', listener);
  move();
  await moved.future.timeout(const Duration(seconds: 2));
  web.window.removeEventListener('popstate', listener);
  await _settle();
}

void main() {
  late String original;
  final added = <web.Element>[];

  void head(web.Element element) {
    web.document.head!.append(element);
    added.add(element);
  }

  setUp(() => original = web.window.location.href);
  tearDown(() {
    for (final element in added) {
      element.remove();
    }
    added.clear();
    web.window.history.replaceState(null, '', original);
  });

  testClient('path: the route in the path, the links followed in the page', (
    tester,
  ) async {
    web.window.history.replaceState(null, '', '/b?x=1&url-strategy=path');
    tester.pumpComponent(
      funiUiJaspr.component(testRouterApp(), urlStrategy: FuniUrlStrategy.path),
    );
    await _settle();
    // The query of the route, without the one of the strategy.
    expect(_screen, 'screen /b?x=1');
    expect(_page, '/b?x=1');
    expect(_link('to a').getAttribute('href'), '/');
    expect(_link('to b').getAttribute('href'), '/b');
    final length = web.window.history.length;
    _link('to a').click();
    await _settle();
    expect(_screen, 'screen /');
    expect(_page, '/');
    expect(web.window.history.length, length + 1);
    // Back: the page before, without loading it again.
    await _history(() => web.window.history.back());
    expect(_screen, 'screen /b?x=1');
    expect(_page, '/b?x=1');
    await _history(() => web.window.history.forward());
    expect(_screen, 'screen /');
  });

  testClient('path in a folder: the <base href> of the page', (tester) async {
    head(web.document.createElement('base')..setAttribute('href', '/site/'));
    web.window.history.replaceState(null, '', '/site/b');
    tester.pumpComponent(
      funiUiJaspr.component(testRouterApp(), urlStrategy: FuniUrlStrategy.path),
    );
    await _settle();
    expect(_screen, 'screen /b');
    expect(_link('to a').getAttribute('href'), '/site/');
    _link('to a').click();
    await _settle();
    expect(_screen, 'screen /');
    expect(_page, '/site/');
    _link('to b').click();
    await _settle();
    expect(_page, '/site/b');
  });

  testClient('hash: the route in the hash, the page kept', (tester) async {
    web.window.history.replaceState(null, '', '/page?x=1#/b');
    tester.pumpComponent(funiUiJaspr.component(testRouterApp()));
    await _settle();
    expect(_screen, 'screen /b');
    // `/`: no hash, as Flutter's hash strategy.
    expect(_link('to a').getAttribute('href'), '/page?x=1');
    expect(_link('to b').getAttribute('href'), '/page?x=1#/b');
    _link('to a').click();
    await _settle();
    expect(_screen, 'screen /');
    expect(_page, '/page?x=1');
  });

  testClient('the page enforces the hash: its query, then its meta', (
    tester,
  ) async {
    web.window.history.replaceState(null, '', '/page?url-strategy=hash#/b');
    tester.pumpComponent(
      funiUiJaspr.component(testRouterApp(), urlStrategy: FuniUrlStrategy.path),
    );
    await _settle();
    expect(_screen, 'screen /b');
    expect(_link('to b').getAttribute('href'), '/page?url-strategy=hash#/b');
  });

  testClient('a meta of the page enforces the hash', (tester) async {
    head(
      web.document.createElement('meta')
        ..setAttribute('name', 'url-strategy')
        ..setAttribute('content', 'hash'),
    );
    web.window.history.replaceState(null, '', '/page#/b');
    tester.pumpComponent(
      funiUiJaspr.component(testRouterApp(), urlStrategy: FuniUrlStrategy.path),
    );
    await _settle();
    expect(_screen, 'screen /b');
  });

  testClient('a meta of the page enforces the path, its query wins', (
    tester,
  ) async {
    head(
      web.document.createElement('meta')
        ..setAttribute('name', 'url-strategy')
        ..setAttribute('content', 'path'),
    );
    web.window.history.replaceState(null, '', '/b');
    tester.pumpComponent(funiUiJaspr.component(testRouterApp()));
    await _settle();
    expect(_screen, 'screen /b');
    web.window.history.replaceState(null, '', '/x?url-strategy=hash#/b');
    // jaspr 0.24.0-beta.3 refuses a second root: the first one unmounted.
    tester.binding.detachRootComponent();
    tester.pumpComponent(funiUiJaspr.component(testRouterApp()));
    await _settle();
    expect(_screen, 'screen /b');
  });
}
