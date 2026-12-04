import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Run from the package root as well as the standalone example.
// ignore: avoid_relative_lib_imports
import '../lib/patterns/destructive_pattern.dart';
// ignore: avoid_relative_lib_imports
import '../lib/patterns/joined_frames_pattern.dart';
// ignore: avoid_relative_lib_imports
import '../lib/patterns/master_detail_pattern.dart';
// ignore: avoid_relative_lib_imports
import '../lib/patterns/settings_pattern.dart';
// ignore: avoid_relative_lib_imports
import '../lib/patterns/task_pattern.dart';
import 'fonts.dart';

void main() {
  setUpAll(loadGalleryFonts);

  Future<void> show(WidgetTester t, Widget page, {double width = 1440}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 1000);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      DetentApp(
        motion: DetentMotion.reduced,
        home: DetentBox(
          body: SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.all(24), child: page),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 200));
  }

  String dots(WidgetTester t) =>
      t.widget<DetentDotMatrix>(find.byType(DetentDotMatrix).last).text;

  testWidgets('master–detail keeps each material and commits for comparison', (
    t,
  ) async {
    await show(t, const MasterDetailPattern());
    expect(dots(t), '64%');
    await t.tap(find.widgetWithText(DetentTile, '波形'));
    await t.pump(const Duration(milliseconds: 200));
    expect(dots(t), '50%');
    await t.tap(find.widgetWithText(DetentTile, '同心円'));
    await t.pump(const Duration(milliseconds: 200));
    expect(dots(t), '64%');
    await t.tap(find.text('確定値'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('同心円、確定値、密度 50パーセント'), findsOneWidget);
    await t.tap(find.text('調整を確定'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('同心円、確定値、密度 64パーセント'), findsOneWidget);
    expect(
      t
          .widget<DetentButton>(find.widgetWithText(DetentButton, '調整を確定'))
          .onPressed,
      isNull,
    );
    await t.pump(const Duration(seconds: 6)); // Let the toast time out.
    expect(t.takeException(), isNull);
  });

  testWidgets('master–detail tells empty, filtered-empty and error apart', (
    t,
  ) async {
    await show(t, const MasterDetailPattern());
    await t.enterText(
      find.descendant(
        of: find.byType(DetentSearchField),
        matching: find.byType(EditableText),
      ),
      '星',
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('一致する素材がありません'), findsOneWidget);
    await t.tap(find.text('検索を消す'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('一致する素材がありません'), findsNothing);
    await t.tap(find.text('空'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('まだ素材がありません'), findsOneWidget);
    await t.tap(find.text('エラー'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('素材を読み込めませんでした'), findsOneWidget);
    await t.tap(find.text('再試行'));
    await t.pump(const Duration(milliseconds: 200));
    expect(dots(t), '64%');
    expect(t.takeException(), isNull);
  });

  testWidgets('master–detail fits narrow widths with large text', (t) async {
    for (final width in [390.0, 1024.0]) {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 1000);
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(
        DetentApp(
          home: MediaQuery(
            data: MediaQueryData(
              textScaler: const TextScaler.linear(2),
              size: Size(width, 1000),
            ),
            child: const DetentBox(
              body: SingleChildScrollView(child: MasterDetailPattern()),
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 200));
      expect(t.takeException(), isNull, reason: 'width=$width');
    }
  });

  testWidgets('settings form points at the first error and keeps input', (
    t,
  ) async {
    await show(t, const SettingsPattern());
    final save = find.widgetWithText(DetentButton, '保存');
    expect(t.widget<DetentButton>(save).onPressed, isNull);
    final field = find.descendant(
      of: find.byType(DetentTextField).first,
      matching: find.byType(EditableText),
    );
    await t.enterText(field, '');
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(save);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('名前を入力してください'), findsOneWidget);
    expect(t.widget<EditableText>(field).focusNode.hasFocus, isTrue);
    await t.enterText(field, 'mixdown');
    await t.tap(save);
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('名前を入力してください'), findsNothing);
    expect(find.text('変更はすべて保存済みです'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    expect(t.takeException(), isNull);
  });

  testWidgets('settings notes: the lamp button shows and hides them', (
    t,
  ) async {
    await show(t, const SettingsPattern());
    final toggle = find.widgetWithText(DetentButton, '注記');
    expect(t.widget<DetentButton>(toggle).selected, isTrue);
    expect(find.text('拡張子は形式から付きます'), findsOneWidget);
    // The must-read text stays in the description, not in a note (§11).
    expect(find.text('書き出すファイルの名前になります。'), findsOneWidget);
    await t.tap(toggle);
    await t.pump(const Duration(milliseconds: 200));
    expect(t.widget<DetentButton>(toggle).selected, isFalse);
    expect(find.text('拡張子は形式から付きます'), findsNothing);
    expect(find.text('書き出すファイルの名前になります。'), findsOneWidget);
  });

  testWidgets('settings revision marks: numbered in change order, revert '
      'one, save clears', (t) async {
    await show(t, const SettingsPattern());
    expect(find.text('変更はすべて保存済みです'), findsOneWidget);
    // Change the format first, then the name.
    await t.tap(find.text('FLAC'));
    await t.pump(const Duration(milliseconds: 200));
    final name = find.descendant(
      of: find.byType(DetentTextField).first,
      matching: find.byType(EditableText),
    );
    await t.enterText(name, 'mixdown');
    await t.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('形式 を元に戻す、改訂 1'), findsOneWidget);
    expect(find.bySemanticsLabel('名前 を元に戻す、改訂 2'), findsOneWidget);
    expect(find.text('改訂 2 件・保存していません'), findsOneWidget);

    // Put the format back by hand: its mark goes and the name becomes 1.
    await t.tap(find.text('WAV'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('名前 を元に戻す、改訂 1'), findsOneWidget);
    expect(find.text('改訂 1 件・保存していません'), findsOneWidget);

    // Press the name's mark: the name is back and focused.
    await t.tap(find.bySemanticsLabel('名前 を元に戻す、改訂 1'));
    await t.pump(const Duration(milliseconds: 200));
    expect(t.widget<EditableText>(name).controller.text, 'master');
    expect(t.widget<EditableText>(name).focusNode.hasFocus, isTrue);
    expect(find.text('変更はすべて保存済みです'), findsOneWidget);

    // Save clears every mark; revert-all puts every field back.
    await t.enterText(name, 'mixdown');
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.widgetWithText(DetentButton, '保存'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel(RegExp('を元に戻す')), findsNothing);
    await t.tap(find.text('MP3'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.widgetWithText(DetentButton, 'すべて元に戻す'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('変更はすべて保存済みです'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('を元に戻す')), findsNothing);

    // Settings that apply at once carry no marks.
    await t.tap(find.widgetWithText(DetentSidebarItem, '表示'));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byType(DetentRevisionMark), findsNothing);
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('a long task runs, can be cancelled, and reports failure', (
    t,
  ) async {
    await show(t, const TaskPattern());
    await t.tap(find.widgetWithText(DetentButton, '書き出す'));
    await t.pump();
    expect(find.text('master_v2 の書き出し（準備中）'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 900));
    await t.pump(const Duration(milliseconds: 240 * 3));
    expect(find.text('3 / 25 files'), findsOneWidget);
    await t.tap(find.text('取り消す').first);
    await t.pump();
    expect(find.text('取り消し中'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('取り消しました'), findsOneWidget);

    // Only the 40px box takes the tap, not the label.
    await t.tapAt(
      t.getTopLeft(find.byType(DetentCheckbox)) + const Offset(20, 20),
    );
    await t.pump();
    await t.tap(find.widgetWithText(DetentButton, '書き出す'));
    await t.pump(const Duration(milliseconds: 900));
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 240));
    }
    expect(find.text('失敗'), findsOneWidget);
    expect(find.text('保存先に書き込めませんでした'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('deleting asks with the target, focuses Cancel, and undoes', (
    t,
  ) async {
    await show(t, const DestructivePattern());
    await t.tap(find.widgetWithText(DetentButton, '2 件を削除'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('2 件のファイルを削除しますか？'), findsOneWidget);
    expect(find.text('take_01.wav'), findsWidgets);
    // Enter on the initial focus cancels instead of deleting.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('2 件のファイルを削除しますか？'), findsNothing);
    expect(find.text('5 件'), findsOneWidget);

    await t.tap(find.widgetWithText(DetentButton, '2 件を削除'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(
      find.descendant(
        of: find.byType(DetentDialog),
        matching: find.widgetWithText(DetentButton, '削除'),
      ),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('3 件'), findsOneWidget);
    expect(find.text('2 件をゴミ箱に移しました'), findsOneWidget);
    await t.tap(find.widgetWithText(DetentButton, '元に戻す'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('5 件'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    expect(t.takeException(), isNull);
  });

  testWidgets('one file is deleted from its row under a safety cover', (
    t,
  ) async {
    await show(t, const DestructivePattern());
    final cover = find.bySemanticsLabel('take_03.wav の削除 を守るカバー');
    final button = find.bySemanticsLabel('take_03.wav を削除');
    // Closed, the button under the cover cannot be pressed or read.
    expect(find.bySemanticsLabel('take_03.wav を削除'), findsNothing);
    await t.tap(cover);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(DetentDialog), findsNothing);
    expect(button, findsOneWidget);
    await t.tap(button);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(DetentDialog), findsNothing, reason: 'no dialog');
    expect(find.text('4 件'), findsOneWidget);
    expect(find.text('take_03.wav をゴミ箱に移しました'), findsOneWidget);
    await t.tap(find.widgetWithText(DetentButton, '元に戻す').first);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('5 件'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    expect(t.takeException(), isNull);
  });

  testWidgets('joined frames: proposals are added, closed and laid out', (
    t,
  ) async {
    await show(t, const JoinedFramesPattern());
    final window = find
        .ancestor(
          of: find.text('master_v2 のミックス案'),
          matching: find.byType(Column),
        )
        .first;
    Finder inWindow(String text) =>
        find.descendant(of: window, matching: find.text(text));
    expect(inWindow('案 A'), findsOneWidget);
    expect(inWindow('案 C'), findsNothing);
    // An empty, hatched place waits for the next proposal (§5.16).
    final slot = find.descendant(
      of: window,
      matching: find.widgetWithText(DetentHatch, '比べる案をここへ'),
    );
    expect(slot, findsOneWidget);
    await t.tap(find.widgetWithText(DetentButton, '案を足す'));
    await t.pump(const Duration(milliseconds: 50));
    expect(inWindow('案 C'), findsOneWidget);
    expect(find.text('3 案を開いています。閉じた案は「案を足す」で戻せます。'), findsOneWidget);
    await t.tap(
      find.descendant(
        of: find
            .ancestor(of: inWindow('案 B'), matching: find.byType(Row))
            .first,
        matching: find.byType(DetentIconButton),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
    await t.pump();
    expect(inWindow('案 B'), findsNothing);
    await t.tap(find.text('縦').first);
    await t.pump(const Duration(milliseconds: 200));
    expect(
      t.getTopLeft(inWindow('案 C')).dy,
      greaterThan(t.getTopLeft(inWindow('案 A')).dy),
    );
    // With every proposal open there is no empty place left.
    await t.tap(find.widgetWithText(DetentButton, '案を足す'));
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.widgetWithText(DetentButton, '案を足す'));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump();
    expect(slot, findsNothing);
    // Narrow windows still lay out.
    await show(t, const JoinedFramesPattern(), width: 390);
    expect(t.takeException(), isNull);
  });
}
