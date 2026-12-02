import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// Durations, easing and the activity displays (DESIGN_SYSTEM.md §9).
class MotionPage extends StatefulWidget {
  const MotionPage({super.key});

  @override
  State<MotionPage> createState() => _MotionPageState();
}

class _MotionPageState extends State<MotionPage> {
  bool moved = false;
  bool open = true;
  double level = 64, notch = 40, dial = 50;
  DetentTaskState task = DetentTaskState.running;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final durations = <(String, Duration, String)>[
      ('press', DetentDuration.press, '面が約 2px 沈む'),
      ('hover', DetentDuration.hover, '面と輪郭が変わる'),
      ('release', DetentDuration.release, '今の位置から元へ戻る'),
      ('selection', DetentDuration.selection, '灯・機構・開閉'),
      ('overlay', DetentDuration.overlay, '読める状態を早く出す'),
      ('complete', DetentDuration.complete, '実際の完了を表示へ'),
    ];
    return SpecPage(
      part: '基礎',
      number: 7,
      title: '動き',
      lead:
          '値・イベント・フォーカスは Flutter が持ち、描画は与えられた状態へ遷移するだけ。'
          'アニメーションの終わりを処理の条件にしない。reduced motion では最終状態をすぐ出し、ループを止める。'
          'ツールバーの Reduced motion で違いを確かめる。',
      children: [
        SpecGroup(
          title: '時間',
          lead: '部品は DetentDuration と DetentEasing から値を引き、数値を直書きしない。',
          maxColumns: 1,
          children: [
            SpecCell(
              label: 'DetentDuration',
              tag: t.reduceMotion(context) ? 'REDUCED' : 'FULL',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DetentButton(
                      label: moved ? '戻す' : '再生',
                      icon: FLucideIcons.play,
                      onPressed: () => setState(() => moved = !moved),
                    ),
                  ),
                  for (final (name, d, use) in durations)
                    Row(
                      children: [
                        SizedBox(
                          width: 88,
                          child: Text(name, style: t.textTheme.label),
                        ),
                        SizedBox(
                          width: 64,
                          child: Text(
                            '${d.inMilliseconds}ms',
                            style: t.textTheme.caption.copyWith(color: t.muted),
                          ),
                        ),
                        Expanded(
                          child: SizedBox(
                            height: 16,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Center(
                                    child: SizedBox(
                                      height: 1,
                                      width: double.infinity,
                                      child: ColoredBox(color: t.border),
                                    ),
                                  ),
                                ),
                                AnimatedAlign(
                                  duration: t.motionDuration(context, d),
                                  curve: DetentEasing.standard,
                                  alignment: moved
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: SizedBox.square(
                                    dimension: 12,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: t.ink,
                                        borderRadius: BorderRadius.circular(
                                          DetentRadius.mark,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 160,
                          child: Text(
                            use,
                            style: t.textTheme.caption.copyWith(color: t.muted),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
        SpecGroup(
          title: 'イージング',
          children: [
            SpecCell(
              label: 'standard',
              tag: '0.2, 0, 0.2, 1',
              example: _Curve(DetentEasing.standard),
              note: '画面から去るもの以外のすべての状態変化。',
            ),
            SpecCell(
              label: 'exit',
              example: _Curve(DetentEasing.exit),
              note: '去るもの。加速しながら消え、落ち着かない。',
            ),
            SpecCell(
              label: '開閉の伸縮',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  DetentButton(
                    label: open ? '閉じる' : '開く',
                    onPressed: () => setState(() => open = !open),
                  ),
                  DetentReveal(
                    visible: open,
                    child: const DetentInlineAlert(
                      title: '保存先がありません',
                      message: '下の内容は跳ばずに滑る。',
                      tone: DetentTone.warning,
                    ),
                  ),
                  Text('この行は跳ばない', style: t.textTheme.caption),
                ],
              ),
              note: 'DetentReveal：selection 160ms で伸縮する。',
            ),
          ],
        ),
        SpecGroup(
          title: '刻みの手応え',
          lead:
              '段を持つ Slider・RangeSlider・RotaryKnob は、新しい段に移るたびその段の目盛りを光らせ、つまみと数値を 1px 沈める（§5.15）。'
              '音を使わず目で「コッ」を返す。',
          children: [
            SpecCell(
              label: '段を越える',
              tag: '§5.15',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  DetentSlider(
                    value: notch,
                    max: 100,
                    divisions: 10,
                    label: '刻み（10段）',
                    onChanged: (v) => setState(() => notch = v),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DetentButton(
                        label: '0 へ飛ぶ',
                        onPressed: () => setState(() => notch = 0),
                      ),
                      DetentButton(
                        label: '100 へ飛ぶ',
                        onPressed: () => setState(() => notch = 100),
                      ),
                    ],
                  ),
                  Text(
                    '${notch.round()}',
                    style: t.textTheme.caption.copyWith(color: t.muted),
                  ),
                ],
              ),
              note:
                  '目盛りは即座に text.primary で伸び、hover 90ms 留まり selection 160ms で戻る。'
                  'つまみは press 60ms で沈み release 120ms で戻る。飛ぶときは行き先の一本だけ光る。',
            ),
            SpecCell(
              label: '段のあるつまみ',
              tag: '→ C11',
              example: Center(
                child: DetentRotaryKnob(
                  value: dial,
                  divisions: 8,
                  label: '段（8段）',
                  valueLabel: '${dial.round()}',
                  onChanged: (v) => setState(() => dial = v),
                ),
              ),
              note: 'reduced motion では伸びと沈みを止め、色だけを同じ時間点けて消す。段のない値には付けない。',
            ),
          ],
        ),
        SpecGroup(
          title: '処理の表示',
          lead: '実値を保ったまま、光・ドット波・掃引で活動を伝える。進捗不明を百分率で偽装しない。',
          children: [
            SpecCell(
              label: 'TaskStatus',
              tag: '→ C47',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  DetentTaskStatus(
                    state: task,
                    label: '書き出し',
                    progress: task == DetentTaskState.running
                        ? level / 100
                        : null,
                    detail: '17 / 25 files',
                    onCancel: () =>
                        setState(() => task = DetentTaskState.canceled),
                    onRetry: () =>
                        setState(() => task = DetentTaskState.running),
                  ),
                  DetentSegmentedControl<DetentTaskState>(
                    options: const [
                      DetentOption(DetentTaskState.idle, '待機'),
                      DetentOption(DetentTaskState.running, '処理中'),
                      DetentOption(DetentTaskState.success, '成功'),
                      DetentOption(DetentTaskState.error, '失敗'),
                    ],
                    value: task == DetentTaskState.canceled
                        ? DetentTaskState.idle
                        : task,
                    onChanged: (v) => setState(() => task = v),
                  ),
                ],
              ),
            ),
            SpecCell(
              label: 'Progress / Meter',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  DetentSlider(
                    value: level,
                    max: 100,
                    label: 'レベル',
                    onChanged: (v) => setState(() => level = v),
                  ),
                  DetentProgress(value: level / 100),
                  const DetentProgress(),
                  DetentMeter(value: level),
                ],
              ),
              note: '実値どうしの間だけ release 120ms でつなぐ。不明（null）との切り替えは補間しない。',
            ),
          ],
        ),
        SpecGroup(
          title: '採らなかった動き',
          maxColumns: 4,
          minCellWidth: 240,
          children: const [
            SpecDont('画面遷移', 'デスクトップの道具では即時の方が速く感じる。', '即時に切り替える'),
            SpecDont('Tabs の中身のクロスフェード', '遅く見えるだけ。', '即時に切り替える'),
            SpecDont('フォーカスリングのフェード', '現在地はすぐ見える必要がある。', '即時に出す'),
            SpecDont('スイッチの弾み', '大きく弾まない（§7.3）。', 'easing.standard'),
          ],
        ),
      ],
    );
  }
}

class _Curve extends StatelessWidget {
  const _Curve(this.curve);
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SizedBox(
      width: 160,
      height: 120,
      child: CustomPaint(painter: _CurvePainter(curve, t.ink, t.border)),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.curve, this.ink, this.grid);
  final Curve curve;
  final Color ink, grid;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Paint()
      ..color = grid
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Offset.zero & size, frame);
    final path = Path()..moveTo(0, size.height);
    for (var i = 1; i <= 64; i++) {
      final x = i / 64;
      path.lineTo(x * size.width, size.height * (1 - curve.transform(x)));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.curve != curve || old.ink != ink || old.grid != grid;
}
