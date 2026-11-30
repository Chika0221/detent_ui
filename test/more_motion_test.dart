import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';
import 'package:detent_ui/src/controls/control_skin.dart';
import 'package:detent_ui/src/feedback/loop.dart';

Future<void> host(
  WidgetTester t,
  Widget child, {
  DetentMotion motion = DetentMotion.full,
}) => t.pumpWidget(
  DetentApp(
    motion: motion,
    home: DetentBox(body: Center(child: child)),
  ),
);

const mid = Duration(milliseconds: 40);

void main() {
  testWidgets('row hover eases its fill; the focus ring is not animated', (
    t,
  ) async {
    await host(t, const DetentTile(title: Text('行'), onTap: _noop));
    final fills = t.widgetList<AnimatedContainer>(
      find.descendant(
        of: find.byType(DetentTile),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(fills.map((f) => f.duration), contains(DetentDuration.hover));
    // The focus ring sits in a plain DecoratedBox in front of the fill.
    expect(
      t
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(DetentTile),
              matching: find.byType(DecoratedBox),
            ),
          )
          .any((d) => d.position == DecorationPosition.foreground),
      isTrue,
    );
  });

  testWidgets('a split view panel slides shut and open', (t) async {
    var collapsed = false;
    late StateSetter set;
    await t.pumpWidget(
      DetentApp(
        motion: DetentMotion.full,
        home: StatefulBuilder(
          builder: (ctx, s) {
            set = s;
            return DetentSplitView(
              collapsed: collapsed,
              onCollapsedChanged: (v) => s(() => collapsed = v),
              leading: const Text('左'),
              trailing: const Text('右'),
            );
          },
        ),
      ),
    );
    double panel() => t.getSize(find.byType(ClipRect).first).width;
    expect(panel(), 240);
    set(() => collapsed = true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(panel(), inExclusiveRange(0, 240));
    await t.pumpAndSettle();
    expect(find.text('左'), findsNothing);
    set(() => collapsed = false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(panel(), inExclusiveRange(0, 240));
    await t.pumpAndSettle();
    expect(panel(), 240);
  });

  testWidgets('a field error grows in and shrinks out', (t) async {
    String? error;
    late StateSetter set;
    await host(
      t,
      StatefulBuilder(
        builder: (ctx, s) {
          set = s;
          return SizedBox(
            width: 240,
            child: DetentFormField(
              label: '名前',
              error: error,
              child: const SizedBox(height: 40),
            ),
          );
        },
      ),
    );
    double reveal() => t.getSize(find.byType(DetentReveal)).height;
    final closed = reveal();
    set(() => error = '必須です');
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    final growing = reveal();
    await t.pumpAndSettle();
    final open = reveal();
    expect(growing, inExclusiveRange(closed, open));

    set(() => error = null);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    // The message stays while it shrinks away.
    expect(find.text('必須です'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('必須です'), findsNothing);
    expect(reveal(), closed);
  });

  testWidgets('tree rows grow open and shrink away; keys skip them', (t) async {
    var expanded = <String>{};
    late StateSetter set;
    await host(
      t,
      SizedBox(
        width: 240,
        height: 300,
        child: StatefulBuilder(
          builder: (ctx, s) {
            set = s;
            return DetentTreeView<String>(
              nodes: const [
                DetentTreeNode(
                  id: 'a',
                  label: '親',
                  children: [DetentTreeNode(id: 'b', label: '子')],
                ),
                DetentTreeNode(id: 'c', label: '隣'),
              ],
              expanded: expanded,
              selected: const {},
              onExpandedChanged: (v) => s(() => expanded = v),
              onSelectionChanged: (_) {},
            );
          },
        ),
      ),
    );
    final full = t.getSize(find.byType(DetentTile).first).height;
    set(() => expanded = {'a'});
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    double child() => t
        .getSize(
          find.ancestor(
            of: find.text('子'),
            matching: find.byType(DetentReveal),
          ),
        )
        .height;
    expect(child(), inExclusiveRange(0, full));
    await t.pumpAndSettle();
    expect(child(), closeTo(full, .5));

    set(() => expanded = {});
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(find.text('子'), findsOneWidget);
    expect(child(), inExclusiveRange(0, full));
    // Moving down from the parent skips the row on its way out.
    await t.tap(find.text('親'));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      find.descendant(
        of: find.byElementPredicate((e) => e == focused),
        matching: find.text('隣'),
      ),
      findsOneWidget,
      reason: 'the leaving child row must not take focus',
    );
    await t.pumpAndSettle();
    expect(find.text('子'), findsNothing);
  });

  testWidgets('the shortcut recorder lamp breathes only while recording', (
    t,
  ) async {
    await host(
      t,
      SizedBox(
        width: 360,
        child: DetentShortcutRecorder(value: null, onChanged: (_) {}),
      ),
    );
    final lamp = find.byType(DetentSelectionLamp);
    expect(t.widget<DetentSelectionLamp>(lamp).lit, isFalse);
    expect(find.byType(DetentLoop), findsNothing);
    await t.tap(find.text('記録を開始'));
    await t.pump();
    expect(t.widget<DetentSelectionLamp>(lamp).lit, isTrue);
    double opacity() => t
        .widget<Opacity>(
          find.descendant(of: lamp, matching: find.byType(Opacity)).first,
        )
        .opacity;
    // The loop starts after the frame; its clock starts on the next one.
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 800));
    expect(opacity(), lessThan(.5));
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    expect(t.widget<DetentSelectionLamp>(lamp).lit, isFalse);
  });

  testWidgets('a slider glides on key steps but follows a drag directly', (
    t,
  ) async {
    var value = .2;
    await host(
      t,
      SizedBox(
        width: 300,
        child: StatefulBuilder(
          builder: (ctx, s) => DetentSlider(
            value: value,
            divisions: 10,
            onChanged: (v) => s(() => value = v),
          ),
        ),
      ),
    );
    double drawn() =>
        t.widget<DetentControlSkin>(find.byType(DetentControlSkin)).state.value;
    await t.tap(find.byType(DetentSlider));
    await t.pumpAndSettle();
    final start = drawn();
    await t.sendKeyEvent(LogicalKeyboardKey.end);
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect(value, 1);
    expect(drawn(), inExclusiveRange(start, 1));
    await t.pumpAndSettle();
    expect(drawn(), 1);

    final gesture = await t.startGesture(
      t.getTopLeft(find.byType(DetentSlider)) + const Offset(150, 32),
    );
    await gesture.moveBy(const Offset(-40, 0));
    await t.pump();
    await gesture.moveBy(const Offset(-40, 0));
    await t.pump();
    // While dragging, the drawing is the value with no easing.
    expect(drawn(), closeTo(value, 1e-9));
    await gesture.up();
    await t.pumpAndSettle();
  });

  testWidgets('progress fills between real values instead of jumping', (
    t,
  ) async {
    var value = .2;
    late StateSetter set;
    await host(
      t,
      SizedBox(
        width: 240,
        child: StatefulBuilder(
          builder: (ctx, s) {
            set = s;
            return DetentProgress(value: value);
          },
        ),
      ),
    );
    double drawn() =>
        (t
                        .widget<CustomPaint>(
                          find.descendant(
                            of: find.byType(DetentProgress),
                            matching: find.byType(CustomPaint),
                          ),
                        )
                        .painter
                    as dynamic)
                .value
            as double;
    set(() => value = .6);
    await t.pump();
    await t.pump(mid);
    expect(drawn(), inExclusiveRange(.2, .6));
    expect(
      t.getSemantics(find.byType(DetentProgress)).value,
      '60%',
      reason: 'the announced value is always the real one',
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(drawn(), closeTo(.6, 1e-9));
  });

  testWidgets('with reduced motion all of these change at once', (t) async {
    String? error = 'x';
    late StateSetter set;
    await host(
      t,
      StatefulBuilder(
        builder: (ctx, s) {
          set = s;
          return SizedBox(
            width: 240,
            child: DetentFormField(
              label: '名前',
              error: error,
              child: const SizedBox(height: 40),
            ),
          );
        },
      ),
      motion: DetentMotion.reduced,
    );
    set(() => error = null);
    await t.pump();
    await t.pump();
    expect(find.text('x'), findsNothing);
  });
}

void _noop() {}
