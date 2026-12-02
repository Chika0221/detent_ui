import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';

// Revision marks (DESIGN_SYSTEM.md §5.19): numbered triangles in the margin
// of the fields changed since the last save, each one a revert button.

Future<void> host(
  WidgetTester t,
  Widget child, {
  DetentMotion motion = DetentMotion.full,
}) => t.pumpWidget(
  DetentApp(
    themeMode: DetentThemeMode.light,
    motion: motion,
    home: DetentBox(body: child),
  ),
);

DetentThemeData themeOf(WidgetTester t) =>
    DetentTheme.of(t.element(find.byType(DetentBox)));

/// Two fields with saved values, numbered in the order they change.
class _Form extends StatefulWidget {
  const _Form({this.notes = false});
  final bool notes;
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  static const savedName = 'master', savedFolder = 'Exports';
  final revisions = DetentRevisions<String>();
  late final name = TextEditingController(text: savedName)
    ..addListener(() => setState(() => _note('name')));
  late final folder = TextEditingController(text: savedFolder)
    ..addListener(() => setState(() => _note('folder')));
  final nameFocus = FocusNode(), folderFocus = FocusNode();

  void _note(String key) => revisions.note(
    key,
    changed: key == 'name'
        ? name.text != savedName
        : folder.text != savedFolder,
  );

  @override
  void dispose() {
    name.dispose();
    folder.dispose();
    nameFocus.dispose();
    folderFocus.dispose();
    super.dispose();
  }

  Widget field(
    String key,
    String label,
    TextEditingController c,
    FocusNode f, {
    String? note,
  }) {
    Widget control = DetentTextField(
      key: Key(key),
      controller: c,
      focusNode: f,
      semanticLabel: label,
    );
    if (note != null) {
      control = DetentAnnotated(number: 1, note: note, child: control);
    }
    return DetentRevisionMark(
      key: Key('$key-mark'),
      revision: revisions.numberOf(key),
      label: label,
      onRevert: () => c.text = key == 'name' ? savedName : savedFolder,
      child: DetentFormField(label: label, child: control),
    );
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 640,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field(
            'name',
            '名前',
            name,
            nameFocus,
            note: widget.notes ? '拡張子は形式から付きます' : null,
          ),
          const SizedBox(height: 20),
          field('folder', '保存先', folder, folderFocus),
          Text('改訂 ${revisions.length} 件'),
        ],
      ),
    ),
  );
}

Finder markOf(String key) => find.descendant(
  of: find.byKey(Key('$key-mark')),
  matching: find.byType(CustomPaint),
);

Finder numberIn(String key, String n) =>
    find.descendant(of: find.byKey(Key('$key-mark')), matching: find.text(n));

void main() {
  _FormState formOf(WidgetTester t) => t.state<_FormState>(find.byType(_Form));

  test('DetentRevisions numbers in change order and closes up', () {
    final r = DetentRevisions<String>()
      ..note('b', changed: true)
      ..note('a', changed: true)
      ..note('b', changed: true);
    expect(r.keys, ['b', 'a']);
    expect(r.numberOf('b'), 1);
    expect(r.numberOf('a'), 2);
    expect(r.numberOf('c'), isNull);
    r.note('b', changed: false);
    expect(r.numberOf('a'), 1);
    expect(r.length, 1);
    r.clear();
    expect(r.isEmpty, isTrue);
  });

  testWidgets('a changed field shows its number in the left margin', (t) async {
    await host(t, const _Form());
    expect(find.text('1'), findsNothing);
    final before = t.getRect(find.byKey(const Key('name')));

    await t.enterText(find.byKey(const Key('folder')), 'Desktop');
    await t.enterText(find.byKey(const Key('name')), 'master_v2');
    await t.pumpAndSettle();
    expect(numberIn('folder', '1'), findsOneWidget);
    expect(numberIn('name', '2'), findsOneWidget);
    expect(find.text('改訂 2 件'), findsOneWidget);

    // The 34px margin is kept with or without a mark: the field never moves.
    final field = t.getRect(find.byKey(const Key('name')));
    expect(field, before);
    expect(field.left, 34);
    // The triangle: 24×22, left of the field, level with the label.
    final triangle = t.getRect(
      find
          .ancestor(
            of: numberIn('name', '2'),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(triangle.size, const Size(24, 22));
    expect(triangle.right, lessThanOrEqualTo(field.left));
    final label = t.getRect(find.text('名前'));
    expect(triangle.top, lessThan(label.bottom));
  });

  testWidgets('outlined in text.primary, never filled, never yellow', (
    t,
  ) async {
    await host(t, const _Form());
    await t.enterText(find.byKey(const Key('name')), 'x');
    await t.pumpAndSettle();
    final theme = themeOf(t);
    final number = t.widget<Text>(numberIn('name', '1'));
    expect(number.style!.color, theme.ink);
    expect(
      number.style!.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    // One stroke, in ink: paint the triangle and look at what it draws.
    final triangle = t.renderObject(
      find
          .ancestor(
            of: numberIn('name', '1'),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(
      triangle,
      paints
        ..path(style: PaintingStyle.stroke, strokeWidth: 1.5, color: theme.ink),
    );
  });

  testWidgets('back to the saved value by hand: the mark goes, later close '
      'up', (t) async {
    await host(t, const _Form());
    await t.enterText(find.byKey(const Key('name')), 'a');
    await t.enterText(find.byKey(const Key('folder')), 'b');
    await t.pumpAndSettle();
    expect(numberIn('folder', '2'), findsOneWidget);

    await t.enterText(find.byKey(const Key('name')), 'master');
    await t.pumpAndSettle();
    expect(numberIn('name', '1'), findsNothing);
    expect(markOf('name'), findsNothing);
    expect(numberIn('folder', '1'), findsOneWidget);
    expect(find.text('改訂 1 件'), findsOneWidget);
  });

  testWidgets('pressing the mark reverts that field and focuses it', (t) async {
    await host(t, const _Form());
    await t.enterText(find.byKey(const Key('name')), 'a');
    await t.enterText(find.byKey(const Key('folder')), 'b');
    await t.pumpAndSettle();
    final form = formOf(t);
    form.folderFocus.unfocus();
    await t.pump();

    await t.tap(numberIn('name', '1'));
    await t.pumpAndSettle();
    expect(form.name.text, 'master');
    expect(form.folder.text, 'b');
    expect(form.nameFocus.hasFocus, isTrue);
    expect(numberIn('folder', '1'), findsOneWidget);
  });

  testWidgets('Enter and Space on the mark revert too', (t) async {
    await host(t, const _Form());
    await t.enterText(find.byKey(const Key('folder')), 'b');
    await t.pumpAndSettle();
    final form = formOf(t);

    // Tab from the name field reaches the folder's mark before the field.
    form.nameFocus.requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(form.folderFocus.hasFocus, isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(form.folder.text, 'Exports');
    expect(form.folderFocus.hasFocus, isTrue);

    form.folder.text = 'c';
    await t.pumpAndSettle();
    form.nameFocus.requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(form.folder.text, 'Exports');
  });

  testWidgets('read as a revert button with the field name and number', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await host(t, const _Form());
    await t.enterText(find.byKey(const Key('folder')), 'b');
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('保存先 を元に戻す、改訂 1'), findsOneWidget);
    expect(
      t.getSemantics(find.bySemanticsLabel('保存先 を元に戻す、改訂 1')),
      matchesSemantics(
        label: '保存先 を元に戻す、改訂 1',
        isButton: true,
        isEnabled: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('fades and slides 4px in over 160ms; leaving, it is out of '
      'semantics at once', (t) async {
    final semantics = t.ensureSemantics();
    await host(t, const _Form());
    await t.enterText(find.byKey(const Key('name')), 'a');
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    final opacity = t
        .widget<Opacity>(
          find
              .ancestor(
                of: numberIn('name', '1'),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(opacity, inExclusiveRange(0, 1));
    final mid = t.getRect(markOf('name').first).left;
    await t.pump(const Duration(milliseconds: 100));
    final end = t.getRect(markOf('name').first).left;
    expect(mid, lessThan(end));
    expect(end - mid, lessThan(4));

    // Saved: every mark leaves. The number stays drawn while it fades but
    // is no longer read or pressable.
    await t.enterText(find.byKey(const Key('name')), 'master');
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    expect(numberIn('name', '1'), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('名前 を元に戻す')), findsNothing);
    await t.pump(const Duration(milliseconds: 200));
    expect(markOf('name'), findsNothing);
    semantics.dispose();
  });

  testWidgets('with reduced motion the mark switches at once', (t) async {
    await host(t, const _Form(), motion: DetentMotion.reduced);
    await t.enterText(find.byKey(const Key('name')), 'a');
    await t.pump();
    expect(
      t
          .widget<Opacity>(
            find
                .ancestor(
                  of: numberIn('name', '1'),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      1,
    );
    await t.enterText(find.byKey(const Key('name')), 'master');
    await t.pump();
    await t.pump();
    expect(markOf('name'), findsNothing);
  });

  testWidgets('sits with a leader-line note on the same field', (t) async {
    await host(t, const _Form(notes: true));
    await t.enterText(find.byKey(const Key('name')), 'a');
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    final field = t.getRect(find.byKey(const Key('name')));
    final note = t.getRect(find.text('拡張子は形式から付きます'));
    final triangle = t.getRect(markOf('name').first);
    // Mark on the left, note on the right, the field between them: the
    // 34px margin comes out of the width the note sees (606 ≥ 480).
    expect(triangle.right, lessThanOrEqualTo(field.left));
    expect(field.left, 34);
    expect(field.width, 640 - 34 - 240);
    expect(note.left, greaterThan(field.right));
    expect(find.text('1'), findsNWidgets(2)); // note's circle and the mark
  });

  testWidgets('without onRevert the mark shows but cannot be pressed', (
    t,
  ) async {
    await host(
      t,
      const DetentRevisionMark(
        revision: 3,
        label: '形式',
        child: SizedBox(height: 40),
      ),
    );
    expect(find.text('3'), findsOneWidget);
    await t.tap(find.text('3'));
    await t.pump();
    expect(t.takeException(), isNull);
  });

  testWidgets('readable in high contrast and with 200% text', (t) async {
    await t.pumpWidget(
      DetentApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: DetentTheme(
            data: const DetentThemeData(
              brightness: Brightness.dark,
              highContrast: true,
            ),
            child: DetentBox(
              body: Builder(
                builder: (context) => const Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 400,
                    child: DetentRevisionMark(
                      revision: 12,
                      label: '名前',
                      child: SizedBox(height: 40),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final theme = DetentTheme.of(t.element(find.text('12')));
    expect(t.widget<Text>(find.text('12')).style!.color, theme.ink);
    // Two digits still fit inside the 24×22 triangle.
    final box = t.getRect(find.byType(CustomPaint).last);
    final digits = t.getRect(find.text('12'));
    expect(
      box.contains(digits.topLeft) && box.contains(digits.bottomRight),
      isTrue,
    );
  });
}
