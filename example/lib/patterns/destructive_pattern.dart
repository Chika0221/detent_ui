import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// DESIGN_SYSTEM.md §10.6: name the target, the count and whether it can be
/// recovered; label the action by what it does; focus the safe choice first.
class DestructivePattern extends StatefulWidget {
  const DestructivePattern({super.key});

  @override
  State<DestructivePattern> createState() => _DestructivePatternState();
}

class _DestructivePatternState extends State<DestructivePattern> {
  final files = <String>[
    'take_01.wav',
    'take_02.wav',
    'take_03.wav',
    'take_04.wav',
    'notes.md',
  ];
  Set<Object> selected = {'take_01.wav', 'take_02.wav'};
  List<String> trash = [];

  Future<void> _confirm() async {
    final targets = [
      for (final f in files)
        if (selected.contains(f)) f,
    ];
    final ok = await DetentDialog.show<bool>(
      context,
      builder: (ctx) {
        final t = DetentTheme.of(ctx);
        return DetentDialog(
          title: '${targets.length} 件のファイルを削除しますか？',
          actions: [
            DetentButton(
              label: 'キャンセル',
              autofocus: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
            DetentButton(
              label: '削除',
              icon: FLucideIcons.trash2,
              variant: DetentButtonVariant.danger,
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final f in targets.take(3))
                Row(
                  spacing: 8,
                  children: [const Icon(FLucideIcons.file), Text(f)],
                ),
              if (targets.length > 3) Text('ほか ${targets.length - 3} 件'),
              const SizedBox(height: 4),
              Text(
                'ゴミ箱に移します。30 日以内なら元に戻せます。',
                style: t.textTheme.caption.copyWith(color: t.muted),
              ),
            ],
          ),
        );
      },
    );
    if (ok != true || !mounted) return;
    setState(() {
      trash = targets;
      files.removeWhere(targets.contains);
      selected = {};
    });
    DetentToast.show(
      context,
      message: '${targets.length} 件をゴミ箱に移しました',
      actionLabel: '元に戻す',
      onAction: _undo,
    );
  }

  // One file, from its own row: the safety cover stands in for the dialog
  // (§5.20). It still goes to the bin and can be brought back.
  void _deleteOne(String f) {
    setState(() {
      trash = [f];
      files.remove(f);
      selected = {...selected}..remove(f);
    });
    DetentToast.show(
      context,
      message: '$f をゴミ箱に移しました',
      actionLabel: '元に戻す',
      onAction: _undo,
    );
  }

  void _undo() {
    if (!mounted) return;
    setState(() {
      files.addAll(trash);
      files.sort();
      trash = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return SpecPage(
      part: '画面作例',
      number: 18,
      title: '削除の確認',
      lead:
          '対象の名前・件数・元に戻せるかを短く示す。「はい」ではなく「削除」のような操作名を使い、'
          '初期フォーカスは安全な選択肢に置く。普通の保存は何度も確認させない。'
          '行の中の 1 件だけの削除は、作業を止めるダイアログでなく安全カバー（§5.20）で守る。',
      children: [
        SpecWindow(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetentToolbar(
                children: [
                  DetentButton(
                    label: selected.isEmpty ? '削除' : '${selected.length} 件を削除',
                    icon: FLucideIcons.trash2,
                    variant: DetentButtonVariant.danger,
                    onPressed: selected.isEmpty ? null : _confirm,
                  ),
                  DetentButton(
                    label: '元に戻す',
                    icon: FLucideIcons.undo2,
                    onPressed: trash.isEmpty ? null : _undo,
                  ),
                ],
              ),
              SizedBox(
                height: 440,
                child: DetentDataTable<String>(
                  columns: const [
                    DetentTableColumn(label: '名前', flex: 2),
                    DetentTableColumn(label: '種類'),
                    DetentTableColumn(label: '1 件の削除'),
                  ],
                  rows: files,
                  rowId: (f) => f,
                  cells: (f) => [
                    Text(f),
                    Text(f.endsWith('.wav') ? '録音' : 'メモ'),
                    // The row names the file, so the button says only
                    // what it does; the screen reader hears the name.
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: DetentGuard(
                        label: '$f の削除',
                        child: DetentButton(
                          label: '削除',
                          icon: FLucideIcons.trash2,
                          variant: DetentButtonVariant.danger,
                          semanticLabel: '$f を削除',
                          onPressed: () => _deleteOne(f),
                        ),
                      ),
                    ),
                  ],
                  emptyLabel: 'ファイルがありません',
                  selected: selected,
                  onSelectionChanged: (v) => setState(() => selected = v),
                ),
              ),
              DetentStatusBar(
                children: [
                  Text('${files.length} 件'),
                  const Spacer(),
                  Text(trash.isEmpty ? 'ゴミ箱は空' : 'ゴミ箱 ${trash.length} 件'),
                ],
              ),
            ],
          ),
        ),
        const SpecGroup(
          title: 'この作例の決まり',
          children: [
            SpecCell(
              label: '対象・件数・回復',
              example: Text('見出しに件数、本文に対象の名前（3 件まで）と、ゴミ箱から戻せることを書く。'),
            ),
            SpecCell(
              label: '操作名と初期フォーカス',
              example: Text(
                'ボタンは「キャンセル」と「削除」。初期フォーカスは「キャンセル」で、Enter を続けて押しても消えない。',
              ),
            ),
            SpecCell(
              label: '1 件は安全カバー、まとめては確認',
              example: Text(
                '行の「削除」はカバーの下にあり、一度目でカバーが開き、二度目で消す。選んだ複数を消すときはツールバーからダイアログで確かめる。',
              ),
            ),
            SpecCell(
              label: '元に戻す',
              example: Text('削除のあとは通知とツールバーの両方から元に戻せる。通知だけに頼らない。'),
            ),
          ],
        ),
      ],
    );
  }
}
