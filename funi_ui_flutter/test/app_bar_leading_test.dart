// AppBar.leading on Flutter: Flutter's own leading, the title at 72px as
// funi_ui_jaspr's app_bar_leading_browser_test checks it in html.
import 'package:flutter_test/flutter_test.dart';
import 'package:funi_ui/funi_ui_material.dart' as funi;
import 'package:funi_ui_flutter/funi_ui_flutter.dart';
import 'package:material_ui/material_ui.dart' as m;

void main() {
  testWidgets('a leading icon button before the title', (tester) async {
    var backs = 0;
    await tester.pumpWidget(
      funiUiFlutter.widget(
        funi.MaterialApp(
          home: funi.Scaffold(
            appBar: funi.AppBar(
              leading: funi.IconButton(
                onPressed: () => backs++,
                icon: const funi.Icon(funi.Icons.arrow_back),
                tooltip: 'Back',
              ),
              title: const funi.Text('Title'),
              centerTitle: false,
            ),
          ),
        ),
      ),
    );
    final appBar = tester.widget<m.AppBar>(find.byType(m.AppBar));
    expect(appBar.leading, isNotNull);
    expect(tester.getTopLeft(find.text('Title')).dx, 72);
    await tester.tap(find.byTooltip('Back'));
    expect(backs, 1);
  });
}
