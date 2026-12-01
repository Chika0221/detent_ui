import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// DESIGN_SYSTEM.md §5.11: the basic container is an unfilled outline, and
// window regions are unfilled with one rule on the side facing the workspace.

Widget host(Widget child, {DetentThemeMode mode = DetentThemeMode.light}) =>
    DetentApp(
      themeMode: mode,
      motion: DetentMotion.reduced,
      home: DetentBox(body: child),
    );

BoxDecoration decorationOf(WidgetTester t, Finder owner) {
  final box = t.widget<DecoratedBox>(
    find.descendant(of: owner, matching: find.byType(DecoratedBox)).first,
  );
  return box.decoration as BoxDecoration;
}

void main() {
  for (final mode in [DetentThemeMode.light, DetentThemeMode.dark]) {
    testWidgets('frame is an unfilled 8px outline in border.subtle ($mode)', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          const Center(child: DetentFrame(child: Text('内容'))),
          mode: mode,
        ),
      );
      final theme = DetentTheme.of(t.element(find.byType(DetentFrame)));
      final d = decorationOf(t, find.byType(DetentFrame));
      expect(d.color, isNull);
      expect(d.borderRadius, BorderRadius.circular(DetentRadius.frame));
      expect(DetentRadius.frame, 8);
      final border = d.border! as Border;
      expect(border.isUniform, isTrue);
      expect(border.top.color, theme.border);
      expect(border.top.width, 1);
      expect(
        t.getTopLeft(find.text('内容')) - t.getTopLeft(find.byType(DetentFrame)),
        const Offset(16, 16),
      );
    });
  }

  testWidgets('panel is a frame with ruled header and footer', (t) async {
    await t.pumpWidget(
      host(
        const Center(
          child: SizedBox(
            width: 320,
            child: DetentPanel(
              header: Text('表示設定'),
              footer: Text('即時に反映されます'),
              child: Text('内容'),
            ),
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(DetentPanel),
        matching: find.byType(DetentFrame),
      ),
      findsOneWidget,
    );
    expect(find.byType(DetentDivider), findsNWidgets(2));
  });

  testWidgets('toolbar and status bar are unfilled and ruled toward the '
      'workspace', (t) async {
    await t.pumpWidget(
      host(
        const Column(
          children: [
            DetentToolbar(children: [Text('新規')]),
            Spacer(),
            DetentStatusBar(children: [Text('準備完了')]),
          ],
        ),
      ),
    );
    final theme = DetentTheme.of(t.element(find.byType(DetentToolbar)));

    final toolbar = decorationOf(t, find.byType(DetentToolbar));
    expect(toolbar.color, isNull);
    final tb = toolbar.border! as Border;
    expect(tb.bottom.color, theme.border);
    expect(tb.top, BorderSide.none);

    final status = decorationOf(t, find.byType(DetentStatusBar));
    expect(status.color, isNull);
    final sb = status.border! as Border;
    expect(sb.top.color, theme.border);
    expect(sb.bottom, BorderSide.none);
  });

  testWidgets('app shell rules the navigation and inspector edges that face '
      'the workspace', (t) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      host(
        const DetentAppShell(
          navigation: Text('ナビ'),
          body: Text('作業面'),
          inspector: Text('調整'),
        ),
      ),
    );
    final theme = DetentTheme.of(t.element(find.byType(DetentAppShell)));
    BorderDirectional edgeOf(String label) {
      final box = t.widget<DecoratedBox>(
        find
            .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
            .first,
      );
      final d = box.decoration as BoxDecoration;
      expect(d.color, isNull);
      return d.border! as BorderDirectional;
    }

    final nav = edgeOf('ナビ');
    expect(nav.end.color, theme.border);
    expect(nav.start, BorderSide.none);
    final inspector = edgeOf('調整');
    expect(inspector.start.color, theme.border);
    expect(inspector.end, BorderSide.none);
  });

  testWidgets('navigation rail paints no fill of its own', (t) async {
    await t.pumpWidget(
      host(
        Center(
          child: DetentNavigationRail(
            options: const [DetentOption('a', 'ホーム'), DetentOption('b', '設定')],
            value: 'a',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(DetentNavigationRail),
        matching: find.byWidgetPredicate(
          (w) =>
              w is ColoredBox &&
              w.color ==
                  DetentTheme.of(t.element(find.byType(DetentNavigationRail)))
                      .surface,
        ),
      ),
      findsNothing,
    );
  });
  testWidgets('menu bar is an unfilled window region ruled below', (t) async {
    await t.pumpWidget(
      host(
        const Column(
          children: [
            DetentMenuBar(menus: [DetentMenuItem(label: 'ファイル')]),
          ],
        ),
      ),
    );
    final theme = DetentTheme.of(t.element(find.byType(DetentMenuBar)));
    final d = decorationOf(t, find.byType(DetentMenuBar));
    expect(d.color, isNull);
    expect(d.borderRadius, isNull);
    final border = d.border! as Border;
    expect(border.bottom.color, theme.border);
    expect(border.top, BorderSide.none);
    expect(
      t.getSize(find.byType(DetentMenuBar)).width,
      t.getSize(find.byType(DetentBox)).width,
    );
  });

  testWidgets('surface draws no shadow, even with the deprecated elevation', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        const Center(
          // ignore: deprecated_member_use_from_same_package
          child: DetentSurface(elevation: 4, child: Text('板')),
        ),
      ),
    );
    final box = t.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(DetentSurface),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as ShapeDecoration).shadows, isNull);
  });

  testWidgets('text context menu is an outlined plate without a shadow', (
    t,
  ) async {
    final controller = TextEditingController(text: 'alpha beta');
    addTearDown(controller.dispose);
    await t.pumpWidget(
      host(
        Center(
          child: SizedBox(
            width: 320,
            child: DetentTextField(controller: controller),
          ),
        ),
      ),
    );
    final field = find.byType(EditableText);
    await t.tapAt(t.getTopLeft(field) + const Offset(16, 10));
    await t.pump(const Duration(milliseconds: 40));
    await t.tapAt(t.getTopLeft(field) + const Offset(16, 10));
    await t.pumpAndSettle();
    final state = t.state<EditableTextState>(field);
    expect(state.showToolbar(), true);
    await t.pumpAndSettle();
    final menu = t.widget<DetentSurface>(
      find
          .ancestor(of: find.text('コピー'), matching: find.byType(DetentSurface))
          .first,
    );
    final theme = DetentTheme.of(t.element(find.text('コピー')));
    final shape = menu.shape! as RoundedRectangleBorder;
    expect(shape.side.color, theme.controlBorder);
    expect(shape.borderRadius, BorderRadius.circular(DetentRadius.menu));
    state.hideToolbar();
  });
}
