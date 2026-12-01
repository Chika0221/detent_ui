import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// Containers and window regions (DESIGN_SYSTEM.md §5.11, §5.12): the
/// outline-only Frame, and the four exceptions that are filled.
class SurfacePage extends StatelessWidget {
  const SurfacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '基礎',
      number: 4,
      title: '面と窓の領域',
      lead:
          '基本の入れ物は塗らない DetentFrame。面を塗るのは、窓の領域・浮く板・表示窓・状態の面の'
          '4つの例外だけで、判定は上から順に行う。厚みを持つのは操作部品の底面だけ。',
      children: [
        SpecGroup(
          title: '基本：DetentFrame',
          lead:
              '塗らず、角丸 8 と 1px の border.subtle だけ。触れられず、入れ子にしない。'
              '中を分けるときは枠を重ねずに Divider で区切る。',
          children: [
            const SpecCell(
              label: 'Frame',
              tag: '→ C51',
              example: DetentFrame(
                child: Text('塗らずに輪郭だけで内容をまとめる。どの地の上でも同じに見える。'),
              ),
            ),
            SpecCell(
              label: 'Frame ＋ Divider',
              example: DetentFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('書き出し', style: t.textTheme.componentTitle),
                    const DetentDivider(),
                    const Text('中の区切りは線一本。枠を二重にしない。'),
                  ],
                ),
              ),
            ),
            const SpecCell(
              label: 'Panel',
              tag: '→ C29',
              example: DetentPanel(
                header: Text('表示設定'),
                footer: Text('即時に反映されます'),
                child: Text('Frame に見出しと足元を付けたもの。'),
              ),
            ),
          ],
        ),
        SpecGroup(
          title: 'A  窓の領域',
          lead:
              'navigation・inspector・Toolbar・MenuBar・StatusBar。窓の端に接するので塗らずに canvas のまま、'
              '作業面に向いた一辺だけに 1px の罫線を引く。角丸は付けない。',
          maxColumns: 1,
          children: [
            SpecCell(
              label: 'AppShell の領域',
              tag: '→ C28',
              example: SpecWindow(
                height: 280,
                child: DetentAppShell(
                  toolbar: DetentToolbar(
                    children: [
                      DetentButton(
                        label: '新規',
                        icon: FLucideIcons.plus,
                        onPressed: () {},
                      ),
                      DetentButton(label: '書き出し', onPressed: () {}),
                    ],
                  ),
                  navigation: const _Region('NAVIGATION', '作業面に向いた右辺に罫線'),
                  inspector: const _Region('INSPECTOR', '作業面に向いた左辺に罫線'),
                  body: const Padding(
                    padding: EdgeInsets.all(16),
                    child: DetentFrame(child: SpecLines()),
                  ),
                  statusBar: const DetentStatusBar(children: [Text('準備完了')]),
                ),
              ),
              note:
                  'Toolbar は下辺、StatusBar は上辺。領域の罫線は AppShell が引き、中身は自分で縁を描かない。',
            ),
          ],
        ),
        SpecGroup(
          title: 'B  浮く板',
          lead:
              'Menu・Popover・Tooltip・Toast・Dialog・CommandPalette。塗らないと後ろが透けるので raised で塗り、'
              '1px の border.control の輪郭を付ける。blur の影は使わない。',
          children: [
            SpecCell(
              label: 'Toast',
              tag: '→ C41',
              example: DetentToast(
                message: '変更を保存しました',
                actionLabel: '元に戻す',
                onAction: () {},
              ),
            ),
            SpecCell(
              label: 'Dialog',
              tag: '→ C43',
              example: DetentDialog(
                title: '変更を保存しますか？',
                actions: [
                  DetentButton(label: 'キャンセル', onPressed: () {}),
                  DetentButton(
                    label: '保存',
                    variant: DetentButtonVariant.primary,
                    onPressed: () {},
                  ),
                ],
                child: const Text('作業内容に未保存の変更があります。'),
              ),
            ),
            SpecCell(
              label: 'Menu',
              tag: '→ C25',
              example: DetentDropdownMenu(
                label: '開いて確かめる',
                items: [
                  DetentMenuItem(
                    label: '新規ファイル',
                    icon: FLucideIcons.plus,
                    shortcut: 'Ctrl + N',
                    onPressed: () {},
                  ),
                  DetentMenuItem(label: '削除', danger: true, onPressed: () {}),
                ],
              ),
              note: '後ろが同じ raised の部品でも、border.control の輪郭は 3:1 以上ある。',
            ),
          ],
        ),
        SpecGroup(
          title: 'C  表示窓',
          lead:
              'display の色が「値を読む所」を表す。内側の上辺に 2px の影、下辺に 1px の raised の縁を付けて地から凹ませる。'
              '高コントラストでは影の代わりに border.control の輪郭にする。',
          children: [
            SpecCell(
              label: 'DisplayWindow',
              example: DetentDisplayWindow(
                padding: const EdgeInsets.all(16),
                child: const DetentDotMatrix(text: '-12.4 dB'),
              ),
            ),
            const SpecCell(
              label: 'Meter',
              tag: '→ C40',
              example: DetentMeter(value: 72),
            ),
            const SpecCell(
              label: 'TaskStatus',
              tag: '→ C47',
              example: DetentTaskStatus(
                state: DetentTaskState.running,
                label: '書き出し',
                progress: .68,
                detail: '17 / 25 files',
              ),
            ),
          ],
        ),
        SpecGroup(
          title: 'D  状態の面',
          lead: '状態色の輪郭と薄い塗りそのものが伝える内容。',
          children: [
            const SpecCell(
              label: 'InlineAlert',
              tag: '→ C42',
              example: DetentInlineAlert(
                title: '保存できませんでした',
                message: '保存先を確認して再試行してください。',
              ),
            ),
            const SpecCell(
              label: 'Badge',
              tag: '→ C36',
              example: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DetentBadge(label: '保存済み', tone: DetentTone.success),
                  DetentBadge(label: '要確認', tone: DetentTone.warning),
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: '使わない場面',
          maxColumns: 4,
          minCellWidth: 240,
          children: const [
            SpecDont(
              '塗った入れ物',
              'ライトでは canvas との差が 1.05〜1.13:1 しかなく、色の差では境目が読めない。',
              'DetentFrame の輪郭',
            ),
            SpecDont(
              '枠の入れ子',
              'Frame の中に Frame を置くと枠が二重になり、どれが外側か読めない。',
              'DetentDivider で区切る',
            ),
            SpecDont(
              '浮く板の影',
              'ダークで沈み、板ごとに右下へ重さが寄る。',
              'raised ＋ border.control の輪郭',
            ),
            SpecDont(
              '触れる Frame',
              'アウトラインのボタンと見分けがつかなくなる。',
              'DetentTile や DetentButton',
            ),
          ],
        ),
      ],
    );
  }
}

class _Region extends StatelessWidget {
  const _Region(this.name, this.note);
  final String name, note;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(name, style: t.textTheme.label.copyWith(color: t.muted)),
          Text(note, style: t.textTheme.caption),
        ],
      ),
    );
  }
}
