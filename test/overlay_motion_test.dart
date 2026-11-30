import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';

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

/// The combined opacity of every fade above [finder].
double opacityOf(WidgetTester t, Finder finder) => t
    .widgetList<FadeTransition>(
      find.ancestor(of: finder, matching: find.byType(FadeTransition)),
    )
    .fold(1.0, (v, f) => v * f.opacity.value);

const half = Duration(milliseconds: 70);

void main() {
  testWidgets('a popup fades in, and on close leaves while ignoring input', (
    t,
  ) async {
    await host(t, const DetentPopover(label: '詳細', child: Text('中身')));
    await t.tap(find.text('詳細'));
    await t.pump();
    expect(opacityOf(t, find.text('中身')), 0);
    await t.pump(half);
    final mid = opacityOf(t, find.text('中身'));
    expect(mid, inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(opacityOf(t, find.text('中身')), 1);

    // Closing keeps the popup on screen while it fades, but it no longer
    // takes pointers.
    await t.tap(find.text('詳細'));
    await t.pump();
    await t.pump(half);
    expect(find.text('中身'), findsOneWidget);
    expect(opacityOf(t, find.text('中身')), inExclusiveRange(0, 1));
    expect(
      t
          .widgetList<IgnorePointer>(
            find.ancestor(
              of: find.text('中身'),
              matching: find.byType(IgnorePointer),
            ),
          )
          .any((w) => w.ignoring),
      isTrue,
    );
    await t.pumpAndSettle();
    expect(find.text('中身'), findsNothing);
  });

  testWidgets('reopening a leaving popup turns it back from where it is', (
    t,
  ) async {
    await host(t, const DetentPopover(label: '詳細', child: Text('中身')));
    await t.tap(find.text('詳細'));
    await t.pumpAndSettle();
    await t.tap(find.text('詳細'));
    await t.pump();
    await t.pump(half);
    final leaving = opacityOf(t, find.text('中身'));
    await t.tap(find.text('詳細'));
    await t.pump();
    // No jump back to fully hidden: it carries on from the current opacity.
    expect(opacityOf(t, find.text('中身')), closeTo(leaving, .05));
    await t.pumpAndSettle();
    expect(opacityOf(t, find.text('中身')), 1);
  });

  testWidgets('with reduced motion a popup appears and leaves at once', (
    t,
  ) async {
    await host(
      t,
      const DetentPopover(label: '詳細', child: Text('中身')),
      motion: DetentMotion.reduced,
    );
    await t.tap(find.text('詳細'));
    await t.pump();
    await t.pump();
    expect(opacityOf(t, find.text('中身')), 1);
    await t.tap(find.text('詳細'));
    await t.pump();
    await t.pump();
    expect(find.text('中身'), findsNothing);
  });

  testWidgets('a dialog rises into place with the overlay time', (t) async {
    await host(
      t,
      Builder(
        builder: (ctx) => DetentButton(
          label: '開く',
          onPressed: () => DetentDialog.show<void>(
            ctx,
            builder: (_) => const DetentDialog(title: '確認', child: Text('内容')),
          ),
        ),
      ),
    );
    await t.tap(find.text('開く'));
    await t.pump();
    await t.pump(half);
    expect(opacityOf(t, find.text('内容')), inExclusiveRange(0, 1));
    final rising = t.getTopLeft(find.text('内容')).dy;
    await t.pumpAndSettle();
    expect(opacityOf(t, find.text('内容')), 1);
    final settled = t.getTopLeft(find.text('内容')).dy;
    expect(rising - settled, inExclusiveRange(0, 4));
  });

  testWidgets('a toast fades in and fades out before it is removed', (t) async {
    late DetentToastHandle handle;
    await host(
      t,
      Builder(
        builder: (ctx) => DetentButton(
          label: '通知',
          onPressed: () => handle = DetentToast.show(ctx, message: '保存した'),
        ),
      ),
    );
    await t.tap(find.text('通知'));
    await t.pump();
    await t.pump(half);
    expect(opacityOf(t, find.text('保存した')), inExclusiveRange(0, 1));
    await t.pumpAndSettle();

    handle.close();
    await t.pump();
    await t.pump(half);
    expect(find.text('保存した'), findsOneWidget);
    expect(opacityOf(t, find.text('保存した')), inExclusiveRange(0, 1));
    // Closing again does not cut the fade short.
    handle.close();
    await t.pump();
    expect(find.text('保存した'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('保存した'), findsNothing);
  });

  testWidgets('a new toast replaces the old one at once', (t) async {
    await host(
      t,
      Builder(
        builder: (ctx) => DetentButton(
          label: '通知',
          onPressed: () => DetentToast.show(ctx, message: '保存した'),
        ),
      ),
    );
    await t.tap(find.text('通知'));
    await t.pumpAndSettle();
    await t.tap(find.text('通知'));
    await t.pump();
    expect(find.text('保存した'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 6));
  });
}
