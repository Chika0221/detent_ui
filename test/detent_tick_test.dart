import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';
import 'package:detent_ui/src/controls/control_skin.dart';

// Step-crossing feedback (DESIGN_SYSTEM.md §5.15).

Future<void> host(
  WidgetTester t,
  Widget child, {
  DetentMotion motion = DetentMotion.full,
  bool highContrast = false,
}) => t.pumpWidget(
  DetentApp(
    motion: motion,
    highContrast: highContrast,
    home: DetentBox(body: Center(child: child)),
  ),
);

DetentClick click(WidgetTester t) =>
    t.widget<DetentControlSkin>(find.byType(DetentControlSkin)).state.click;

const ms = Duration(milliseconds: 1);

Widget slider(
  double Function() get,
  void Function(double) set, {
  int? divisions = 10,
}) => SizedBox(
  width: 300,
  child: StatefulBuilder(
    builder: (ctx, s) => DetentSlider(
      value: get(),
      divisions: divisions,
      onChanged: (v) => s(() => set(v)),
    ),
  ),
);

/// Vertical offset of the [Transform] directly around [text].
double sinkOf(WidgetTester t, String text) => t
    .widget<Transform>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Transform))
          .first,
    )
    .transform
    .getTranslation()
    .y;

void main() {
  testWidgets('a new step lights its tick, holds, settles and sinks the cap', (
    t,
  ) async {
    var value = .5;
    await host(t, slider(() => value, (v) => value = v));
    await t.tap(find.byType(DetentSlider));
    await t.pumpAndSettle();
    expect(click(t).glow, 0);

    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(value, closeTo(.6, 1e-9));
    // At once: lit and reaching, before the cap has started to sink.
    expect(click(t).ticks, [6]);
    expect(click(t).glow, 1);
    expect(click(t).reach, 1);

    // The cap sinks over Press...
    await t.pump(DetentDuration.press);
    expect(click(t).sink[0], closeTo(1, .01));
    expect(click(t).sink[1], 0);
    // ...the tick holds through Hover...
    await t.pump(DetentDuration.hover - DetentDuration.press - ms);
    expect(click(t).glow, 1);
    // ...then settles over Selection while the cap comes back over Release.
    await t.pump(const Duration(milliseconds: 60));
    expect(click(t).glow, inExclusiveRange(0, 1));
    await t.pump(DetentDuration.selection);
    await t.pump();
    expect(click(t).glow, 0);
    expect(click(t).sink[0], 0);
  });

  testWidgets('a jump lights only the destination, never the steps passed', (
    t,
  ) async {
    var value = .2;
    await host(t, slider(() => value, (v) => value = v));
    await t.tap(find.byType(DetentSlider));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.end);
    await t.pump();
    expect(value, 1);
    expect(click(t).ticks, [10]);
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 16));
      expect(click(t).ticks, anyOf(isEmpty, [10]));
    }
  });

  testWidgets('a host update lights its destination too', (t) async {
    var value = .0;
    late StateSetter set;
    await host(
      t,
      SizedBox(
        width: 300,
        child: StatefulBuilder(
          builder: (ctx, s) {
            set = s;
            return DetentSlider(value: value, divisions: 4, onChanged: (_) {});
          },
        ),
      ),
    );
    set(() => value = .75);
    await t.pump();
    expect(click(t).ticks, [3]);
  });

  testWidgets('a fast drag lights at most one tick per frame', (t) async {
    var value = .0;
    await host(t, slider(() => value, (v) => value = v, divisions: 20));
    final g = await t.startGesture(
      t.getTopLeft(find.byType(DetentSlider)) + const Offset(30, 32),
    );
    await g.moveBy(const Offset(20, 0));
    await t.pump();
    // Cross many steps between two frames.
    await g.moveBy(const Offset(60, 0));
    await g.moveBy(const Offset(60, 0));
    await t.pump();
    expect(click(t).ticks, hasLength(1));
    // The drawing still follows the finger directly.
    final drawn = t
        .widget<DetentControlSkin>(find.byType(DetentControlSkin))
        .state
        .value;
    expect(drawn, closeTo(value, 1e-9));
    await g.up();
    await t.pumpAndSettle();
  });

  testWidgets('a continuous slider gives no step feedback', (t) async {
    var value = .5;
    await host(t, slider(() => value, (v) => value = v, divisions: null));
    await t.tap(find.byType(DetentSlider));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect(value, isNot(.5));
    expect(click(t).glow, 0);
    expect(click(t).sink, [0, 0]);
  });

  testWidgets('reduced motion keeps the lit color, switched, and no motion', (
    t,
  ) async {
    var value = .5;
    await host(
      t,
      slider(() => value, (v) => value = v),
      motion: DetentMotion.reduced,
    );
    await t.tap(find.byType(DetentSlider));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(click(t).glow, 1);
    expect(click(t).reach, 0);
    expect(click(t).sink, [0, 0]);
    // Still fully lit late in the settle, then off at once.
    await t.pump(const Duration(milliseconds: 180));
    expect(click(t).glow, 1);
    await t.pump(const Duration(milliseconds: 20));
    await t.pump();
    expect(click(t).glow, 0);
  });

  testWidgets('a range slider sinks only the thumb and readout that moved', (
    t,
  ) async {
    var values = const DetentRangeValues(20, 60);
    await host(
      t,
      SizedBox(
        width: 300,
        child: StatefulBuilder(
          builder: (ctx, s) => DetentRangeSlider(
            values: values,
            max: 100,
            divisions: 10,
            onChanged: (v) => s(() => values = v),
          ),
        ),
      ),
    );
    // Tab to the upper thumb.
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(values.end, 70);
    expect(click(t).ticks, [7]);
    await t.pump(DetentDuration.press);
    expect(click(t).sink[0], 0);
    expect(click(t).sink[1], closeTo(1, .01));
    expect(sinkOf(t, '上限 70.0'), closeTo(DetentClick.depth, .01));
    expect(sinkOf(t, '下限 20.0'), 0);
    await t.pumpAndSettle();
    expect(sinkOf(t, '上限 70.0'), 0);
  });

  testWidgets('a stepped knob snaps, moves a step per key and sinks', (
    t,
  ) async {
    double value = 50;
    await host(
      t,
      StatefulBuilder(
        builder: (context, set) => DetentRotaryKnob(
          value: value,
          divisions: 8,
          onChanged: (v) => set(() => value = v),
        ),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    expect(value, 62.5);
    await t.pump(DetentDuration.press);
    expect(sinkOf(t, '63'), closeTo(DetentClick.depth, .01));
    await t.pumpAndSettle();
    expect(sinkOf(t, '63'), 0);

    // A drag snaps to the steps.
    final g = await t.startGesture(t.getCenter(find.byType(DetentRotaryKnob)));
    await g.moveBy(const Offset(0, -15));
    await t.pump();
    expect((value - 50) % 12.5, 0);
    await g.up();
    await t.pumpAndSettle();
  });

  testWidgets('a continuous knob does not sink', (t) async {
    double value = 50;
    await host(
      t,
      StatefulBuilder(
        builder: (context, set) => DetentRotaryKnob(
          value: value,
          onChanged: (v) => set(() => value = v),
        ),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    await t.pump(DetentDuration.press);
    expect(value, 51);
    expect(sinkOf(t, '51'), 0);
  });

  testWidgets('the feedback paints in high contrast and dark', (t) async {
    var value = .5;
    await host(t, slider(() => value, (v) => value = v), highContrast: true);
    await t.tap(find.byType(DetentSlider));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect(click(t).glow, 1);
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();
  });
}
