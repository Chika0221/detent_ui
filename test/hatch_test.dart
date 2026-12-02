import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';
import 'package:detent_ui/src/controls/control_skin.dart';

// Hatching (DESIGN_SYSTEM.md §5.16): an empty place, or a range of values
// that cannot be chosen.

Future<void> host(
  WidgetTester t,
  Widget child, {
  bool highContrast = false,
  DetentThemeMode mode = DetentThemeMode.light,
}) => t.pumpWidget(
  DetentApp(
    themeMode: mode,
    highContrast: highContrast,
    motion: DetentMotion.reduced,
    home: DetentBox(body: Center(child: child)),
  ),
);

DetentThemeData themeOf(WidgetTester t) =>
    DetentTheme.of(t.element(find.byType(DetentBox)));

/// Global x of [fraction] along a 300px horizontal slider's track: 2px focus
/// border, then 24px to the track's start on each side.
double trackX(WidgetTester t, Finder slider, double fraction) {
  final rect = t.getRect(slider);
  return rect.left + 2 + 24 + fraction * (rect.width - 4 - 48);
}

Widget slider(
  double Function() get,
  void Function(double) set, {
  int? divisions,
  List<DetentRangeValues> unavailable = const [DetentRangeValues(40, 60)],
  Axis axis = Axis.horizontal,
}) => SizedBox(
  width: 300,
  child: StatefulBuilder(
    builder: (ctx, s) => DetentSlider(
      value: get(),
      max: 100,
      divisions: divisions,
      axis: axis,
      label: '開始',
      unavailable: unavailable,
      onChanged: (v) => s(() => set(v)),
    ),
  ),
);

Widget range(
  DetentRangeValues Function() get,
  void Function(DetentRangeValues) set, {
  int? divisions = 10,
}) => SizedBox(
  width: 300,
  child: StatefulBuilder(
    builder: (ctx, s) => DetentRangeSlider(
      values: get(),
      max: 100,
      divisions: divisions,
      unavailable: const [DetentRangeValues(45, 65)],
      onChanged: (v) => s(() => set(v)),
    ),
  ),
);

void main() {
  group('DetentHatch', () {
    for (final high in [false, true]) {
      testWidgets('lines are ${high ? 'border.control' : 'border.subtle'}', (
        t,
      ) async {
        await host(
          t,
          const SizedBox(width: 120, height: 60, child: DetentHatch()),
          highContrast: high,
        );
        final theme = themeOf(t);
        final color = high ? theme.controlBorder : theme.border;
        expect(
          find.byType(DetentHatch),
          paints..line(color: color, strokeWidth: 1),
        );
        // No fill: only lines.
        expect(find.byType(DetentHatch), isNot(paints..rect(color: color)));
      });
    }

    testWidgets('lines are 7px apart across, rising to the right', (t) async {
      await host(
        t,
        const SizedBox(width: 100, height: 100, child: DetentHatch()),
      );
      final lines = <(Offset, Offset)>[];
      expect(
        find.byType(DetentHatch),
        paints..everything((method, args) {
          if (method == #drawLine) {
            lines.add((args[0] as Offset, args[1] as Offset));
          }
          return true;
        }),
      );
      expect(lines, isNotEmpty);
      for (final (a, b) in lines) {
        // Rising to the right: as x grows, y shrinks, at 45°.
        expect((b.dx - a.dx).abs(), closeTo((b.dy - a.dy).abs(), 1e-6));
        expect((b.dx - a.dx).sign, -(b.dy - a.dy).sign);
      }
      final sums = [for (final (a, _) in lines) a.dx + a.dy]..sort();
      for (var i = 1; i < sums.length; i++) {
        expect((sums[i] - sums[i - 1]) / 1.4142135623730951, closeTo(7, 1e-6));
      }
    });

    testWidgets('a label is knocked out in the ground colour only under it', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await host(
        t,
        const SizedBox(
          width: 240,
          height: 120,
          child: DetentHatch(label: '比べる案をここへ'),
        ),
      );
      final theme = themeOf(t);
      final knockout = t.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.text('比べる案をここへ'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((knockout.decoration as BoxDecoration).color, theme.canvas);
      // The knockout hugs the text instead of filling the hatch.
      final hatch = t.getSize(find.byType(DetentHatch));
      final under = t.getSize(
        find.ancestor(
          of: find.text('比べる案をここへ'),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(hatch, const Size(240, 120));
      expect(under.width, lessThan(hatch.width));
      expect(under.height, lessThan(hatch.height));
      expect(find.bySemanticsLabel('比べる案をここへ'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the knockout follows the ground it sits on', (t) async {
      await host(
        t,
        Builder(
          builder: (context) => SizedBox(
            width: 200,
            height: 80,
            child: DetentHatch(
              label: '空き',
              ground: DetentTheme.of(context).inset,
            ),
          ),
        ),
        mode: DetentThemeMode.dark,
      );
      final knockout = t.widget<DecoratedBox>(
        find
            .ancestor(of: find.text('空き'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect((knockout.decoration as BoxDecoration).color, themeOf(t).inset);
    });

    testWidgets('lines sit behind the child; unbounded, it hugs the label', (
      t,
    ) async {
      await host(
        t,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DetentHatch(child: SizedBox(width: 50, height: 30)),
            IntrinsicWidth(child: DetentHatch(label: '空き')),
          ],
        ),
      );
      expect(t.getSize(find.byType(DetentHatch).first), const Size(50, 30));
      expect(t.takeException(), isNull);
    });

    testWidgets('fills a joined-frames cell inside its outline', (t) async {
      await host(
        t,
        SizedBox(
          width: 420,
          height: 100,
          child: DetentJoinedFrames(
            padding: EdgeInsets.zero,
            children: const [
              Padding(key: ValueKey('a'), padding: EdgeInsets.all(16)),
              Padding(
                key: ValueKey('slot'),
                padding: EdgeInsets.all(1),
                child: DetentHatch(
                  label: '比べる案をここへ',
                  borderRadius: BorderRadius.all(Radius.circular(7)),
                ),
              ),
            ],
          ),
        ),
      );
      final cells = t
          .renderObject<RenderJoinedFrames>(
            find.descendant(
              of: find.byType(DetentJoinedFrames),
              matching: find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == '_JoinedFramesLayout',
              ),
            ),
          )
          .cells;
      expect(
        t.getRect(find.byType(DetentHatch)),
        cells[1]
            .shift(t.getTopLeft(find.byType(DetentJoinedFrames)))
            .deflate(1),
      );
    });
  });

  group('Slider unavailable ranges', () {
    testWidgets('a click inside takes the nearer end', (t) async {
      double value = 10;
      await host(t, slider(() => value, (v) => value = v));
      final s = find.byType(DetentSlider);
      final y = t.getCenter(s).dy;
      await t.tapAt(Offset(trackX(t, s, .45), y));
      await t.pump();
      expect(value, closeTo(40, 1e-9));
      await t.tapAt(Offset(trackX(t, s, .56), y));
      await t.pump();
      expect(value, closeTo(60, 1e-9));
      // The ends themselves can be chosen.
      await t.tapAt(Offset(trackX(t, s, .4), y));
      await t.pump();
      expect(value, closeTo(40, 1e-9));
    });

    testWidgets('a drag across the band jumps over it', (t) async {
      double value = 30;
      await host(t, slider(() => value, (v) => value = v));
      final s = find.byType(DetentSlider);
      final y = t.getCenter(s).dy;
      final g = await t.startGesture(Offset(trackX(t, s, .3), y));
      final seen = <double>{};
      for (var f = .3; f <= .75; f += .01) {
        await g.moveTo(Offset(trackX(t, s, f), y));
        await t.pump();
        seen.add(value);
      }
      await g.moveTo(Offset(trackX(t, s, .75), y));
      await t.pump();
      await g.up();
      await t.pump();
      expect(seen.where((v) => v > 40 + 1e-9 && v < 60 - 1e-9), isEmpty);
      expect(value, closeTo(75, .5));
    });

    testWidgets('a key skips to the far end in its direction', (t) async {
      double value = 40;
      await host(t, slider(() => value, (v) => value = v, divisions: 20));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(value, 60);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      expect(value, 40);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      expect(value, 35);
    });

    testWidgets('ends off the steps resolve to the nearest step outside', (
      t,
    ) async {
      double value = 20;
      await host(
        t,
        slider(
          () => value,
          (v) => value = v,
          divisions: 10,
          unavailable: const [DetentRangeValues(33, 57)],
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(value, closeTo(30, 1e-9));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(value, closeTo(60, 1e-9));
    });

    testWidgets('assistive technology hears the ranges and the skip', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      double value = 40;
      await host(t, slider(() => value, (v) => value = v, divisions: 20));
      final node = t.getSemantics(find.byType(DetentSlider));
      expect(node.hint, '選べない範囲 40.0〜60.0');
      expect(node.increasedValue, '60.0');
      expect(node.decreasedValue, '35.0');
      node.owner!.performAction(node.id, SemanticsAction.increase);
      await t.pump();
      expect(value, 60);
      handle.dispose();
    });

    testWidgets('the skin draws the bands as track fractions', (t) async {
      double value = 10;
      await host(
        t,
        slider(
          () => value,
          (v) => value = v,
          unavailable: const [
            DetentRangeValues(50, 70),
            DetentRangeValues(40, 55),
            DetentRangeValues(120, 130),
          ],
        ),
      );
      final state = t
          .widget<DetentControlSkin>(find.byType(DetentControlSkin))
          .state;
      // Merged, and ranges outside min–max dropped.
      expect(state.unavailable, [(.4, .7)]);
      final theme = themeOf(t);
      expect(
        find.byType(DetentControlSkin),
        paints..rrect(color: theme.border, style: PaintingStyle.stroke),
      );
    });

    for (final high in [false, true]) {
      for (final axis in Axis.values) {
        testWidgets('paints ${axis.name}, high contrast $high', (t) async {
          double value = 10;
          await host(
            t,
            slider(() => value, (v) => value = v, divisions: 10, axis: axis),
            highContrast: high,
          );
          final theme = themeOf(t);
          expect(
            find.byType(DetentControlSkin),
            paints..line(color: high ? theme.controlBorder : theme.border),
          );
          expect(t.takeException(), isNull);
        });
      }
    }
  });

  group('RangeSlider unavailable ranges', () {
    testWidgets('the upper thumb stops at the band by key and click', (
      t,
    ) async {
      var values = const DetentRangeValues(20, 40);
      await host(t, range(() => values, (v) => values = v));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      // 50 would take in 45–65; the nearest step at or below 45 is 40.
      expect(values, const DetentRangeValues(20, 40));
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.pump();
      expect(values, const DetentRangeValues(20, 40));

      final s = find.byType(DetentControlSkin);
      await t.tapAt(Offset(trackX(t, s, .9) - 2, t.getCenter(s).dy));
      await t.pump();
      expect(values, const DetentRangeValues(20, 40));
    });

    testWidgets('a continuous range stops exactly at the band ends', (t) async {
      var values = const DetentRangeValues(70, 80);
      await host(t, range(() => values, (v) => values = v, divisions: null));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.home);
      await t.pump();
      expect(values, const DetentRangeValues(65, 80));
    });

    testWidgets('reads out the ranges', (t) async {
      final handle = t.ensureSemantics();
      var values = const DetentRangeValues(20, 40);
      await host(t, range(() => values, (v) => values = v));
      expect(
        t.getSemantics(find.byType(DetentRangeSlider)).hint,
        '選べない範囲 45.0〜65.0',
      );
      handle.dispose();
    });
  });
}
