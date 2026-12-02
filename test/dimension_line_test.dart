import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';

// The dimension line (DESIGN_SYSTEM.md §5.17): while a width changes, a
// drawing's dimension line shows it.

Future<void> host(
  WidgetTester t,
  Widget child, {
  DetentMotion motion = DetentMotion.full,
  DetentThemeMode mode = DetentThemeMode.light,
}) => t.pumpWidget(
  DetentApp(
    themeMode: mode,
    motion: motion,
    home: DetentBox(body: child),
  ),
);

DetentThemeData themeOf(WidgetTester t) =>
    DetentTheme.of(t.element(find.byType(DetentBox)));

Widget split({
  String Function(double)? extentLabel,
  bool showDimension = true,
  Widget leading = const SizedBox.expand(),
}) => Center(
  child: SizedBox(
    width: 800,
    height: 300,
    child: DetentSplitView(
      leading: leading,
      trailing: const SizedBox.expand(),
      minLeading: 160,
      minTrailing: 300,
      extentLabel: extentLabel,
      showDimension: showDimension,
    ),
  ),
);

final line = find.byType(DetentDimensionLine);
final grip = find.byType(DetentGrip);

double opacity(WidgetTester t) => t
    .widget<AnimatedOpacity>(
      find.ancestor(of: line, matching: find.byType(AnimatedOpacity)),
    )
    .opacity;

Future<void> focusBoundary(WidgetTester t) async {
  Focus.of(t.element(grip)).requestFocus();
  await t.pump();
}

void main() {
  group('DetentDimensionLine', () {
    testWidgets('a 1px ink line with 11px terminals and a knocked-out figure', (
      t,
    ) async {
      await host(
        t,
        const Center(
          child: SizedBox(width: 200, child: DetentDimensionLine(label: '200')),
        ),
      );
      final ink = themeOf(t).ink;
      expect(t.getSize(line).width, 200);
      expect(
        find.descendant(of: line, matching: find.byType(CustomPaint)).first,
        paints
          ..line(color: ink, strokeWidth: 1)
          ..line(color: ink, strokeWidth: 1)
          ..line(color: ink, strokeWidth: 1),
      );
      final text = t.widget<Text>(find.text('200'));
      expect(text.style!.color, ink);
      expect(
        text.style!.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      final knockout = t.widget<DecoratedBox>(
        find.ancestor(
          of: find.text('200'),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((knockout.decoration as BoxDecoration).color, themeOf(t).canvas);
    });

    testWidgets('limits read 最小 / 最大 in status.warning', (t) async {
      await host(
        t,
        const Center(
          child: SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DetentDimensionLine(
                  label: '160',
                  limit: DetentDimensionLimit.min,
                ),
                DetentDimensionLine(
                  label: '320',
                  limit: DetentDimensionLimit.max,
                ),
              ],
            ),
          ),
        ),
      );
      final warning = themeOf(t).warning;
      expect(t.widget<Text>(find.text('最小 160')).style!.color, warning);
      expect(t.widget<Text>(find.text('最大 320')).style!.color, warning);
    });

    testWidgets('a vertical line fills the height', (t) async {
      await host(
        t,
        const Center(
          child: SizedBox(
            height: 120,
            child: DetentDimensionLine(label: '120', axis: Axis.vertical),
          ),
        ),
      );
      expect(t.getSize(line).height, 120);
      expect(t.takeException(), isNull);
    });

    testWidgets('it ignores the pointer and is left out of semantics', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      var taps = 0;
      await host(
        t,
        Center(
          child: SizedBox(
            width: 200,
            height: 60,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                  ),
                ),
                const Center(child: DetentDimensionLine(label: '200')),
              ],
            ),
          ),
        ),
      );
      await t.tapAt(t.getCenter(find.text('200')));
      expect(taps, 1);
      expect(find.bySemanticsLabel('200'), findsNothing);
      semantics.dispose();
    });
  });

  group('DetentSplitView', () {
    testWidgets('the line shows while dragging and fades 600ms after', (
      t,
    ) async {
      await host(t, split());
      expect(line, findsNothing);

      final g = await t.startGesture(t.getCenter(grip));
      await g.moveBy(const Offset(20, 0));
      await g.moveBy(const Offset(20, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(line, findsOneWidget);
      expect(opacity(t), 1);
      final panel = t.getSize(find.byType(ClipRect).first).width;
      expect(t.getSize(line).width, panel);
      expect(find.text('${panel.round()}'), findsOneWidget);

      // Held still: it stays however long the pointer is down.
      await t.pump(const Duration(seconds: 2));
      expect(opacity(t), 1);

      await g.up();
      await t.pump(const Duration(milliseconds: 500));
      expect(opacity(t), 1);
      await t.pump(const Duration(milliseconds: 150));
      expect(opacity(t), 0);
      await t.pumpAndSettle();
      expect(line, findsNothing);
    });

    testWidgets('keys show it; each press restarts the 600ms', (t) async {
      await host(t, split());
      await focusBoundary(t);
      expect(line, findsNothing);

      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(find.text('256'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 400));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('272'), findsOneWidget);
      expect(opacity(t), 1);
      await t.pump(const Duration(milliseconds: 250));
      expect(opacity(t), 0);
      await t.pumpAndSettle();
      expect(line, findsNothing);
    });

    testWidgets('at the limits the figure reads 最小 / 最大', (t) async {
      await host(t, split());
      await focusBoundary(t);
      await t.sendKeyEvent(LogicalKeyboardKey.home);
      await t.pump();
      expect(find.text('最小 160'), findsOneWidget);
      expect(
        t.widget<Text>(find.text('最小 160')).style!.color,
        themeOf(t).warning,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.pump();
      // 800 − 300 − 12px handle.
      expect(find.text('最大 488'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      expect(t.widget<Text>(find.text('472')).style!.color, themeOf(t).ink);
    });

    testWidgets('reduced motion shows and hides it at once', (t) async {
      await host(t, split(), motion: DetentMotion.reduced);
      await focusBoundary(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(opacity(t), 1);
      expect(
        t
            .widget<AnimatedOpacity>(
              find.ancestor(of: line, matching: find.byType(AnimatedOpacity)),
            )
            .duration,
        Duration.zero,
      );
      await t.pump(const Duration(milliseconds: 600));
      await t.pump();
      expect(line, findsNothing);
    });

    testWidgets('extentLabel formats both the line and the semantic value', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await host(t, split(extentLabel: (v) => '${(v / 8).round()} 列'));
      final node = t.getSemantics(find.bySemanticsLabel('パネルの幅'));
      expect(node.value, '30 列');
      expect(node.increasedValue, '32 列');
      expect(node.decreasedValue, '28 列');
      await focusBoundary(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(find.text('32 列'), findsOneWidget);
      // The line itself is not read: only the boundary carries the value.
      expect(find.bySemanticsLabel('32 列'), findsNothing);
      semantics.dispose();
    });

    testWidgets('showDimension: false never shows it', (t) async {
      await host(t, split(showDimension: false));
      await focusBoundary(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(line, findsNothing);
      await t.drag(grip, const Offset(40, 0));
      await t.pump();
      expect(line, findsNothing);
    });

    testWidgets('the panel under the line keeps taking the pointer', (t) async {
      var taps = 0;
      await host(
        t,
        split(
          leading: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      );
      await focusBoundary(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      await t.tapAt(t.getCenter(find.text('256')));
      expect(taps, 1);
    });

    testWidgets('renders in every theme at 200% text', (t) async {
      for (final mode in DetentThemeMode.values) {
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: DetentApp(
              themeMode: mode,
              motion: DetentMotion.full,
              home: DetentBox(body: split()),
            ),
          ),
        );
        await focusBoundary(t);
        await t.sendKeyEvent(LogicalKeyboardKey.home);
        await t.pump();
        expect(find.text('最小 160'), findsOneWidget);
        expect(t.takeException(), isNull, reason: '$mode');
      }
    });
  });
}
