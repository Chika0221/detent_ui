import 'dart:io';
import 'dart:ui' as ui;

import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Run from the package root as well as the standalone example.
// ignore: avoid_relative_lib_imports
import '../lib/main.dart';
// ignore: avoid_relative_lib_imports
import '../lib/pages.dart';
import 'fonts.dart';

void main() {
  setUpAll(loadGalleryFonts);

  void desktop(WidgetTester t, [Size size = const Size(1440, 1000)]) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  testWidgets('every page renders in the four themes with 200% text', (
    t,
  ) async {
    desktop(t);
    final numbers = <String>{};
    for (final page in GalleryPage.values) {
      for (final dark in [false, true]) {
        for (final high in [false, true]) {
          await t.pumpWidget(
            DetentApp(
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(1440, 1000),
                  textScaler: TextScaler.linear(2),
                ),
                child: DetentTheme(
                  data: DetentThemeData(
                    brightness: dark ? Brightness.dark : Brightness.light,
                    highContrast: high,
                    motion: DetentMotion.reduced,
                  ),
                  child: DetentBox(
                    body: GalleryBody(
                      page: page,
                      onChanged: (_) {},
                      compact: false,
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.pump(const Duration(milliseconds: 200));
          expect(
            t.takeException(),
            isNull,
            reason: '${page.title} dark=$dark high=$high',
          );
        }
      }
      for (var i = 1; i <= 55; i++) {
        final id = 'C${i.toString().padLeft(2, '0')}';
        if (find.text(id).evaluate().isNotEmpty) {
          expect(numbers.add(id), isTrue, reason: '$id appears on one page');
          expect(find.text(id), findsOneWidget, reason: '$id on ${page.title}');
        }
      }
    }
    expect(numbers, hasLength(55), reason: 'all 55 components have a card');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('pages open from the sidebar and the compact menu', (t) async {
    for (final width in [390.0, 1024.0, 1920.0]) {
      desktop(t, Size(width, 1000));
      await t.pumpWidget(const DetentGallery());
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: 'width=$width');
      expect(find.text('色'), findsWidgets);
      if (width == 390) {
        expect(find.byType(DetentSidebarItem), findsNothing);
        await t.tap(find.widgetWithText(DetentDropdownMenu, '色'));
        await t.pump(const Duration(milliseconds: 300));
        await t.tap(find.text('画面作例 / 一覧と詳細'));
        await t.pump(const Duration(milliseconds: 300));
        expect(find.widgetWithText(DetentDropdownMenu, '一覧と詳細'), findsOne);
      } else {
        await t.tap(find.widgetWithText(DetentSidebarItem, '一覧と詳細'));
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('素材編集ワークスペース').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'width=$width');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('screenshots of the gallery', (t) async {
    desktop(t);
    final boundary = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(key: boundary, child: const DetentGallery()),
    );
    await t.pump(const Duration(milliseconds: 300));

    Future<void> capture(String name) async {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final img = await render.toImage();
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('/tmp/detent-gallery-$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
        img.dispose();
      });
    }

    Future<void> open(String title) async {
      await t.tap(find.widgetWithText(DetentSidebarItem, title));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: title);
    }

    Future<void> setDark(bool on) async {
      final toggle = find.widgetWithText(DetentToggleButton, 'Dark');
      if (t.widget<DetentToggleButton>(toggle).value != on) {
        await t.tap(toggle);
        await t.pump(const Duration(seconds: 1));
      }
    }

    await capture('colors');
    await open('面と窓の領域');
    await capture('surface');
    await t.ensureVisible(find.text('斜線：空きと選べない範囲'));
    await t.pump();
    await capture('hatch');
    await open('操作部品');
    await capture('light');
    // Safety covers (§5.20): open the second row's cover so the closed and
    // the open cover are seen side by side.
    await t.ensureVisible(find.text('Guard'));
    await t.pump();
    await t.tap(find.bySemanticsLabel('take_02.wavの削除 を守るカバー'));
    await t.pump(const Duration(milliseconds: 300));
    await capture('guard');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump(const Duration(milliseconds: 300));
    await open('入力');
    final select = find.descendant(
      of: find.byType(DetentSelect<int>).first,
      matching: find.byType(EditableText),
    );
    await t.ensureVisible(select);
    await t.pump();
    await t.tap(select);
    await t.pump();
    await capture('select');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    await t.tap(
      find.descendant(
        of: find.byType(DetentComboBox<int>).first,
        matching: find.byType(EditableText),
      ),
    );
    await t.pump();
    await capture('combobox');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    // Leader-line notes (§5.18) next to a lit lamp and a Badge, to check the
    // outlined circle reads apart from both.
    await t.ensureVisible(find.text('Annotations'));
    await t.pump();
    await capture('annotation');
    // Revision marks (§5.19) next to a warning icon and Badge, to check the
    // numbered outline does not read as a warning.
    await t.ensureVisible(find.text('RevisionMark'));
    await t.pump();
    await capture('revision');
    await open('ナビゲーション');
    await capture('navigation');
    await setDark(true);
    await open('操作部品');
    await capture('dark');
    await open('作業領域');
    await capture('workspace');
    // The dimension line (§5.17) shows only while the boundary moves, so
    // hold the SplitView boundary mid-drag for its screenshot.
    final boundaryGrip = find.descendant(
      of: find.byType(DetentSplitView),
      matching: find.byType(DetentGrip),
    );
    final drag = await t.startGesture(t.getCenter(boundaryGrip));
    await drag.moveBy(const Offset(20, 0));
    await drag.moveBy(const Offset(20, 0));
    await t.pump();
    expect(
      find.descendant(
        of: find.byType(DetentSplitView),
        matching: find.byType(DetentDimensionLine),
      ),
      findsOneWidget,
    );
    await capture('dimension');
    await drag.up();
    await t.pump(const Duration(seconds: 1));
    await open('状態と通知');
    await capture('feedback');
    await setDark(false);
    await open('設定フォーム');
    // Two unsaved changes, so the revision marks (§5.19) and their count
    // show: the format first, then the name.
    await t.tap(find.text('FLAC'));
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(
      find.descendant(
        of: find.byType(DetentTextField).first,
        matching: find.byType(EditableText),
      ),
      'master_v2',
    );
    await t.pump(const Duration(milliseconds: 300));
    FocusManager.instance.primaryFocus?.unfocus();
    await capture('settings');
    await open('一覧と詳細');
    await capture('material');
    await open('削除の確認');
    await t.tap(find.bySemanticsLabel('take_03.wav の削除 を守るカバー'));
    await t.pump(const Duration(milliseconds: 300));
    await capture('destructive');
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump(const Duration(milliseconds: 300));
    await open('つながった入れ物');
    await capture('joined');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
