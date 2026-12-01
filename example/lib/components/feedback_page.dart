import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';
import 'controls_page.dart';

/// C36–C47: values, progress, notices and overlays.
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  double value = 68;
  bool dots = true;

  void _dialog() => DetentDialog.show<void>(
    context,
    builder: (ctx) => DetentDialog(
      title: '変更を保存しますか？',
      actions: [
        DetentButton(
          label: '保存しない',
          autofocus: true,
          onPressed: () => Navigator.pop(ctx),
        ),
        DetentButton(
          label: '保存',
          variant: DetentButtonVariant.primary,
          onPressed: () {
            Navigator.pop(ctx);
            showSaved(context);
          },
        ),
      ],
      child: const Text('作業内容に未保存の変更があります。'),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    const tones = [
      (DetentTone.neutral, 'neutral'),
      (DetentTone.success, 'success'),
      (DetentTone.warning, 'warning'),
      (DetentTone.danger, 'danger'),
    ];
    return SpecPage(
      part: '部品',
      number: 13,
      title: '状態と通知',
      lead:
          '値・進み具合・結果を伝える部品。状態は色だけで伝えず、文言かアイコンを添える。'
          '表示窓（§5.11 C）と状態の面（D）、浮く板（B）がここに集まる。'
          '$componentLead',
      children: [
        SpecGroup(
          title: '値と進み具合',
          children: [
            SpecCell(
              id: 38,
              label: 'Progress',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  DetentSlider(
                    value: value,
                    max: 100,
                    label: '進捗',
                    onChanged: (v) => setState(() => value = v),
                  ),
                  DetentProgress(value: value / 100),
                ],
              ),
              states: [
                const Specimen(
                  '不明（線）',
                  SizedBox(width: 160, child: DetentProgress()),
                ),
                const Specimen(
                  '不明（円）',
                  DetentProgress(variant: DetentProgressVariant.circular),
                ),
                Specimen(
                  '状態色',
                  SizedBox(
                    width: 160,
                    child: DetentProgress(value: .4, color: t.danger),
                  ),
                ),
              ],
              note: '進捗が分からないときは不明（null）にし、百分率で偽装しない。',
            ),
            SpecCell(
              id: 39,
              label: 'DotMatrix',
              example: DetentDisplayWindow(
                constraints: const BoxConstraints.tightFor(
                  width: double.infinity,
                  height: 88,
                ),
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DetentDotMatrix(text: '${value.round()}%'),
                ),
              ),
              states: [
                Specimen(
                  'dotSize 2',
                  DetentDisplayWindow(
                    padding: const EdgeInsets.all(10),
                    child: const DetentDotMatrix(text: 'REC', dotSize: 2),
                  ),
                ),
                Specimen(
                  '状態色',
                  DetentDisplayWindow(
                    padding: const EdgeInsets.all(10),
                    child: DetentDotMatrix(
                      text: 'ERR',
                      dotSize: 2,
                      color: t.danger,
                    ),
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 40,
              label: 'Meter',
              example: DetentMeter(value: value),
              states: const [
                Specimen(
                  '停止中',
                  SizedBox(
                    width: 200,
                    child: DetentMeter(value: 40, active: false, segments: 16),
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 47,
              label: 'TaskStatus',
              example: DetentTaskStatus(
                state: DetentTaskState.running,
                label: '書き出し',
                progress: value / 100,
                detail: '17 / 25 files',
                onCancel: () => showSaved(context, '書き出しを取り消しました'),
              ),
              states: [
                for (final (state, caption) in const [
                  (DetentTaskState.idle, '待機'),
                  (DetentTaskState.canceling, '取り消し中'),
                  (DetentTaskState.canceled, '取り消し済み'),
                  (DetentTaskState.success, '成功'),
                  (DetentTaskState.error, '失敗'),
                ])
                  Specimen(
                    caption,
                    SizedBox(
                      width: 360,
                      child: DetentTaskStatus(
                        state: state,
                        label: '書き出し',
                        detail: state == DetentTaskState.error
                            ? '保存先に書き込めません'
                            : '25 files',
                        onRetry: state == DetentTaskState.error ? () {} : null,
                      ),
                    ),
                  ),
              ],
              note: '実際の状態を idle・running・canceling・canceled・success・error に写す。',
            ),
            SpecCell(
              id: 46,
              label: 'Skeleton',
              example: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  DetentSkeleton(width: 240),
                  DetentSkeleton(width: 160),
                  DetentSkeleton(width: 190),
                ],
              ),
              note: '形が決まっている内容の読み込みだけに使う。',
            ),
          ],
        ),
        SpecGroup(
          title: '結果と通知',
          children: [
            SpecCell(
              id: 36,
              label: 'Badge',
              example: const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DetentBadge(label: '保存済み', tone: DetentTone.success),
                  DetentBadge(label: '要確認', tone: DetentTone.danger),
                ],
              ),
              states: [
                for (final (tone, name) in tones)
                  Specimen(name, DetentBadge(label: name, tone: tone)),
                const Specimen(
                  'アイコン付き',
                  DetentBadge(
                    label: '同期中',
                    icon: FLucideIcons.refreshCw,
                    tone: DetentTone.neutral,
                  ),
                ),
              ],
              note: 'Badge の点は状態色で塗り、墨色の表示灯（選択）と区別する。',
            ),
            SpecCell(
              id: 42,
              label: 'InlineAlert',
              example: DetentInlineAlert(
                title: '保存できませんでした',
                message: '保存先を確認して再試行してください。',
                action: DetentPlainButton(
                  onPressed: () => showSaved(context),
                  child: const Text('再試行'),
                ),
              ),
              states: [
                for (final (tone, name) in tones)
                  Specimen(
                    name,
                    SizedBox(
                      width: 260,
                      child: DetentInlineAlert(title: '$name の知らせ', tone: tone),
                    ),
                  ),
              ],
            ),
            SpecCell(
              id: 41,
              label: 'Toast',
              example: DetentButton(
                label: '通知を出す',
                onPressed: () => showSaved(context),
              ),
              states: [
                for (final (tone, name) in tones)
                  Specimen(
                    name,
                    SizedBox(
                      width: 260,
                      child: DetentToast(message: '$name の通知', tone: tone),
                    ),
                  ),
              ],
              note: 'hover とフォーカスの間は消えるまでの時間が止まる。新しい通知はすぐ置き換わる。',
            ),
            SpecCell(
              id: 45,
              label: 'EmptyState',
              example: DetentEmptyState(
                title: 'まだ項目がありません',
                description: '最初の項目を作成します。',
                action: DetentButton(
                  label: '新規作成',
                  icon: FLucideIcons.plus,
                  onPressed: () => showSaved(context, '項目を作成しました'),
                ),
              ),
              states: const [
                Specimen(
                  '検索結果なし',
                  SizedBox(
                    width: 260,
                    child: DetentEmptyState(
                      icon: FLucideIcons.searchX,
                      title: '一致する項目がありません',
                      description: '検索条件を変更してください。',
                    ),
                  ),
                ),
              ],
              note: 'フィルターなしの空と検索結果なしでは、次の操作が違う。',
            ),
          ],
        ),
        SpecGroup(
          title: '重なり',
          children: [
            SpecCell(
              id: 37,
              label: 'Tooltip',
              example: DetentTooltip(
                message: '保存',
                shortcut: 'Ctrl + S',
                child: DetentButton(label: 'ホバーして確認', onPressed: () {}),
              ),
              note: '必須の説明を tooltip だけに隠さない。',
            ),
            SpecCell(
              id: 43,
              label: 'Dialog',
              example: DetentButton(label: '確認ダイアログ', onPressed: _dialog),
              note: '初期フォーカスは安全な選択肢へ。Esc で閉じる。',
            ),
            SpecCell(
              id: 44,
              label: 'Popover',
              example: DetentPopover(
                label: '表示設定',
                child: DetentSwitch(
                  value: dots,
                  label: 'ドット表示',
                  onChanged: (v) => setState(() => dots = v),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
