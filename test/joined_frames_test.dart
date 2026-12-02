import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// DESIGN_SYSTEM.md §5.14: frames side by side join with a pinched bridge, and
// a frame buds out of its neighbour when added.

Widget host(
  List<int> ids, {
  DetentMotion motion = DetentMotion.full,
  Axis direction = Axis.horizontal,
}) => DetentApp(
  motion: motion,
  home: DetentBox(
    body: Center(
      child: SizedBox(
        width: direction == Axis.horizontal ? 616 : 200,
        height: direction == Axis.horizontal ? 120 : 616,
        child: DetentJoinedFrames(
          direction: direction,
          children: [for (final i in ids) Text('cell $i', key: ValueKey(i))],
        ),
      ),
    ),
  ),
);

RenderJoinedFrames renderOf(WidgetTester t) => t.renderObject(
  find.descendant(
    of: find.byType(DetentJoinedFrames),
    matching: find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_JoinedFramesLayout',
    ),
  ),
);

void main() {
  testWidgets('cells share the width and are joined by a pinched bridge', (
    t,
  ) async {
    await t.pumpWidget(host([1, 2, 3]));
    final r = renderOf(t);
    final cells = r.cells;
    expect(cells, hasLength(3));
    // (616 - 2 * 8) / 3 = 200 each, 8px apart.
    for (final c in cells) {
      expect(c.width, moreOrLessEquals(200));
      expect(c.height, moreOrLessEquals(120));
    }
    expect(cells[1].left - cells[0].right, moreOrLessEquals(8));
    final outline = r.outline;
    final gapX = (cells[0].right + cells[1].left) / 2;
    expect(outline.contains(Offset(gapX, 60)), isTrue, reason: 'bridge');
    expect(outline.contains(Offset(gapX, 3)), isFalse, reason: 'top notch');
    expect(outline.contains(Offset(gapX, 117)), isFalse, reason: 'bottom');
    expect(t.takeException(), isNull);
  });

  testWidgets('vertical groups join top to bottom', (t) async {
    await t.pumpWidget(host([1, 2], direction: Axis.vertical));
    final r = renderOf(t);
    final cells = r.cells;
    expect(cells[1].top - cells[0].bottom, moreOrLessEquals(8));
    final gapY = (cells[0].bottom + cells[1].top) / 2;
    expect(r.outline.contains(Offset(100, gapY)), isTrue);
    expect(r.outline.contains(Offset(3, gapY)), isFalse);
  });

  testWidgets('an added cell buds out of the one before it', (t) async {
    await t.pumpWidget(host([1, 2]));
    await t.pumpWidget(host([1, 2, 3]));
    await t.pump(const Duration(milliseconds: 60));
    final r = renderOf(t);
    final mid = r.cells;
    expect(mid, hasLength(3));
    // Small, shorter than its neighbours, already held at bridge distance.
    expect(mid[2].width, lessThan(mid[1].width));
    expect(mid[2].height, lessThan(mid[1].height));
    expect(mid[2].left - mid[1].right, moreOrLessEquals(8, epsilon: 0.5));
    await t.pump(DetentDuration.join);
    final end = r.cells;
    expect(end[2].width, moreOrLessEquals(200));
    expect(end[2].height, moreOrLessEquals(120));
    expect(t.takeException(), isNull);
  });

  testWidgets('a removed cell folds back and leaves input at once', (t) async {
    await t.pumpWidget(host([1, 2, 3]));
    await t.pumpWidget(host([1, 3]));
    await t.pump(const Duration(milliseconds: 60));
    expect(find.text('cell 2'), findsOneWidget, reason: 'still folding');
    expect(
      find.descendant(
        of: find.byType(DetentJoinedFrames),
        matching: find.byWidgetPredicate(
          (w) => w is IgnorePointer && w.ignoring,
        ),
      ),
      findsOneWidget,
    );
    await t.pump(DetentDuration.join);
    await t.pump();
    expect(find.text('cell 2'), findsNothing);
    expect(renderOf(t).cells, hasLength(2));
  });

  testWidgets('re-adding a leaving cell brings it back', (t) async {
    await t.pumpWidget(host([1, 2]));
    await t.pumpWidget(host([1]));
    await t.pump(const Duration(milliseconds: 60));
    await t.pumpWidget(host([1, 2]));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('cell 2'), findsOneWidget);
    expect(renderOf(t).cells[1].width, moreOrLessEquals(304));
  });

  testWidgets('reduced motion shows the final arrangement at once', (t) async {
    await t.pumpWidget(host([1], motion: DetentMotion.reduced));
    await t.pumpWidget(host([1, 2], motion: DetentMotion.reduced));
    await t.pump();
    expect(renderOf(t).cells[1].width, moreOrLessEquals(304));
    await t.pumpWidget(host([2], motion: DetentMotion.reduced));
    await t.pump();
    await t.pump();
    expect(find.text('cell 1'), findsNothing);
  });

  test('children need unique keys', () {
    expect(
      () => DetentJoinedFrames(children: const [Text('a'), Text('b')]),
      throwsAssertionError,
    );
  });
}
