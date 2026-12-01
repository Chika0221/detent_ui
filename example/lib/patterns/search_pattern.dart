import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// DESIGN_SYSTEM.md §10.5: search covers data, the palette covers actions.
/// The palette uses the same action names as the buttons on screen.
class SearchPattern extends StatefulWidget {
  const SearchPattern({super.key});

  @override
  State<SearchPattern> createState() => _SearchPatternState();
}

class _SearchPatternState extends State<SearchPattern> {
  static const _files = [
    ('master_v2.wav', '書き出し', '48.2 MB'),
    ('drums_bus.wav', 'ステム', '31.0 MB'),
    ('vocal_take3.wav', '録音', '12.7 MB'),
    ('mix_notes.md', 'メモ', '4 KB'),
    ('cover_art.png', '画像', '2.1 MB'),
    ('master_v1.wav', '書き出し', '47.9 MB'),
  ];
  final search = TextEditingController();
  String query = '';
  String? current;
  final recent = <String>[];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void _run(String action) {
    setState(() {
      recent.remove(action);
      recent.insert(0, action);
      if (recent.length > 3) recent.removeLast();
    });
    showSaved(context, '「$action」を実行しました');
  }

  List<DetentCommand> get _commands => [
    DetentCommand(
      id: 'new',
      label: '新規ファイル',
      shortcut: 'Ctrl + N',
      icon: FLucideIcons.plus,
      onPressed: () => _run('新規ファイル'),
    ),
    DetentCommand(
      id: 'export',
      label: '書き出す',
      shortcut: 'Ctrl + E',
      icon: FLucideIcons.download,
      onPressed: () => _run('書き出す'),
    ),
    DetentCommand(
      id: 'reveal',
      label: 'フォルダを開く',
      icon: FLucideIcons.folderOpen,
      onPressed: () => _run('フォルダを開く'),
    ),
    DetentCommand(
      id: 'settings',
      label: '設定を開く',
      group: 'アプリケーション',
      icon: FLucideIcons.settings,
      onPressed: () => _run('設定を開く'),
    ),
  ];

  void _palette() => DetentCommandPalette.show(context, commands: _commands);

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final q = query.trim().toLowerCase();
    final matches = [
      for (final f in _files)
        if (q.isEmpty || f.$1.contains(q) || f.$2.contains(q)) f,
    ];
    return SpecPage(
      part: '画面作例',
      number: 17,
      title: '検索とコマンド',
      lead:
          '検索は対象のデータを、コマンドは実行できる操作を扱う。コマンドは画面のボタンと同じ操作名を使い、'
          'キーボードだけで選択・確定・終了できる。作例の中で Ctrl + K を押すとコマンドが開く。',
      children: [
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyK, control: true):
                _palette,
          },
          child: Focus(
            child: SpecWindow(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetentToolbar(
                    children: [
                      SizedBox(
                        width: 280,
                        child: DetentSearchField(
                          controller: search,
                          hintText: 'ファイルを検索',
                          onChanged: (v) => setState(() => query = v),
                        ),
                      ),
                      DetentButton(
                        label: '新規ファイル',
                        icon: FLucideIcons.plus,
                        onPressed: () => _run('新規ファイル'),
                      ),
                      DetentButton(
                        label: '書き出す',
                        icon: FLucideIcons.download,
                        onPressed: () => _run('書き出す'),
                      ),
                      DetentButton(
                        label: 'コマンド',
                        icon: FLucideIcons.command,
                        onPressed: _palette,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 340,
                    child: matches.isEmpty
                        ? DetentEmptyState(
                            icon: FLucideIcons.searchX,
                            title: '一致するファイルがありません',
                            description: '「$query」以外の条件で検索してください。',
                            action: DetentButton(
                              label: '検索を消す',
                              onPressed: () => setState(() {
                                query = '';
                                search.clear();
                              }),
                            ),
                          )
                        : DetentScrollArea(
                            child: Column(
                              children: [
                                for (final f in matches)
                                  DetentListRow(
                                    key: ValueKey(f.$1),
                                    label: f.$1,
                                    description: f.$2,
                                    leading: const Icon(FLucideIcons.file),
                                    trailing: Text(
                                      f.$3,
                                      style: t.textTheme.caption.copyWith(
                                        color: t.muted,
                                      ),
                                    ),
                                    selected: f.$1 == current,
                                    onPressed: () =>
                                        setState(() => current = f.$1),
                                  ),
                              ],
                            ),
                          ),
                  ),
                  DetentStatusBar(
                    children: [
                      Text(
                        query.isEmpty
                            ? '${_files.length} 件'
                            : '${matches.length} / ${_files.length} 件が一致',
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          recent.isEmpty ? '最近の操作なし' : '最近：${recent.join('、')}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SpecGroup(
          title: 'この作例の決まり',
          children: [
            SpecCell(
              label: '同じ操作名',
              example: Text('ツールバーの「新規ファイル」「書き出す」とコマンドの名前をそろえる。メニューにも同じ名前を使う。'),
            ),
            SpecCell(
              label: '候補なしと最近使ったもの',
              example: Text('検索で見つからないときは条件を変える案内を出す。最近使った操作は状態バーに残す。'),
            ),
            SpecCell(
              label: 'キーボードだけで',
              example: Text('Ctrl + K で開き、↑↓ で選び、Enter で実行、Esc で閉じる。'),
            ),
          ],
        ),
      ],
    );
  }
}
