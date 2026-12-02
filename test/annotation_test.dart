import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';

// Leader-line notes (DESIGN_SYSTEM.md §5.18): numbered callouts drawn out of
// fields, all readable at once while shown.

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

Widget form({
  required bool visible,
  double width = 640,
  TextEditingController? controller,
  FocusNode? focusNode,
}) => Align(
  alignment: Alignment.topLeft,
  child: SizedBox(
    width: width,
    child: DetentAnnotations(
      visible: visible,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetentFormField(
            label: '名前',
            child: DetentAnnotated(
              number: 1,
              note: '拡張子は形式から付きます',
              child: DetentTextField(
                key: const Key('name'),
                controller: controller,
                focusNode: focusNode,
                semanticLabel: 'ファイル名',
              ),
            ),
          ),
          const SizedBox(height: 20),
          const DetentAnnotated(
            number: 2,
            note: 'Ctrl+E でも書き出せます',
            child: SizedBox(key: Key('second'), height: 32),
          ),
        ],
      ),
    ),
  ),
);

Finder get noteOne => find.text('拡張子は形式から付きます');
Finder get badgeOne => find.text('1');

void main() {
  testWidgets('shown notes are all readable at once beside their fields', (
    t,
  ) async {
    await host(t, form(visible: true));
    expect(noteOne, findsOneWidget);
    expect(find.text('Ctrl+E でも書き出せます'), findsOneWidget);
    expect(badgeOne, findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    final field = t.getRect(find.byKey(const Key('name')));
    final badge = t.getRect(
      find.ancestor(of: badgeOne, matching: find.byType(Container)).first,
    );
    // The note column is 240px: the field gets the rest.
    expect(field.width, 640 - 240);
    // Circle: 20px, after the 36px leader from the field's right edge,
    // centred on the field's vertical middle.
    expect(badge.size, const Size(20, 20));
    expect(badge.left, field.right + 36);
    expect(badge.center.dy, closeTo(field.center.dy, .5));
    // The note sits to the right of the circle.
    expect(t.getRect(noteOne).left, badge.right + 8);
  });

  testWidgets('the circle is outlined in text.primary and never filled', (
    t,
  ) async {
    await host(t, form(visible: true));
    final theme = themeOf(t);
    final box = t.widget<Container>(
      find.ancestor(of: badgeOne, matching: find.byType(Container)).first,
    );
    final decoration = box.decoration! as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, isNull);
    expect((decoration.border! as Border).top.color, theme.ink);
    expect((decoration.border! as Border).top.width, 1);
    final number = t.widget<Text>(badgeOne);
    expect(
      number.style!.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    // Never the primary-action yellow.
    expect(number.style!.color, theme.ink);
    expect(t.widget<Text>(noteOne).style!.color, theme.ink);
  });

  testWidgets('below 480px the note goes under the field without the line', (
    t,
  ) async {
    await host(t, form(visible: true, width: 479));
    final field = t.getRect(find.byKey(const Key('name')));
    expect(field.width, 479);
    expect(noteOne, findsOneWidget);
    expect(t.getRect(noteOne).top, greaterThan(field.bottom));
    final leader = find.descendant(
      of: find.byType(DetentAnnotated).first,
      matching: find.byType(CustomPaint),
    );
    expect(
      t.widgetList<CustomPaint>(leader).where((p) => p.painter != null),
      isEmpty,
    );

    await host(t, form(visible: true, width: 480));
    expect(t.getRect(find.byKey(const Key('name'))).width, 240);
  });

  testWidgets('a narrow field gets a longer leader so the notes line up', (
    t,
  ) async {
    await host(
      t,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetentAnnotated(
                number: 1,
                note: '広い欄',
                child: SizedBox(height: 32),
              ),
              DetentAnnotated(
                number: 2,
                note: '狭い欄',
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  child: SizedBox(key: Key('narrow'), width: 120, height: 32),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(t.getRect(find.text('広い欄')).left, t.getRect(find.text('狭い欄')).left);
    final leader = t.getRect(
      find.descendant(
        of: find.byType(DetentAnnotated).last,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      ),
    );
    expect(leader.left, t.getRect(find.byKey(const Key('narrow'))).right);
    expect(leader.width, greaterThan(36));
  });

  testWidgets('crossing the breakpoint keeps the field state', (t) async {
    final controller = TextEditingController(text: 'master');
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await host(
      t,
      form(visible: true, controller: controller, focusNode: focus),
    );
    focus.requestFocus();
    await t.pump();
    final before = t.state(find.byType(EditableText));
    await host(
      t,
      form(visible: true, width: 400, controller: controller, focusNode: focus),
    );
    expect(t.state(find.byType(EditableText)), same(before));
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('the app switches them: Selection 160ms, width and opacity', (
    t,
  ) async {
    await host(t, form(visible: false));
    expect(noteOne, findsNothing);
    expect(t.getRect(find.byKey(const Key('name'))).width, 640);

    await host(t, form(visible: true));
    await t.pump(const Duration(milliseconds: 80));
    final mid = t.getRect(find.byKey(const Key('name'))).width;
    expect(mid, inExclusiveRange(400, 640));
    final opacity = t.widget<Opacity>(
      find.ancestor(of: noteOne, matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, inExclusiveRange(0, 1));
    await t.pump(const Duration(milliseconds: 80));
    expect(t.getRect(find.byKey(const Key('name'))).width, 400);

    await host(t, form(visible: false));
    await t.pump(const Duration(milliseconds: 80));
    expect(noteOne, findsOneWidget);
    await t.pump(const Duration(milliseconds: 81));
    expect(noteOne, findsNothing);
    expect(t.getRect(find.byKey(const Key('name'))).width, 640);
  });

  testWidgets('reduced motion switches at once', (t) async {
    await host(t, form(visible: false), motion: DetentMotion.reduced);
    await host(t, form(visible: true), motion: DetentMotion.reduced);
    await t.pump();
    expect(t.getRect(find.byKey(const Key('name'))).width, 400);
    await host(t, form(visible: false), motion: DetentMotion.reduced);
    await t.pump();
    expect(noteOne, findsNothing);
  });

  testWidgets('the note is the field hint; circle and line are decoration', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await host(t, form(visible: true));
    final node = t.getSemantics(find.byType(EditableText));
    expect(node.getSemanticsData().hint, '拡張子は形式から付きます');
    // Read once, through the field: the note text and the number are not
    // nodes of their own.
    expect(find.bySemanticsLabel('拡張子は形式から付きます'), findsNothing);
    expect(find.bySemanticsLabel('1'), findsNothing);

    await host(t, form(visible: false));
    await t.pumpAndSettle();
    expect(
      t.getSemantics(find.byType(EditableText)).getSemanticsData().hint,
      isEmpty,
    );
    semantics.dispose();
  });

  testWidgets('hiding drops the hint at once, before the fade ends', (t) async {
    final semantics = t.ensureSemantics();
    await host(t, form(visible: true));
    await host(t, form(visible: false));
    await t.pump(const Duration(milliseconds: 40));
    expect(noteOne, findsOneWidget);
    expect(
      t.getSemantics(find.byType(EditableText)).getSemanticsData().hint,
      isEmpty,
    );
    semantics.dispose();
  });

  testWidgets('without DetentAnnotations the note is always shown', (t) async {
    await host(
      t,
      const SizedBox(
        width: 600,
        child: DetentAnnotated(
          number: 3,
          note: '補足',
          child: SizedBox(height: 32),
        ),
      ),
    );
    expect(find.text('補足'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  test('the breakpoint is the field minimum plus the note column', () {
    expect(DetentAnnotated.besideWidth, 480);
  });
}
