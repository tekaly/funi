import 'package:funi_ui/funi_ui.dart';
import 'package:test/test.dart';

void main() {
  group('Curve', () {
    const curves = {
      'linear': Curves.linear,
      'ease': Curves.ease,
      'easeIn': Curves.easeIn,
      'easeOut': Curves.easeOut,
      'easeInOut': Curves.easeInOut,
    };

    test('starts at 0 and ends at 1', () {
      for (final MapEntry(key: name, value: curve) in curves.entries) {
        expect(curve.transform(0), 0, reason: name);
        expect(curve.transform(1), 1, reason: name);
      }
    });

    test('grows with the time', () {
      for (final MapEntry(key: name, value: curve) in curves.entries) {
        var last = 0.0;
        for (var i = 1; i <= 100; i++) {
          final value = curve.transform(i / 100);
          expect(value, greaterThanOrEqualTo(last), reason: '$name at $i%');
          last = value;
        }
      }
    });

    test('linear is the time itself', () {
      for (final t in [0.1, 0.25, 0.5, 0.9]) {
        expect(Curves.linear.transform(t), t);
      }
    });

    test('the shapes: slow or fast at the start, symmetric', () {
      // Slow first.
      expect(Curves.easeIn.transform(0.25), lessThan(0.25));
      // Fast first.
      expect(Curves.easeOut.transform(0.25), greaterThan(0.25));
      expect(Curves.ease.transform(0.25), greaterThan(0.25));
      // Symmetric around the middle.
      expect(Curves.easeInOut.transform(0.5), closeTo(0.5, 0.002));
      expect(
        Curves.easeInOut.transform(0.25) + Curves.easeInOut.transform(0.75),
        closeTo(1, 0.004),
      );
      // easeOut is easeIn seen from the end.
      expect(
        Curves.easeOut.transform(0.3),
        closeTo(1 - Curves.easeIn.transform(0.7), 0.004),
      );
    });

    test('a cubic is its four control values', () {
      expect(const Cubic(0.25, 0.1, 0.25, 1), Curves.ease);
      expect(const Cubic(0.25, 0.1, 0.25, 1).hashCode, Curves.ease.hashCode);
      expect(const Cubic(0.25, 0.1, 0.25, 0.9), isNot(Curves.ease));
      expect('${Curves.easeIn}', 'Cubic(0.42, 0.0, 1.0, 1.0)');
    });
  });
}
