# funi-ui-web-pages: more examples

Examples of the [funi-ui-web-pages](../SKILL.md) skill, each a complete file.

## A page laid out by the browser, and its columns in a test

```dart
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/responsive.dart';
import 'package:test/test.dart';

Widget features(List<String> names) => Center(
  child: Container(
    constraints: const BoxConstraints(maxWidth: 960),
    padding: const EdgeInsets.all(16),
    child: ResponsiveGrid(
      minItemWidth: 240,
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final name in names)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(name),
            ),
          ),
      ],
    ),
  ),
);

void main() {
  test('the columns of the grid', () {
    // A phone, a tablet, the 960 column less its padding.
    expect(responsiveGridColumns(328, minItemWidth: 240, spacing: 16), 1);
    expect(responsiveGridColumns(736, minItemWidth: 240, spacing: 16), 2);
    expect(responsiveGridColumns(928, minItemWidth: 240, spacing: 16), 3);
  });
}
```
