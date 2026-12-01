import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// DESIGN_SYSTEM.md §5.12: one OKLCH neutral scale, the bg.inset / state.hover
// roles, and recessed display windows.

Widget host(Widget child, {bool dark = false, bool high = false}) => DetentApp(
  themeMode: dark ? DetentThemeMode.dark : DetentThemeMode.light,
  highContrast: high,
  motion: DetentMotion.reduced,
  home: DetentBox(body: Center(child: child)),
);

void main() {
  test('backgrounds come from the neutral scale', () {
    final light = DetentThemeData(brightness: Brightness.light);
    expect(light.canvas, DetentTokens.primitive_color_neutral_100);
    expect(light.raised, DetentTokens.primitive_color_neutral_50);
    expect(light.inset, DetentTokens.primitive_color_neutral_200);
    expect(light.hover, DetentTokens.primitive_color_neutral_200);
    expect(light.display, DetentTokens.primitive_color_neutral_900);

    final dark = DetentThemeData(brightness: Brightness.dark);
    expect(dark.canvas, DetentTokens.primitive_color_neutral_950);
    expect(dark.raised, DetentTokens.primitive_color_neutral_800);
    expect(dark.inset, DetentTokens.primitive_color_neutral_850);
    expect(dark.display, DetentTokens.primitive_color_neutral_1000);

    expect(light.accent, DetentTokens.primitive_color_yellow_base);
    expect(light.success, DetentTokens.primitive_color_green_light);
    expect(dark.success, DetentTokens.primitive_color_green_dark);
  });

  test('the neutral scale gets darker step by step', () {
    final scale = [
      DetentTokens.primitive_color_neutral_0,
      DetentTokens.primitive_color_neutral_100,
      DetentTokens.primitive_color_neutral_300,
      DetentTokens.primitive_color_neutral_500,
      DetentTokens.primitive_color_neutral_700,
      DetentTokens.primitive_color_neutral_900,
      DetentTokens.primitive_color_neutral_1000,
    ];
    for (var i = 1; i < scale.length; i++) {
      expect(
        scale[i].computeLuminance(),
        lessThan(scale[i - 1].computeLuminance()),
      );
    }
  });

  testWidgets('a display window is recessed with a 6px corner', (t) async {
    await t.pumpWidget(host(const DetentDisplayWindow(child: Text('-12 dB'))));
    final theme = DetentTheme.of(t.element(find.text('-12 dB')));
    final box = t.widget<Container>(
      find.descendant(
        of: find.byType(DetentDisplayWindow),
        matching: find.byType(Container),
      ),
    );
    final d = box.decoration! as BoxDecoration;
    expect(d.color, theme.display);
    expect(d.borderRadius, BorderRadius.circular(DetentRadius.control));
    expect(DetentRadius.control, 6);
    expect(d.border, isNull);
    final paint = t.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(DetentDisplayWindow),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(paint.foregroundPainter, isNotNull);
  });

  testWidgets('high contrast outlines the display window instead of shading', (
    t,
  ) async {
    await t.pumpWidget(
      host(const DetentDisplayWindow(child: Text('-12 dB')), high: true),
    );
    final theme = DetentTheme.of(t.element(find.text('-12 dB')));
    final box = t.widget<Container>(
      find.descendant(
        of: find.byType(DetentDisplayWindow),
        matching: find.byType(Container),
      ),
    );
    final border = (box.decoration! as BoxDecoration).border! as Border;
    expect(border.top.color, theme.controlBorder);
    final paint = t.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(DetentDisplayWindow),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(paint.foregroundPainter, isNull);
  });

  testWidgets('meter and task status read out in display windows', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DetentMeter(value: 40, active: false),
              DetentTaskStatus(state: DetentTaskState.idle, label: '書き出し'),
            ],
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(DetentMeter),
        matching: find.byType(DetentDisplayWindow),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(DetentTaskStatus),
        matching: find.byType(DetentDisplayWindow),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the split view strip is unfilled', (t) async {
    await t.pumpWidget(
      host(
        const SizedBox(
          width: 640,
          height: 200,
          child: DetentSplitView(
            leading: Text('一覧'),
            trailing: Text('詳細'),
            initialExtent: 160,
          ),
        ),
      ),
    );
    final strips = t
        .widgetList<Container>(
          find.descendant(
            of: find.byType(DetentSplitView),
            matching: find.byType(Container),
          ),
        )
        .where((c) => c.decoration is BoxDecoration);
    expect(strips, isNotEmpty);
    for (final c in strips) {
      expect((c.decoration! as BoxDecoration).color, isNull);
    }
  });
  for (final (dark, high) in [
    (false, false),
    (true, false),
    (false, true),
    (true, true),
  ]) {
    testWidgets('task status detail reads on its display window '
        '(dark: $dark, high contrast: $high)', (t) async {
      await t.pumpWidget(
        host(
          const SizedBox(
            width: 360,
            child: DetentTaskStatus(
              state: DetentTaskState.running,
              label: '書き出し',
              detail: '17 / 25 files',
            ),
          ),
          dark: dark,
          high: high,
        ),
      );
      final theme = DetentTheme.of(t.element(find.text('17 / 25 files')));
      final style = t.widget<Text>(find.text('17 / 25 files')).style!;
      double ratio(Color a, Color b) {
        final x = a.computeLuminance(), y = b.computeLuminance();
        return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
      }

      expect(ratio(style.color!, theme.display), greaterThanOrEqualTo(4.5));
    });
  }

  test('perforation holes come from the neutral scale', () {
    expect(
      DetentTokens.perforation_color_light_default,
      DetentTokens.primitive_color_neutral_650,
    );
    expect(
      DetentTokens.perforation_color_dark_default,
      DetentTokens.primitive_color_neutral_1000,
    );
  });
}
