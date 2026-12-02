import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';
import 'controls_page.dart';

/// C28–C32, C48, C51, C52: the window, its regions and containers.
class LayoutPage extends StatelessWidget {
  const LayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '部品',
      number: 11,
      title: '作業領域',
      lead:
          '窓の骨組みと入れ物。窓の領域は塗らずに一辺の罫線で区切り、入れ物は輪郭だけの Frame にする（§5.11）。'
          '$componentLead',
      children: [
        SpecGroup(
          title: '窓',
          maxColumns: 2,
          minCellWidth: 420,
          children: [
            SpecCell(
              id: 28,
              label: 'AppShell',
              example: SpecWindow(
                height: 240,
                child: DetentAppShell(
                  navigation: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DetentSidebarItem(
                          label: 'ライブラリ',
                          selected: true,
                          onPressed: () {},
                        ),
                        DetentSidebarItem(label: '書き出し', onPressed: () {}),
                      ],
                    ),
                  ),
                  body: const Padding(
                    padding: EdgeInsets.all(16),
                    child: SpecLines(widths: [.9, .6, .75, .4]),
                  ),
                  statusBar: const DetentStatusBar(children: [Text('準備完了')]),
                ),
              ),
              note:
                  'menu・toolbar・navigation・inspector・statusBar を持てる。'
                  '幅 1100 未満では inspector がボタンから開く補助面になる。',
            ),
            SpecCell(
              id: 31,
              label: 'SplitView',
              example: SpecWindow(
                height: 240,
                child: DetentSplitView(
                  minLeading: 100,
                  minTrailing: 120,
                  initialExtent: 160,
                  leading: const Padding(
                    padding: EdgeInsets.all(12),
                    child: SpecLines(),
                  ),
                  trailing: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('詳細', style: t.textTheme.componentTitle),
                  ),
                ),
              ),
              states: const [
                Specimen(
                  '幅を変えている間の寸法線',
                  SizedBox(
                    width: 160,
                    child: DetentDimensionLine(label: '160'),
                  ),
                ),
                Specimen(
                  '最小に当たった',
                  SizedBox(
                    width: 100,
                    child: DetentDimensionLine(
                      label: '100',
                      limit: DetentDimensionLimit.min,
                    ),
                  ),
                ),
                Specimen(
                  'extentLabel で列数に',
                  SizedBox(
                    width: 160,
                    child: DetentDimensionLine(label: '20 列'),
                  ),
                ),
              ],
              note:
                  '境界は Grip（P1）。ドラッグ、または フォーカスして ← → で幅を変える。取っ手は塗らない。'
                  '幅を変えている間だけ寸法線が今の幅を示し、離して 600ms で消える（§5.17）。',
            ),
          ],
        ),
        SpecGroup(
          title: '窓の領域',
          children: [
            SpecCell(
              id: 30,
              label: 'Toolbar',
              example: DetentToolbar(
                children: [
                  DetentButton(
                    label: '新規',
                    icon: FLucideIcons.plus,
                    onPressed: () => showSaved(context, '新規ファイルを作成しました'),
                  ),
                  DetentIconButton(
                    icon: FLucideIcons.undo2,
                    tooltip: '元に戻す',
                    onPressed: () {},
                  ),
                  DetentDropdownMenu(
                    label: '表示',
                    items: [
                      for (final o in viewOptions)
                        DetentMenuItem(
                          label: o.label,
                          icon: o.icon,
                          checked: o.value == 0,
                          onPressed: () {},
                        ),
                    ],
                  ),
                ],
              ),
              note: '下辺だけに罫線。',
            ),
            SpecCell(
              id: 32,
              label: 'StatusBar',
              example: const DetentStatusBar(
                children: [
                  Icon(FLucideIcons.circleCheck, size: 16),
                  SizedBox(width: 8),
                  Text('すべて保存済み'),
                  Spacer(),
                  Text('125%'),
                ],
              ),
              states: const [
                Specimen(
                  'showMark: false',
                  SizedBox(
                    width: 240,
                    child: DetentStatusBar(
                      showMark: false,
                      children: [Text('2つ目の StatusBar')],
                    ),
                  ),
                ),
              ],
              note: '上辺だけに罫線。右端の Mark（P3）は1ウィンドウに1つ。',
            ),
            SpecCell(
              id: 48,
              label: 'ScrollArea',
              height: 180,
              example: DetentScrollArea(
                alwaysVisible: true,
                child: Column(
                  children: [
                    for (var i = 1; i <= 20; i++)
                      DetentListRow(label: 'トラック $i'),
                  ],
                ),
              ),
            ),
          ],
        ),
        SpecGroup(
          title: '入れ物',
          children: [
            const SpecCell(
              id: 51,
              label: 'Frame',
              example: DetentFrame(child: Text('塗らずに輪郭だけで内容をまとめる。')),
              note: '角丸 8・1px の border.subtle。触れられず、入れ子にしない。',
            ),
            const SpecCell(
              id: 52,
              label: 'JoinedFrames',
              example: _JoinedFramesDemo(),
              note:
                  '並べた Frame を上下がくびれた橋でつなぎ、一つの体に見せる。'
                  '足すと隣から芽のように出て、消すと隣へ戻る。',
            ),
            SpecCell(
              id: 29,
              label: 'Panel',
              example: DetentPanel(
                header: const Text('表示設定'),
                footer: Text(
                  '即時に反映されます',
                  style: t.textTheme.caption.copyWith(color: t.muted),
                ),
                child: DetentSwitch(
                  value: true,
                  label: 'グリッドを表示',
                  onChanged: (_) {},
                ),
              ),
              note: 'Frame に見出しと足元を付けたもの。塗りはない。',
            ),
            SpecCell(
              label: 'Divider',
              example: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Text('上の内容'), DetentDivider(), Text('下の内容')],
              ),
              note: '入れ物の中を分けるときは枠を重ねずにこれを使う。',
            ),
          ],
        ),
        SpecGroup(
          title: '補助：選べる行',
          lead: '一覧に自前の行を作るときの土台。ここでは viewOptions を DetentTile で並べた。',
          children: [
            SpecCell(
              label: 'Tile',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final o in viewOptions)
                    DetentTile(
                      lamp: true,
                      leading: Icon(o.icon),
                      title: Text(o.label),
                      selected: o.value == 0,
                      onTap: () {},
                    ),
                ],
              ),
              note: 'DetentTile(lamp: true) で行に表示灯が付く。',
            ),
          ],
        ),
      ],
    );
  }
}

/// C52: add and remove cells to see them bud out and fold back.
class _JoinedFramesDemo extends StatefulWidget {
  const _JoinedFramesDemo();

  @override
  State<_JoinedFramesDemo> createState() => _JoinedFramesDemoState();
}

class _JoinedFramesDemoState extends State<_JoinedFramesDemo> {
  final _cells = <int>[1, 2];
  var _next = 3;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: 88,
        child: DetentJoinedFrames(
          padding: const EdgeInsets.all(12),
          children: [for (final i in _cells) Text('パネル $i', key: ValueKey(i))],
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          DetentButton(
            label: '足す',
            onPressed: _cells.length < 4
                ? () => setState(() => _cells.add(_next++))
                : null,
          ),
          const SizedBox(width: 8),
          DetentButton(
            label: '消す',
            onPressed: _cells.length > 1
                ? () => setState(_cells.removeLast)
                : null,
          ),
        ],
      ),
    ],
  );
}
