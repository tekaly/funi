import 'package:funi_ui/funi_ui.dart';
import 'package:test/test.dart';

void main() {
  group('effects', () {
    test('Transform.scale: one factor, or one per axis', () {
      const both = Transform.scale(scale: 2);
      expect([both.scaleX, both.scaleY, both.offset], [2.0, 2.0, null]);
      const wide = Transform.scale(scaleX: 3);
      expect([wide.scaleX, wide.scaleY], [3.0, 1.0]);
      expect(wide.alignment, Alignment.center);
      const moved = Transform.translate(offset: Offset(4, 5));
      expect([moved.scaleX, moved.scaleY], [null, null]);
      expect(moved.offset, const Offset(4, 5));
    });

    test('the defaults of the implicit animations', () {
      const fade = AnimatedOpacity(
        opacity: 0.5,
        duration: Duration(milliseconds: 200),
      );
      expect(fade.curve, Curves.linear);
      const move = AnimatedPositioned(
        left: 1,
        duration: Duration(milliseconds: 200),
        child: SizedBox(),
      );
      expect(move.curve, Curves.linear);
      expect(const IgnorePointer().ignoring, isTrue);
    });
  });

  test('AnimatedScale, AnimatedSlide, DefaultTextStyle.merge', () {
    const scale = AnimatedScale(
      scale: 2,
      duration: Duration(milliseconds: 200),
    );
    expect([scale.alignment, scale.curve], [Alignment.center, Curves.linear]);
    const slide = AnimatedSlide(
      offset: Offset(1, 0),
      duration: Duration(milliseconds: 200),
    );
    expect(slide.curve, Curves.linear);
    const text = DefaultTextStyle.merge(child: SizedBox());
    expect(text.style, isNull);
  });
}
