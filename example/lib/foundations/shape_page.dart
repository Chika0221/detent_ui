import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// Radii, spacing, density, layout bounds and icons (DESIGN_SYSTEM.md §5.3
/// and §5.5).
class ShapePage extends StatelessWidget {
  const ShapePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    const radii = <(String, double, String)>[
      ('mark', DetentRadius.mark, 'メーターの目・細い印'),
      ('control', DetentRadius.control, 'ボタン・入力・行'),
      ('menu', DetentRadius.menu, 'メニュー・Toast'),
      ('frame', DetentRadius.frame, 'Frame・Panel'),
      ('panel', DetentRadius.panel, 'Dialog・窓'),
      ('chassis', DetentRadius.chassis, '機材の筐体'),
    ];
    const spaces = <(String, double)>[
      ('s4', DetentTokens.primitive_space_s4),
      ('s8', DetentTokens.primitive_space_s8),
      ('s16', DetentTokens.primitive_space_s16),
      ('s24', DetentTokens.primitive_space_s24),
      ('s32', DetentTokens.primitive_space_s32),
      ('s40', DetentTokens.primitive_space_s40),
      ('s48', DetentTokens.primitive_space_s48),
      ('s64', DetentTokens.primitive_space_s64),
    ];
    return SpecPage(
      part: '基礎',
      number: 3,
      title: '形と余白',
      lead:
          '基本の間隔は 8px。角丸は DetentRadius の6段だけを使い、部品に他の値を書かない。'
          '線幅 1・キーの厚み 2・フォーカス幅 2＋offset 2 は 8px 刻みの対象外。',
      children: [
        SpecGroup(
          title: '角丸',
          lead: '中に置く部品の角丸は、外の入れ物より小さくする（Frame 8 の中に control 6）。',
          minCellWidth: 160,
          maxColumns: 6,
          children: [
            for (final (name, r, use) in radii)
              SpecCell(
                label: name,
                tag: '${r.toStringAsFixed(0)}px',
                example: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(r),
                        border: Border.all(color: t.controlBorder),
                      ),
                    ),
                    Text(
                      use,
                      style: t.textTheme.caption.copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
        SpecGroup(
          title: '余白',
          lead:
              'ボタン・入力欄の左右は 12（control.paddingInline）、上下は 8。'
              'パネル間 16、セクション間とページの内側は 24。',
          maxColumns: 2,
          children: [
            SpecCell(
              label: 'primitive.space',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  for (final (name, v) in spaces)
                    Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Text(name, style: t.textTheme.label),
                        ),
                        SizedBox(
                          width: 32,
                          child: Text(
                            v.toStringAsFixed(0),
                            style: t.textTheme.caption.copyWith(color: t.muted),
                          ),
                        ),
                        SizedBox(
                          width: v * 2,
                          height: 8,
                          child: ColoredBox(color: t.ink),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SpecCell(
              label: 'DetentSpace',
              example: SpecTable(
                rows: [
                  ['名前', '値', '用途'],
                  ['gap', '8', '基本の間隔'],
                  ['controlInline', '12', 'ボタン・入力欄の左右'],
                  ['controlBlock', '8', 'ボタン・入力欄の上下'],
                  ['panel', '16', 'パネル間'],
                  ['section', '24', 'セクション間・ページの内側'],
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: '密度',
          lead: '文字を小さくせず、領域の寸法を変える。compact はキーボードとマウス中心の密な領域で明示的に選ぶ。',
          children: [
            for (final d in DetentDensity.values)
              SpecCell(
                label: d.name,
                tag:
                    '${t.copyWith(density: d).controlHeight.toStringAsFixed(0)}px',
                example: DetentTheme(
                  data: t.copyWith(density: d),
                  child: Builder(
                    builder: (context) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        const DetentTextField(hintText: 'ファイル名'),
                        Wrap(
                          spacing: 8,
                          children: [
                            DetentButton(label: '保存', onPressed: () {}),
                            DetentIconButton(
                              icon: FLucideIcons.ellipsis,
                              tooltip: 'その他',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        SpecGroup(
          title: '厚みと配置領域',
          lead:
              '厚みのある部品は、押す面・描かれる本体・フォーカスを含む配置領域を分ける。'
              '押下中は面だけが 2px 沈み、配置領域も周りの部品も動かない。',
          maxColumns: 2,
          children: [
            SpecCell(
              label: 'Button の3つの領域',
              example: Row(
                spacing: 24,
                children: [
                  DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      border: Border.all(color: t.info),
                    ),
                    child: DetentButton(label: '書き出す', onPressed: () {}),
                  ),
                  Expanded(
                    child: Text(
                      '青い線が配置領域。中の面は 40px、底面を足した本体は 42px、'
                      'フォーカスの余白を足して 50px。',
                      style: t.textTheme.caption.copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
            ),
            const SpecCell(
              label: '標準ボタンの寸法',
              example: SpecTable(
                rows: [
                  ['領域', '高さ', '用途'],
                  ['Surface', '40', '文字の中央揃え・押す面'],
                  ['Physical body', '42', '面＋下の底面 2px'],
                  ['Layout bounds', '50', '本体＋上下 4px のフォーカス領域'],
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: 'アイコン',
          lead: 'Lucide の 16px。文字記号で代用せず、アイコンだけの操作には tooltip と読み上げの名前を付ける。',
          maxColumns: 1,
          children: [
            SpecCell(
              label: 'FLucideIcons',
              tag: '16px',
              example: Wrap(
                spacing: 20,
                runSpacing: 16,
                children: [
                  for (final (icon, name) in const [
                    (FLucideIcons.save, 'save'),
                    (FLucideIcons.plus, 'plus'),
                    (FLucideIcons.search, 'search'),
                    (FLucideIcons.settings, 'settings'),
                    (FLucideIcons.trash2, 'trash-2'),
                    (FLucideIcons.download, 'download'),
                    (FLucideIcons.folder, 'folder'),
                    (FLucideIcons.file, 'file'),
                    (FLucideIcons.circleCheck, 'circle-check'),
                    (FLucideIcons.circleAlert, 'circle-alert'),
                    (FLucideIcons.triangleAlert, 'triangle-alert'),
                    (FLucideIcons.info, 'info'),
                  ])
                    Specimen(name, Icon(icon)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
