import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';
import 'controls_page.dart';

/// C20–C27: moving between places and reaching commands.
class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  String tab = 'design';
  int rail = 0, sidebar = 0;
  bool grid = true;

  List<DetentMenuItem> menu(BuildContext context) => [
    DetentMenuItem(
      label: '新規ファイル',
      icon: FLucideIcons.plus,
      shortcut: 'Ctrl + N',
      onPressed: () => showSaved(context, '新規ファイルを作成しました'),
    ),
    DetentMenuItem(
      label: '保存',
      icon: FLucideIcons.save,
      shortcut: 'Ctrl + S',
      onPressed: () => showSaved(context),
    ),
    DetentMenuItem(
      label: '表示',
      children: [
        DetentMenuItem(
          label: 'グリッド',
          checked: grid,
          onPressed: () => setState(() => grid = !grid),
        ),
      ],
    ),
    DetentMenuItem(
      label: '削除',
      icon: FLucideIcons.trash2,
      danger: true,
      onPressed: () => showSaved(context, '削除しました'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final items = menu(context);
    return SpecPage(
      part: '部品',
      number: 10,
      title: 'ナビゲーション',
      lead:
          '場所の移動と操作の呼び出し。移動先の選択は表示灯で示し、メニューは浮く板（§5.11 B）で開く。'
          '$componentLead',
      children: [
        SpecGroup(
          title: '移動',
          children: [
            SpecCell(
              id: 20,
              label: 'Tabs',
              example: DetentTabs(
                tabs: [
                  DetentTab(
                    'design',
                    'デザイン.json',
                    dirty: true,
                    onClose: () => showSaved(context, 'タブを閉じました'),
                  ),
                  const DetentTab('spec', '仕様.md'),
                  const DetentTab('notes', 'メモ.txt'),
                ],
                value: tab,
                onChanged: (v) => setState(() => tab = v),
              ),
              note: '← → で移動。未保存の印は「 *」。',
            ),
            SpecCell(
              id: 21,
              label: 'NavigationRail',
              example: DetentNavigationRail(
                options: viewOptions,
                value: rail,
                onChanged: (v) => setState(() => rail = v),
              ),
            ),
            SpecCell(
              id: 22,
              label: 'SidebarItem',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (label, icon, count)) in const [
                    ('コンポーネント', FLucideIcons.layoutGrid, 51),
                    ('トークン', FLucideIcons.palette, 355),
                    ('画面作例', FLucideIcons.panelsTopLeft, null),
                  ].indexed)
                    DetentSidebarItem(
                      label: label,
                      icon: icon,
                      count: count,
                      selected: i == sidebar,
                      onPressed: () => setState(() => sidebar = i),
                    ),
                  DetentSidebarItem(
                    label: '設定フォーム',
                    depth: 1,
                    selected: sidebar == 3,
                    onPressed: () => setState(() => sidebar = 3),
                  ),
                ],
              ),
              note: '字下げは depth、件数は count。',
            ),
            SpecCell(
              id: 23,
              label: 'Breadcrumb',
              example: DetentBreadcrumb(
                items: [
                  DetentBreadcrumbItem('ワークスペース', onPressed: () {}),
                  DetentBreadcrumbItem('UI', onPressed: () {}),
                  const DetentBreadcrumbItem('Controls'),
                ],
              ),
              states: [
                Specimen(
                  '長い階層（省略）',
                  DetentBreadcrumb(
                    maxVisible: 3,
                    items: [
                      for (final s in ['ホーム', '案件', '2026', '12月', '書き出し'])
                        DetentBreadcrumbItem(s, onPressed: () {}),
                      const DetentBreadcrumbItem('master.wav'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        SpecGroup(
          title: 'メニューとコマンド',
          children: [
            SpecCell(
              id: 24,
              label: 'MenuBar',
              example: SizedBox(
                width: double.infinity,
                child: DetentMenuBar(
                  menus: [
                    DetentMenuItem(label: 'ファイル', children: items),
                    DetentMenuItem(label: '編集', children: items),
                    DetentMenuItem(label: '表示', children: items),
                  ],
                ),
              ),
              note: '窓の領域（§5.11 A）なので塗らず、下辺の罫線だけ。',
            ),
            SpecCell(
              id: 25,
              label: 'DropdownMenu',
              example: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DetentDropdownMenu(label: '操作', items: items),
                  DetentDropdownMenu(
                    label: '書き出し',
                    icon: FLucideIcons.download,
                    items: items,
                  ),
                ],
              ),
              note: 'チェック項目・入れ子・危険な操作・ショートカットを持てる。',
            ),
            SpecCell(
              id: 26,
              label: 'ContextMenu',
              example: DetentContextMenu(
                items: items,
                child: const DetentFrame(
                  child: SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: Center(child: Text('右クリック / Shift + F10')),
                  ),
                ),
              ),
            ),
            SpecCell(
              id: 27,
              label: 'CommandPalette',
              example: DetentButton(
                label: 'コマンドを開く',
                icon: FLucideIcons.command,
                onPressed: () => DetentCommandPalette.show(
                  context,
                  commands: [
                    DetentCommand(
                      id: 'save',
                      label: '保存',
                      shortcut: 'Ctrl + S',
                      icon: FLucideIcons.save,
                      onPressed: () => showSaved(context),
                    ),
                    DetentCommand(
                      id: 'new',
                      label: '新規ファイル',
                      shortcut: 'Ctrl + N',
                      icon: FLucideIcons.plus,
                      onPressed: () => showSaved(context, '新規ファイルを作成しました'),
                    ),
                    DetentCommand(
                      id: 'settings',
                      label: '設定を開く',
                      group: 'アプリケーション',
                      icon: FLucideIcons.settings,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              note: '画面のボタンと同じ操作名を使う。キーボードだけで選択・確定・終了できる。',
            ),
          ],
        ),
      ],
    );
  }
}
