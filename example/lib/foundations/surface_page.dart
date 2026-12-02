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
          title: '斜線：空きと選べない範囲',
          lead:
              '製図の断面線と同じ 45° の斜線（DetentHatch）。1px の border.subtle を 7px おきに引き、塗らずに線だけで示す。'
              '意味は「まだ何も無い空き」と「選べない値の範囲」の二つだけ。高コントラストでは border.control に上げる。',
          children: [
            SpecCell(
              label: '空き（Hatch）',
              example: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 112),
                child: DetentJoinedFrames(
                  padding: EdgeInsets.zero,
                  children: [
                    Padding(
                      key: const ValueKey('a'),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('案 A', style: t.textTheme.label),
                          Text(
                            '露出 +0.3 / 彩度 0.92',
                            style: t.textTheme.caption.copyWith(color: t.muted),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      key: ValueKey('slot'),
                      padding: EdgeInsets.all(1),
                      child: DetentHatch(
                        label: '比べる案をここへ',
                        borderRadius: BorderRadius.all(Radius.circular(7)),
                      ),
                    ),
                  ],
                ),
              ),
              note: '輪郭は Frame と同じ実線。文字の下だけ置かれた地の色で抜く。',
            ),
            SpecCell(
              label: '選べない範囲',
              tag: '→ C10',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DetentRangeSlider(
                    values: const RangeValues(9, 11.5),
                    min: 9,
                    max: 18,
                    divisions: 18,
                    unavailable: const [RangeValues(13.5, 15)],
                    label: '会議室の予約',
                    onChanged: (_) {},
                  ),
                  Text(
                    '13:30〜15:00 は予約済み',
                    style: t.textTheme.caption.copyWith(color: t.muted),
                  ),
                ],
              ),
              note: 'つまみより少し高い帯に斜線。選んだ範囲は帯を含まず、つまみは帯の端で止まる。',
            ),
            const SpecCell(
              label: '寸法',
              example: SpecTable(
                widths: {0: FixedColumnWidth(96), 1: FlexColumnWidth(1)},
                rows: [
                  ['項目', '値'],
                  ['線', '1px・border.subtle（高コントラスト border.control）'],
                  ['間隔', '7px（線に直交して測る）・右上がり 45°'],
                  ['文字の抜き', '左右 6px・上下 2px・角丸 4、置かれた地の色'],
                  ['帯', '高さ 28px（つまみ 24px ＋ 上下 2px）・角丸 2'],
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
            SpecDont(
              '無効な部品の斜線',
              '部品の無効は今の表し方（薄める）のまま。斜線は空きと選べない範囲だけの印にする。',
              'onChanged / onPressed を null にする',
            ),
            SpecDont(
              '読み込み中の斜線',
              '骨組み（skeleton）に斜線を引くと、まだ無い形を描くことになる。',
              'DetentSkeleton か DetentProgress',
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
