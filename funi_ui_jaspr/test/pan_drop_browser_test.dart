// Drags (GestureDetector.onPan*), cursors (MouseRegion) and files dropped
// (DropTarget) in a real page (`dart test -p chrome`).
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:funi_ui/desktop_drop.dart' as funi;
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_jaspr/funi_ui_jaspr.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

/// The element of the text [text].
web.Element _text(String text) {
  final nodes = web.document.querySelectorAll('.funi-text');
  for (var i = 0; i < nodes.length; i++) {
    final element = nodes.item(i)! as web.Element;
    if (element.textContent == text) {
      return element;
    }
  }
  throw StateError('no text $text');
}

void _pointer(
  web.Element target,
  String type,
  num x,
  num y, {
  String pointerType = 'mouse',
}) {
  // A map: the typed init of package:web takes whole coordinates only, a
  // browser gives fractions (a touch screen, a zoomed page).
  target.dispatchEvent(
    web.PointerEvent(
      type,
      {
            'bubbles': true,
            'cancelable': true,
            'pointerId': 1,
            'pointerType': pointerType,
            'isPrimary': true,
            'button': type == 'pointermove' ? -1 : 0,
            'buttons': type == 'pointerup' ? 0 : 1,
            'clientX': x,
            'clientY': y,
          }.jsify()!
          as web.PointerEventInit,
    ),
  );
}

void main() {
  testClient('a drag reports its start, moves and end', (tester) async {
    final events = <String>[];
    var taps = 0;
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.Align(
            alignment: funi.Alignment.topLeft,
            child: funi.GestureDetector(
              onTap: () => taps++,
              onPanStart: (details) => events.add(
                'start ${details.localPosition.dx.round()},'
                '${details.localPosition.dy.round()}',
              ),
              onPanUpdate: (details) => events.add(
                'update ${details.delta.dx.round()},'
                '${details.delta.dy.round()}',
              ),
              onPanEnd: (_) => events.add('end'),
              child: const funi.SizedBox(
                width: 200,
                height: 100,
                child: funi.Text('Drag me'),
              ),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final box = _text('Drag me').closest('.funi-pan')!;
    expect(
      web.window.getComputedStyle(box).getPropertyValue('touch-action'),
      'none',
    );
    final rect = box.getBoundingClientRect();
    // Fractions, as a browser gives them.
    final x = rect.left + 10.25;
    final y = rect.top + 10.5;
    _pointer(box, 'pointerdown', x, y);
    // Within the slop of a mouse (2px): nothing yet.
    _pointer(box, 'pointermove', x + 1, y);
    expect(events, isEmpty);
    _pointer(box, 'pointermove', x + 5, y + 3);
    _pointer(box, 'pointermove', x + 15, y + 8);
    _pointer(box, 'pointerup', x + 15, y + 8);
    box.dispatchEvent(
      web.MouseEvent('click', web.MouseEventInit(bubbles: true)),
    );
    expect(events, ['start 10,11', 'update 5,3', 'update 10,5', 'end']);
    // The click ending a drag is no tap.
    expect(taps, 0);

    // A click without a drag is one.
    events.clear();
    _pointer(box, 'pointerdown', x, y);
    _pointer(box, 'pointerup', x, y);
    box.dispatchEvent(
      web.MouseEvent('click', web.MouseEventInit(bubbles: true)),
    );
    expect(events, isEmpty);
    expect(taps, 1);

    // A finger moves further before a drag (36px).
    _pointer(box, 'pointerdown', x, y, pointerType: 'touch');
    _pointer(box, 'pointermove', x + 20, y, pointerType: 'touch');
    expect(events, isEmpty);
    _pointer(box, 'pointermove', x + 40, y, pointerType: 'touch');
    _pointer(box, 'pointercancel', x + 40, y, pointerType: 'touch');
    expect(events, ['start 10,11', 'update 40,0']);
  });

  testClient('a mouse region sets the cursor', (tester) async {
    tester.pumpComponent(
      funiUiJaspr.component(
        const funi.MaterialApp(
          home: funi.MouseRegion(
            cursor: funi.SystemMouseCursors.resizeUpLeftDownRight,
            child: funi.Text('Corner'),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      web.window.getComputedStyle(_text('Corner')).getPropertyValue('cursor'),
      'nwse-resize',
    );
  });

  testClient('files dropped on a target', (tester) async {
    final events = <String>[];
    final dropped = <funi.XFile>[];
    tester.pumpComponent(
      funiUiJaspr.component(
        funi.MaterialApp(
          home: funi.DropTarget(
            onDragEntered: (_) => events.add('entered'),
            onDragExited: (_) => events.add('exited'),
            onDragDone: (details) {
              events.add('done');
              dropped.addAll(details.files);
            },
            child: const funi.SizedBox(
              width: 200,
              height: 100,
              child: funi.Text('Drop here'),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final target = _text('Drop here').closest('.funi-drop-target')!;
    final transfer = web.DataTransfer();
    transfer.items.add(
      web.File(
        [
          Uint8List.fromList([1, 2, 3]).toJS,
        ].toJS,
        'a.png',
        web.FilePropertyBag(type: 'image/png'),
      ),
    );
    void drag(String type) => target.dispatchEvent(
      web.DragEvent(
        type,
        web.DragEventInit(
          bubbles: true,
          cancelable: true,
          dataTransfer: transfer,
        ),
      ),
    );

    drag('dragenter');
    // The text inside enters and leaves too: still over the target.
    drag('dragenter');
    drag('dragleave');
    drag('dragover');
    expect(events, ['entered']);
    drag('drop');
    expect(events, ['entered', 'exited', 'done']);
    expect(dropped.single.name, 'a.png');
    expect(dropped.single.mimeType, 'image/png');
    expect(await dropped.single.length(), 3);
    expect(await dropped.single.readAsBytes(), [1, 2, 3]);
  });
}
