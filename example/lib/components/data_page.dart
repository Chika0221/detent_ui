import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';
import 'controls_page.dart';

/// C33–C35: rows, trees and tables.
class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  final documents = ['新しいデザインの指針', 'トークンの整理', '部品の仕様'];
  String current = '新しいデザインの指針';
  Set<String> expanded = {'root', 'controls'}, selected = {'button'};
  Set<Object> rows = {'Button'};
  bool ascending = true;

  static const _components = [
    ('Button', 'controls', '安定'),
    ('Slider', 'controls', '安定'),
    ('TextField', 'inputs', '安定'),
    ('DataTable', 'data', '検証中'),
    ('Frame', 'layout', '新規'),
  ];

  @override
  Widget build(BuildContext context) {
    final sorted = [..._components]
      ..sort((a, b) => ascending ? a.$1.compareTo(b.$1) : b.$1.compareTo(a.$1));
    return SpecPage(
      part: '部品',
      number: 12,
      title: '一覧とデータ',
      lead:
          '行・木・表。選択は安定した ID で持ち、並べ替えや読み込みで別の項目へ飛ばさない。'
          '$componentLead',
      children: [
        SpecGroup(
          title: '行と木',
          children: [
            SpecCell(
              id: 33,
              label: 'ListRow',
              example: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, doc) in documents.indexed)
                    DetentListRow(
                      key: ValueKey(doc),
                      label: doc,
                      description: '部品ライブラリ',
                      leading: const Icon(FLucideIcons.file),
                      selected: doc == current,
                      onPressed: () => setState(() => current = doc),
                      onMoveUp: i == 0
                          ? null
                          : () => setState(
                              () => documents.insert(
                                i - 1,
                                documents.removeAt(i),
                              ),
                            ),
                      onMoveDown: i == documents.length - 1
                          ? null
                          : () => setState(
                              () => documents.insert(
                                i + 1,
                                documents.removeAt(i),
                              ),
                            ),
                    ),
                ],
              ),
              states: [
                Specimen(
                  '選択',
                  SizedBox(
                    width: 200,
                    child: DetentListRow(
                      label: '選んだ行',
                      selected: true,
                      onPressed: () {},
                    ),
                  ),
                ),
                Specimen(
                  '後ろに補足',
                  SizedBox(
                    width: 200,
                    child: DetentListRow(
                      label: '書き出し',
                      trailing: const DetentBadge(
                        label: '3',
                        tone: DetentTone.neutral,
                      ),
                      onPressed: () {},
                    ),
                  ),
                ),
                const Specimen(
                  '選べない行',
                  SizedBox(width: 200, child: DetentListRow(label: '表示だけ')),
                ),
              ],
              note: '並べ替えは Grip のドラッグ・Alt + ↑↓・支援技術の操作のどれでも同じ結果になる。',
            ),
            SpecCell(
              id: 34,
              label: 'TreeView',
              height: 240,
              example: DetentTreeView<String>(
                nodes: const [
                  DetentTreeNode(
                    id: 'root',
                    label: 'detent_ui',
                    icon: FLucideIcons.folder,
                    children: [
                      DetentTreeNode(
                        id: 'controls',
                        label: 'controls',
                        icon: FLucideIcons.folder,
                        children: [
                          DetentTreeNode(id: 'button', label: 'Button'),
                          DetentTreeNode(id: 'slider', label: 'Slider'),
                        ],
                      ),
                      DetentTreeNode(
                        id: 'inputs',
                        label: 'inputs',
                        icon: FLucideIcons.folder,
                        children: [
                          DetentTreeNode(id: 'field', label: 'TextField'),
                        ],
                      ),
                    ],
                  ),
                ],
                expanded: expanded,
                selected: selected,
                onExpandedChanged: (v) => setState(() => expanded = v),
                onSelectionChanged: (v) => setState(() => selected = v),
              ),
              note: '← → で開閉、↑↓ で移動。灯は字下げの後ろに置き、階層を崩さない。',
            ),
          ],
        ),
        SpecGroup(
          title: '表',
          maxColumns: 1,
          children: [
            SpecCell(
              id: 35,
              label: 'DataTable',
              height: 320,
              example: DetentDataTable<(String, String, String)>(
                columns: [
                  DetentTableColumn(
                    label: '名前',
                    flex: 2,
                    ascending: ascending,
                    onSort: () => setState(() => ascending = !ascending),
                  ),
                  const DetentTableColumn(label: '分類'),
                  const DetentTableColumn(label: '状態'),
                ],
                rows: sorted,
                rowId: (r) => r.$1,
                cells: (r) => [
                  Text(r.$1),
                  Text(r.$2),
                  DetentBadge(
                    label: r.$3,
                    tone: switch (r.$3) {
                      '安定' => DetentTone.success,
                      '検証中' => DetentTone.warning,
                      _ => DetentTone.neutral,
                    },
                  ),
                ],
                selected: rows,
                onSelectionChanged: (v) => setState(() => rows = v),
              ),
              note: '見出しは固定、行は遅延して組み立てる。並べ替えても選択は同じ行に残る。',
            ),
          ],
        ),
        SpecGroup(
          title: '表の状態',
          lead: 'loading・empty・error を区別する。',
          children: [
            for (final (caption, table) in [
              (
                '読み込み中',
                DetentDataTable<String>(
                  columns: const [DetentTableColumn(label: '名前')],
                  rows: const [],
                  rowId: (r) => r,
                  cells: (r) => [Text(r)],
                  loading: true,
                ),
              ),
              (
                '空',
                DetentDataTable<String>(
                  columns: const [DetentTableColumn(label: '名前')],
                  rows: const [],
                  rowId: (r) => r,
                  cells: (r) => [Text(r)],
                  emptyLabel: 'まだ部品がありません',
                ),
              ),
              (
                'エラー',
                DetentDataTable<String>(
                  columns: const [DetentTableColumn(label: '名前')],
                  rows: const [],
                  rowId: (r) => r,
                  cells: (r) => [Text(r)],
                  error: '一覧を読み込めませんでした',
                ),
              ),
            ])
              SpecCell(label: caption, height: 160, example: table),
          ],
        ),
      ],
    );
  }
}
