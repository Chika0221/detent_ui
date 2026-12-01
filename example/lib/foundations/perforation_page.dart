import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// Perforation: holes mean a physical opening and do two jobs only
/// (DESIGN_SYSTEM.md §5.8).
///
/// P1 Grip : where a boundary or a row can be held and moved.
/// P3 Mark : the one engraved grille on the window chassis.
class PerforationPage extends StatefulWidget {
  const PerforationPage({super.key});

  @override
  State<PerforationPage> createState() => _PerforationPageState();
}

class _PerforationPageState extends State<PerforationPage> {
  final tracks = ['Kick', 'Snare', 'Hat', 'Bass'];

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '基礎',
      number: 6,
      title: 'Perforation',
      lead:
          '実物の機材で穴が開いているのは、指を掛ける所と、筐体のスピーカーや通気口。'
          'Detent でも穴はこの二つの意味に限り、見ればすぐに「動かせる」か「機材の印」かが分かるようにする。',
      children: [
        const SpecGroup(
          title: '穴の役割',
          maxColumns: 1,
          children: [
            SpecCell(
              label: '2つの役割',
              example: SpecTable(
                widths: {
                  0: FixedColumnWidth(80),
                  1: FlexColumnWidth(1.4),
                  2: FlexColumnWidth(1),
                  3: FlexColumnWidth(1.3),
                },
                rows: [
                  ['役割', '置く所', '穴', '色'],
                  [
                    'P1 Grip',
                    'SplitView の境界・ListRow の並べ替え',
                    'xs 2px / gap 4',
                    '地の色、操作中は文字色',
                  ],
                  [
                    'P3 Mark',
                    'StatusBar の右端（1ウィンドウに1つ）',
                    'sm 3px / 六角',
                    '色なし・動きなし',
                  ],
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: 'P1  Grip — 掴む所',
          lead:
              '境界の幅や行の順序を、手で動かせる所にだけ置く。普段は地の穴の色で、'
              'ポインタが乗ったとき・ドラッグ中・フォーカス中だけ文字色で埋まる。',
          children: [
            SpecCell(
              id: 49,
              label: 'Grip',
              example: Text(
                '2列 × 5段（並べ替えは3段）、穴 xs 2px・間隔 4px、太さ 8px',
                style: t.textTheme.caption,
              ),
              states: const [
                Specimen(
                  '待機',
                  SizedBox(
                    width: 48,
                    height: 32,
                    child: Center(child: DetentGrip()),
                  ),
                ),
                Specimen(
                  '操作中',
                  SizedBox(
                    width: 48,
                    height: 32,
                    child: Center(child: DetentGrip(active: true)),
                  ),
                ),
                Specimen(
                  '無効',
                  SizedBox(
                    width: 48,
                    height: 32,
                    child: Center(child: DetentGrip(enabled: false)),
                  ),
                ),
                Specimen(
                  '横向き',
                  SizedBox(
                    width: 48,
                    height: 32,
                    child: Center(child: DetentGrip(axis: Axis.horizontal)),
                  ),
                ),
              ],
            ),
            SpecCell(
              label: 'SplitView の境界',
              tag: '→ C31',
              example: SpecWindow(
                height: 160,
                child: DetentSplitView(
                  initialExtent: 120,
                  minLeading: 80,
                  minTrailing: 100,
                  leading: _pane(t, 'BROWSER'),
                  trailing: _pane(t, 'ARRANGE'),
                ),
              ),
              note: 'ドラッグか、フォーカスして ← → で幅を変える。',
            ),
            SpecCell(
              label: 'ListRow の並べ替え',
              tag: '→ C33',
              example: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, name) in tracks.indexed)
                    DetentListRow(
                      key: ValueKey(name),
                      label: name,
                      onPressed: () {},
                      onMoveUp: i == 0
                          ? null
                          : () => setState(
                              () => tracks.insert(i - 1, tracks.removeAt(i)),
                            ),
                      onMoveDown: i == tracks.length - 1
                          ? null
                          : () => setState(
                              () => tracks.insert(i + 1, tracks.removeAt(i)),
                            ),
                    ),
                ],
              ),
              note: 'Grip を縦にドラッグするか、Alt + ↑↓ で1行ずつ動く。',
            ),
          ],
        ),
        SpecGroup(
          title: 'P3  Mark — 筐体の刻印',
          lead:
              '機材のスピーカーのように、ウィンドウの筐体に一つだけ刻む。StatusBar の右端に既定で入り、'
              '色も動きも意味も持たない。',
          children: [
            SpecCell(
              id: 50,
              label: 'ChassisMark',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: t.border),
                      borderRadius: BorderRadius.circular(DetentRadius.frame),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: DetentChassisMark(),
                    ),
                  ),
                  Text(
                    '52 × 14px、穴 sm 3px・間隔 4px・六角配置',
                    style: t.textTheme.caption,
                  ),
                ],
              ),
            ),
            const SpecCell(
              label: 'StatusBar の右端',
              tag: '→ C32',
              example: DetentStatusBar(
                children: [Text('すべて保存済み'), Spacer(), Text('48 kHz')],
              ),
              note: '同じウィンドウに二つ目の StatusBar を置くときだけ showMark: false。',
            ),
          ],
        ),
        SpecGroup(
          title: '使わない場面',
          lead: '穴は上の二つ以外に使わない。同じ点の並びに別の意味を持たせると、どれも読めなくなる。',
          maxColumns: 4,
          minCellWidth: 240,
          children: const [
            SpecDont('内容の額縁', '文字の周りを穴で囲むと切手のように見える。', '罫線と余白（§5.7）'),
            SpecDont(
              '値や状態を点灯で示す',
              '進捗・レベル・接続状態を穴の点灯で表すと、Progress などと二通りになる。',
              'Progress / Meter / TaskStatus',
            ),
            SpecDont(
              'ポインタに反応する飾り',
              '動かせない所の穴が光ると、Grip と区別できない。',
              'Grip だけが反応する',
            ),
            SpecDont(
              'Mark を複数置く',
              'パネルやカードごとに刻むと、筐体の印ではなく模様になる。',
              'StatusBar の右端に一つ',
            ),
          ],
        ),
      ],
    );
  }

  Widget _pane(DetentThemeData t, String title) => SingleChildScrollView(
    primary: false,
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(title, style: t.textTheme.label.copyWith(color: t.muted)),
        const SpecLines(),
      ],
    ),
  );
}
