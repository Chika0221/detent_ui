import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// The eight type roles of DESIGN_SYSTEM.md §5.2 and the dot readout.
class TypePage extends StatelessWidget {
  const TypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final type = t.textTheme;
    final roles = <(String, String, TextStyle, String)>[
      ('page', 'Page', type.page, '32 / 600'),
      ('section', 'Section', type.section, '20 / 500'),
      ('componentTitle', 'Component title', type.componentTitle, '14 / 600'),
      ('body', 'Body', type.body, '14 / 400'),
      ('control', 'Control', type.control, '14 / 500'),
      ('caption', 'Caption', type.caption, '12 / 400'),
      ('label', 'Label', type.label, '12 / 600・字間 0.6・等幅数字'),
      ('readout', 'Instrument value', type.readout, '20 / 500・等幅数字'),
    ];
    return SpecPage(
      part: '基礎',
      number: 2,
      title: '文字',
      lead:
          '英数字は Manrope、日本語は IBM Plex Sans JP（400・500・600）。部品で fontSize を直書きせず、'
          'DetentTypography の8つの役割から選ぶ。単位・ショートカット・数字にも同じ書体を使う。',
      children: [
        SpecGroup(
          title: '文字の役割',
          lead: 'Label は部品名・番号・単位などの短い刻印に限り、本文には使わない。',
          maxColumns: 1,
          children: [
            for (final (name, role, style, size) in roles)
              SpecCell(
                label: role,
                tag: size,
                example: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text('書き出しを開始 Export 0123', style: style),
                    Text(
                      'textTheme.$name',
                      style: type.caption.copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
        SpecGroup(
          title: '数字と表示',
          lead: 'ドット文字は短い数値や状態に限る。表示窓の中に置き、文章には使わない。',
          children: [
            SpecCell(
              label: 'DotMatrix',
              tag: '→ C39',
              example: DetentDisplayWindow(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: const DetentDotMatrix(text: '128 BPM', dotSize: 3),
              ),
            ),
            SpecCell(
              label: '等幅数字',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final n in ['1,111.0', '8,808.5', '42.25'])
                    Text(n, style: type.readout),
                ],
              ),
              note: '桁がそろうので、変わり続ける値でも横に揺れない。',
            ),
            SpecCell(
              label: 'ショートカット',
              example: const Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  DetentKeycap(label: 'Ctrl'),
                  DetentKeycap(label: 'Shift'),
                  DetentKeycap(label: 'P'),
                ],
              ),
              note: 'メニューでは文字の「Ctrl + Shift + P」、説明ではキーの形を使う。',
            ),
          ],
        ),
        SpecGroup(
          title: '文言',
          lead: '操作名は画面・メニュー・コマンドで同じにする（DESIGN_SYSTEM.md §11）。',
          maxColumns: 1,
          children: const [
            SpecCell(
              label: '状態ごとの文言の型',
              example: SpecTable(
                widths: {
                  0: FixedColumnWidth(96),
                  1: FlexColumnWidth(1),
                  2: FlexColumnWidth(2),
                },
                rows: [
                  ['状態', '型', '例'],
                  ['成功', '完了した内容', '変更を保存しました'],
                  ['失敗', 'できなかったこと＋回復操作', '保存できませんでした。保存先を確認して再試行してください。'],
                  ['空', '現状＋最初の操作', 'まだ項目がありません。最初の項目を作成します。'],
                  ['検索なし', '条件＋変更方法', '一致する項目がありません。検索条件を変更してください。'],
                  ['処理中', '実際の作業＋進捗', '書き出し中 / 17 / 25 files'],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
