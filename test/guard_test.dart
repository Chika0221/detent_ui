import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';

// Safety covers (DESIGN_SYSTEM.md §5.20): a hatched cover over one
// irreversible action, opened by a first press and closed again after.

Future<void> host(
  WidgetTester t,
  Widget child, {
  DetentMotion motion = DetentMotion.full,
  bool dark = false,
  bool highContrast = false,
  double textScale = 1,
}) => t.pumpWidget(
  DetentApp(
    themeMode: dark ? DetentThemeMode.dark : DetentThemeMode.light,
    highContrast: highContrast,
    motion: motion,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(800, 600),
        textScaler: TextScaler.linear(textScale),
      ),
      child: DetentBox(body: child),
    ),
  ),
);

/// A row with a guarded delete and a plain button before and after it.
class _Row extends StatefulWidget {
  const _Row();
  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  int deleted = 0;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          DetentButton(key: const Key('before'), label: '前', onPressed: () {}),
          DetentGuard(
            label: 'take_03.wav の削除',
            child: DetentButton(
              key: const Key('delete'),
              label: '削除',
              variant: DetentButtonVariant.danger,
              onPressed: () => setState(() => deleted++),
            ),
          ),
          DetentButton(key: const Key('after'), label: '後', onPressed: () {}),
          Text('削除 $deleted 回'),
        ],
      ),
    ),
  );
}

Finder get cover => find.bySemanticsLabel('take_03.wav の削除 を守るカバー');
Finder get delete => find.byKey(const Key('delete'));
FocusNode? get focused => FocusManager.instance.primaryFocus;

bool deleteFocused(WidgetTester t) {
  final node = focused;
  if (node == null || node.context == null) return false;
  return find
      .descendant(of: delete, matching: find.byWidget(node.context!.widget))
      .evaluate()
      .isNotEmpty;
}

bool coverFocused() => focused?.debugLabel == 'DetentGuard cover';

Future<void> tabTo(WidgetTester t, String key) async {
  await t.tap(find.byKey(Key(key)));
  await t.pump();
  // Pointer presses do not focus a DetentButton; Tab from the start does.
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump();
}

SemanticsNode coverNode(WidgetTester t) => t.getSemantics(cover);

void main() {
  testWidgets('closed: the button is hidden from focus and semantics', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await host(t, const _Row());
    expect(cover, findsOneWidget);
    expect(find.bySemanticsLabel('削除'), findsNothing);
    final data = coverNode(t).getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isExpanded, Tristate.isFalse);
    // Tab goes from the button before, to the cover, to the button after.
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(coverFocused(), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(deleteFocused(t), isFalse);
    expect(
      focused?.context?.findAncestorWidgetOfExactType<DetentButton>()?.key,
      const Key('after'),
    );
    // A press where the button would be hits the cover, not the button.
    await t.tapAt(t.getCenter(delete));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('削除 0 回'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('pressing the cover opens it and focuses the button; a second '
      'press runs the action and closes it', (t) async {
    final handle = t.ensureSemantics();
    await host(t, const _Row());
    await t.tap(cover);
    await t.pump();
    expect(deleteFocused(t), isTrue);
    expect(
      coverNode(t).getSemanticsData().flagsCollection.isExpanded,
      Tristate.isTrue,
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('削除'), findsOneWidget);
    await t.tap(delete);
    await t.pump();
    expect(find.text('削除 1 回'), findsOneWidget);
    expect(
      coverNode(t).getSemanticsData().flagsCollection.isExpanded,
      Tristate.isFalse,
    );
    // Closing, the button leaves focus and semantics at once (§9).
    expect(find.bySemanticsLabel('削除'), findsNothing);
    await t.pump(const Duration(milliseconds: 200));
    expect(coverFocused(), isTrue);
    handle.dispose();
  });

  testWidgets('Enter and Space on the cover open it', (t) async {
    await host(t, const _Row());
    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(coverFocused(), isTrue);
      await t.sendKeyEvent(key);
      await t.pump();
      expect(deleteFocused(t), isTrue, reason: '$key');
      await t.pump(const Duration(milliseconds: 200));
      // Enter on the button deletes and returns focus to the cover.
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(coverFocused(), isTrue, reason: '$key');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pump();
    }
    expect(find.text('削除 2 回'), findsOneWidget);
  });

  testWidgets('Escape closes and returns focus to the cover', (t) async {
    await host(t, const _Row());
    await t.tap(cover);
    await t.pump(const Duration(milliseconds: 200));
    expect(deleteFocused(t), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(coverFocused(), isTrue);
    expect(find.text('削除 0 回'), findsOneWidget);
    // The button is covered again.
    await t.tapAt(t.getCenter(delete));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('削除 0 回'), findsOneWidget);
    expect(deleteFocused(t), isTrue, reason: 'that press opened it again');
  });

  testWidgets('focus leaving the frame closes it', (t) async {
    await host(t, const _Row());
    await t.tap(cover);
    await t.pump(const Duration(milliseconds: 200));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(deleteFocused(t), isFalse);
    expect(find.bySemanticsLabel('削除'), findsNothing);
    await t.tapAt(t.getCenter(delete));
    await t.pump();
    expect(find.text('削除 0 回'), findsOneWidget);
  });

  testWidgets('a press outside the frame closes it', (t) async {
    await host(t, const _Row());
    await t.tap(cover);
    await t.pump(const Duration(milliseconds: 200));
    await t.tapAt(const Offset(700, 500));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    await t.tapAt(t.getCenter(delete));
    await t.pump();
    expect(find.text('削除 0 回'), findsOneWidget);
  });

  testWidgets('slides up by its own height into the rim over 160ms, '
      'decelerating; closing accelerates', (t) async {
    await host(t, const _Row());
    final plate = find.descendant(
      of: find.byType(DetentGuard),
      matching: find.byType(FractionalTranslation),
    );
    double y() => t.widget<FractionalTranslation>(plate).translation.dy;
    expect(y(), 0);
    await t.tap(cover);
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final quarter = -y();
    // easing.exit flipped: well past a quarter of the way after a quarter.
    expect(quarter, greaterThan(.3));
    await t.pump(const Duration(milliseconds: 130));
    expect(plate, findsNothing, reason: 'fully open, the cover is gone');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    // Closing starts slowly from the rim.
    expect(-y(), greaterThan(.85));
    await t.pump(const Duration(milliseconds: 130));
    expect(y(), 0);
  });

  testWidgets('with reduced motion the cover switches at once', (t) async {
    await host(t, const _Row(), motion: DetentMotion.reduced);
    await t.tap(cover);
    await t.pump();
    await t.pump();
    expect(
      find.descendant(
        of: find.byType(DetentGuard),
        matching: find.byType(FractionalTranslation),
      ),
      findsNothing,
    );
    await t.tap(delete);
    await t.pump();
    await t.pump();
    expect(find.text('削除 1 回'), findsOneWidget);
  });

  testWidgets('frame, rim and cover use the existing roles; never yellow', (
    t,
  ) async {
    await host(t, const _Row());
    final theme = DetentTheme.of(t.element(find.byType(DetentBox)));
    final face = find.descendant(
      of: find.byType(DetentGuard),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color == theme.raised,
      ),
    );
    expect(face, findsOneWidget);
    final box = t.widget<Container>(face).decoration! as BoxDecoration;
    expect((box.border! as Border).top.color, theme.controlBorder);
    expect(
      box.borderRadius,
      const BorderRadius.vertical(bottom: Radius.circular(7)),
    );
    expect(find.byType(DetentHatch), findsOneWidget);
    expect(find.text('カバーを開く').hitTestable(), findsOneWidget);
    final paints = t
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(DetentGuard),
            matching: find.byType(CustomPaint),
          ),
        )
        .toList();
    expect(paints.any((p) => p.foregroundPainter != null), isTrue);
    // The frame keeps 10px around the button and the 3px rim on top.
    final guard = t.getRect(find.byType(DetentGuard));
    final button = t.getRect(delete);
    // Sideways at least 10px, more when the cover text is wider.
    expect(button.left - guard.left, greaterThanOrEqualTo(11));
    expect(button.left - guard.left, guard.right - button.right);
    expect(button.top - guard.top, 13);
    expect(guard.bottom - button.bottom, 11);
    expect(theme.accent, isNot(theme.controlBorder));
  });

  testWidgets('the cover text can be changed', (t) async {
    await host(
      t,
      Center(
        child: DetentGuard(
          label: '初期化',
          coverLabel: '開いて初期化',
          child: DetentButton(
            label: '初期化',
            variant: DetentButtonVariant.danger,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.text('開いて初期化').hitTestable(), findsOneWidget);
  });

  testWidgets('readable in dark, high contrast and with 200% text', (t) async {
    for (final dark in [false, true]) {
      for (final high in [false, true]) {
        await host(
          t,
          const _Row(),
          dark: dark,
          highContrast: high,
          textScale: 2,
        );
        await t.tap(cover);
        await t.pump(const Duration(milliseconds: 200));
        expect(t.takeException(), isNull, reason: 'dark=$dark high=$high');
        await t.tap(delete);
        await t.pump(const Duration(milliseconds: 200));
        expect(t.takeException(), isNull, reason: 'dark=$dark high=$high');
      }
    }
  });

  testWidgets('a guard whose row is removed by its action goes cleanly', (
    t,
  ) async {
    await host(t, const _Removable());
    await t.tap(find.bySemanticsLabel('行の削除 を守るカバー'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text('削除'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(DetentGuard), findsNothing);
    expect(t.takeException(), isNull);
  });
}

class _Removable extends StatefulWidget {
  const _Removable();
  @override
  State<_Removable> createState() => _RemovableState();
}

class _RemovableState extends State<_Removable> {
  bool shown = true;
  @override
  Widget build(BuildContext context) => Center(
    child: shown
        ? DetentGuard(
            label: '行の削除',
            child: DetentButton(
              label: '削除',
              variant: DetentButtonVariant.danger,
              onPressed: () => setState(() => shown = false),
            ),
          )
        : const Text('消えました'),
  );
}
