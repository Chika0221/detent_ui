import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// The selection lamp and the focus ring (DESIGN_SYSTEM.md §5.4, §5.10).
class SelectionPage extends StatefulWidget {
  const SelectionPage({super.key});

  @override
  State<SelectionPage> createState() => _SelectionPageState();
}

class _SelectionPageState extends State<SelectionPage> {
  int destination = 0, view = 0;
  String tab = 'a';
  bool bold = true, check = true;

  static const _views = [
    DetentOption(0, '一覧', icon: FLucideIcons.list),
    DetentOption(1, 'グリッド', icon: FLucideIcons.layoutGrid),
    DetentOption(2, '比較', icon: FLucideIcons.columns2),
  ];

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '基礎',
      number: 5,
      title: '選択とフォーカス',
      lead:
          '選んだ項目は、先頭の表示灯と semibold の文字で示す。面を塗らず、浮かせも沈めもしない。'
          'フォーカスは灯とは別の 2px の外周で、両方を同時に示せる。Tab キーで動かして確かめる。',
      children: [
        SpecGroup(
          title: '表示灯',
          lead: '直径 6px。点灯は text.primary の塗り、消灯は border.control の 1px の輪郭だけ。黄色にしない。',
          children: [
            SpecCell(
              label: 'SelectionLamp',
              example: const Wrap(
                spacing: 28,
                runSpacing: 16,
                children: [
                  Specimen('点灯', DetentSelectionLamp(lit: true)),
                  Specimen('消灯', DetentSelectionLamp(lit: false)),
                  Specimen(
                    '無効',
                    DetentSelectionLamp(lit: true, enabled: false),
                  ),
                  Specimen(
                    '脈動（REC）',
                    DetentSelectionLamp(lit: true, pulse: true),
                  ),
                ],
              ),
              note: '脈動は ShortcutRecorder の記録中だけ。reduced motion と高コントラストでは点灯のまま止まる。',
            ),
            const SpecCell(
              label: '寸法',
              example: SpecTable(
                rows: [
                  ['名前', '値'],
                  ['selection.lamp.size', '6px'],
                  ['selection.lamp.gap', '8px'],
                  ['点灯・消灯', '160ms（selection）'],
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: '灯を使う部品',
          lead: '移動先（Sidebar・NavigationRail・Tabs）にも › や ✓ を付けない。',
          children: [
            SpecCell(
              label: 'SidebarItem',
              tag: '→ C22',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, label) in ['受信箱', '下書き', '送信済み'].indexed)
                    DetentSidebarItem(
                      label: label,
                      selected: i == destination,
                      onPressed: () => setState(() => destination = i),
                    ),
                ],
              ),
            ),
            SpecCell(
              label: 'SegmentedControl',
              tag: '→ C05',
              example: DetentSegmentedControl(
                options: _views,
                value: view,
                onChanged: (v) => setState(() => view = v),
              ),
            ),
            SpecCell(
              label: 'Tabs',
              tag: '→ C20',
              example: DetentTabs(
                tabs: const [
                  DetentTab('a', '仕様.md'),
                  DetentTab('b', '色.json', dirty: true),
                ],
                value: tab,
                onChanged: (v) => setState(() => tab = v),
              ),
              note: '未保存の印は灯と見分けるため「 *」にする。',
            ),
            SpecCell(
              label: 'ToggleButton / Button(selected)',
              tag: '→ C03',
              example: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DetentToggleButton(
                    label: '太字',
                    icon: FLucideIcons.bold,
                    value: bold,
                    onChanged: (v) => setState(() => bold = v),
                  ),
                  DetentButton(
                    label: 'グリッド',
                    selected: bold,
                    onPressed: () => setState(() => bold = !bold),
                  ),
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: '灯を使わない部品',
          lead:
              'Checkbox・RadioGroup・Switch と、メニューのチェック項目は、値そのものを形で示す。'
              'Select / ComboBox の候補は値を選んで閉じる部品なので ✓ を残す。',
          children: [
            SpecCell(
              label: 'Checkbox',
              tag: '→ C06',
              example: DetentCheckbox(
                value: check,
                label: '自動保存',
                onChanged: (v) => setState(() => check = v ?? false),
              ),
            ),
            SpecCell(
              label: 'DataTable',
              tag: '→ C35',
              example: Text(
                'チェックボックスの列が選択を担うので灯を付けず、選んだ行の文字を semibold にする。',
                style: t.textTheme.caption,
              ),
            ),
          ],
        ),
        SpecGroup(
          title: 'フォーカス',
          lead:
              '青を使わず、ライト #5F6765・ダーク #C4CBC7 のグレー。高コントラストでは黒か白。'
              '2px の輪郭と 2px の offset を保ち、遷移させない（現在地はすぐ見える必要がある）。',
          children: [
            SpecCell(
              label: 'FocusRing',
              example: Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  Specimen(
                    'フォーカスあり',
                    DetentFocusRing(
                      focused: true,
                      child: DetentButton(label: '保存', onPressed: () {}),
                    ),
                  ),
                  Specimen(
                    'フォーカスなし',
                    DetentFocusRing(
                      focused: false,
                      child: DetentButton(label: '保存', onPressed: () {}),
                    ),
                  ),
                ],
              ),
            ),
            SpecCell(
              label: '選択＋フォーカス',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetentFocusRing(
                    focused: true,
                    child: DetentSidebarItem(
                      label: '受信箱',
                      selected: true,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              note: '灯は選択、外周はキーボードの現在地。重ならないので両方を同時に読める。',
            ),
          ],
        ),
        SpecGroup(
          title: '使わない場面',
          maxColumns: 4,
          minCellWidth: 240,
          children: const [
            SpecDont('黄色の灯', '黄色は主要操作だけに使う（原則3）。', '墨色の灯'),
            SpecDont('選択に面を塗る', 'ライトでは面が淡く、選択が弱い。', '灯＋semibold'),
            SpecDont('選択を輪郭で囲む', 'フォーカスの外周と区別しにくい。', '灯＋semibold'),
            SpecDont('フォーカスを黄色の線で示す', '黄色の選択面と区別できない。', 'focus.ring のグレー'),
          ],
        ),
      ],
    );
  }
}
