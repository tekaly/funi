// The css of Opacity, Transform, IgnorePointer and the implicit animations
// without a browser: what each one writes in the page.
@TestOn('vm')
library;

import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/server.dart';
import 'package:funi_ui_jaspr/src/css.dart'
    show curveCss, funiBaseCss, numberCss, transitionCss;
import 'package:test/test.dart';

const _box = funi.SizedBox(width: 40, height: 20);

Future<String> _page(funi.Widget child) =>
    renderFuniPage(funi.MaterialApp(home: funi.Stack(children: [child])));

void main() {
  test('the css values', () {
    expect(numberCss(1), '1');
    expect(numberCss(0.5), '0.5');
    expect(numberCss(0.25), '0.25');
    expect(numberCss(1 / 3), '0.3333');
    expect(numberCss(-5), '-5');
    expect(curveCss(funi.Curves.linear), 'linear');
    expect(curveCss(funi.Curves.ease), 'cubic-bezier(0.25, 0.1, 0.25, 1)');
    expect(curveCss(funi.Curves.easeIn), 'cubic-bezier(0.42, 0, 1, 1)');
    expect(curveCss(funi.Curves.easeOut), 'cubic-bezier(0, 0, 0.58, 1)');
    expect(curveCss(funi.Curves.easeInOut), 'cubic-bezier(0.42, 0, 0.58, 1)');
    expect(
      transitionCss(
        ['left', 'top'],
        const Duration(milliseconds: 250),
        funi.Curves.easeOut,
      ),
      'left 250ms cubic-bezier(0, 0, 0.58, 1), '
      'top 250ms cubic-bezier(0, 0, 0.58, 1)',
    );
  });

  test('Opacity and AnimatedOpacity', () async {
    expect(
      await _page(const funi.Opacity(opacity: 0.25, child: _box)),
      contains('style="opacity: 0.25"'),
    );
    expect(
      await _page(
        const funi.AnimatedOpacity(
          opacity: 1,
          duration: Duration(milliseconds: 300),
          curve: funi.Curves.easeIn,
          child: _box,
        ),
      ),
      contains(
        'style="opacity: 1; '
        'transition: opacity 300ms cubic-bezier(0.42, 0, 1, 1)"',
      ),
    );
  });

  test('Transform: a move, a scale around a point', () async {
    expect(
      await _page(
        const funi.Transform.translate(
          offset: funi.Offset(10, -5.5),
          child: _box,
        ),
      ),
      contains('style="transform: translate(10px, -5.5px)"'),
    );
    expect(
      await _page(
        const funi.Transform.scale(
          scale: 2,
          alignment: funi.Alignment.topLeft,
          child: _box,
        ),
      ),
      contains('style="transform: scale(2, 2); transform-origin: 0% 0%"'),
    );
    expect(
      await _page(const funi.Transform.scale(scaleX: 0.5, child: _box)),
      contains('style="transform: scale(0.5, 1); transform-origin: 50% 50%"'),
    );
  });

  test('IgnorePointer', () async {
    expect(
      await _page(const funi.IgnorePointer(child: _box)),
      contains('class="funi-box funi-ignore"'),
    );
    expect(
      await _page(const funi.IgnorePointer(ignoring: false, child: _box)),
      isNot(contains('funi-ignore"')),
    );
  });

  test('AnimatedPositioned: a positioned child with a transition', () async {
    final html = await _page(
      const funi.AnimatedPositioned(
        left: 10,
        top: 20,
        width: 50,
        duration: Duration(milliseconds: 200),
        child: _box,
      ),
    );
    expect(
      html,
      contains(
        'class="funi-box funi-positioned funi-implicit" '
        'style="left: 10px; top: 20px; '
        'width: 50px; transition: left 200ms linear, top 200ms linear, '
        'right 200ms linear, bottom 200ms linear, width 200ms linear, '
        'height 200ms linear"',
      ),
    );
  });

  test(
    'AnimatedScale and AnimatedSlide: a transform with a transition',
    () async {
      expect(
        await _page(
          const funi.AnimatedScale(
            scale: 0.5,
            alignment: funi.Alignment.topLeft,
            duration: Duration(milliseconds: 300),
            child: _box,
          ),
        ),
        contains(
          'style="transform: scale(0.5); transform-origin: 0% 0%; '
          'transition: transform 300ms linear"',
        ),
      );
      expect(
        await _page(
          const funi.AnimatedSlide(
            offset: funi.Offset(1, -0.5),
            duration: Duration(milliseconds: 200),
            curve: funi.Curves.easeOut,
            child: _box,
          ),
        ),
        contains(
          'style="transform: translate(100%, -50%); '
          'transition: transform 200ms cubic-bezier(0, 0, 0.58, 1)"',
        ),
      );
    },
  );

  test(
    'less motion asked by the system: the implicit animations stop',
    () async {
      const duration = Duration(milliseconds: 300);
      final html = await renderFuniPage(
        const funi.MaterialApp(
          home: funi.Stack(
            children: [
              funi.AnimatedPositioned(left: 0, duration: duration, child: _box),
              funi.AnimatedOpacity(opacity: 1, duration: duration, child: _box),
              funi.AnimatedScale(scale: 1, duration: duration, child: _box),
              funi.AnimatedSlide(
                offset: funi.Offset.zero,
                duration: duration,
                child: _box,
              ),
              // Not animations: nothing to stop.
              funi.Opacity(opacity: 1, child: _box),
              funi.Transform.scale(scale: 1, child: _box),
            ],
          ),
        ),
      );
      // The four boxes with a transition, and only them (the css of the
      // page names the class and has transitions of its own).
      expect(
        RegExp('class="[^"]*funi-implicit[^"]*"').allMatches(html),
        hasLength(4),
      );
      expect(RegExp('style="[^"]*transition: ').allMatches(html), hasLength(4));
      expect(html, contains('class="funi-box funi-positioned funi-implicit"'));
      expect('class="funi-box funi-implicit"'.allMatches(html), hasLength(3));
      // Their transition takes no time when the browser says so.
      expect(
        funiBaseCss,
        contains(
          '@media (prefers-reduced-motion: reduce) {\n'
          '  .funi-implicit { transition-duration: 0s !important; }\n'
          '}',
        ),
      );
    },
  );

  test('DefaultTextStyle.merge: inherited css, no background', () async {
    final html = await _page(
      const funi.DefaultTextStyle.merge(
        style: funi.TextStyle(
          fontSize: 20,
          fontWeight: funi.FontWeight.w700,
          backgroundColor: funi.Color(0xFFABCDEF),
        ),
        child: funi.Text('Hello'),
      ),
    );
    expect(html, contains('style="font-size: 20px; font-weight: 700"'));
    expect(html.toLowerCase(), isNot(contains('abcdef')));
    // Nothing to set: a box without a style.
    expect(
      await _page(const funi.DefaultTextStyle.merge(child: _box)),
      isNot(contains('style=""')),
    );
  });
}
