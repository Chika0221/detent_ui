import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// DESIGN_SYSTEM.md §5.14: rooms of one task shown as one body. Proposals
/// are added and closed while comparing, so cells bud out of their
/// neighbour and fold back into it.
class JoinedFramesPattern extends StatefulWidget {
  const JoinedFramesPattern({super.key});

  @override
  State<JoinedFramesPattern> createState() => _JoinedFramesPatternState();
}

class _Proposal {
  const _Proposal(this.id, this.name, this.note);
  final int id;
  final String name, note;
}

const _pool = [
  _Proposal(1, '案 A', 'ボーカルを前に、低域を控えめに'),
  _Proposal(2, '案 B', 'ドラムを太く、リバーブを短く'),
  _Proposal(3, '案 C', '全体を明るく、ステレオを広く'),
  _Proposal(4, '案 D', '元のラフミックス'),
];

class _JoinedFramesPatternState extends State<JoinedFramesPattern> {
  final open = <_Proposal>[_pool[0], _pool[1]];
  Axis direction = Axis.horizontal;
  DetentJoinedFramesVariant variant = DetentJoinedFramesVariant.outline;

  _Proposal? get _nextClosed {
    for (final p in _pool) {
      if (!open.contains(p)) return p;
    }
    return null;
  }

  void _add() {
    final p = _nextClosed;
    if (p == null) return;
    setState(() {
      open.add(p);
      open.sort((a, b) => a.id.compareTo(b.id));
    });
  }

  void _close(_Proposal p) => setState(() => open.remove(p));

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final vertical = direction == Axis.vertical;
    return SpecPage(
      part: '画面作例',
      number: 19,
      title: 'つながった入れ物',
      lead:
          '同じ作業の部屋をいくつか並べるときは、Frame を橋でつないで一つの体に見せる（C52）。'
          'ここでは案を足したり閉じたりしながら見比べる。足した案は隣から芽のように出て、閉じると隣へ戻る。',
      children: [
        SpecWindow(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetentToolbar(
                children: [
                  DetentButton(
                    label: '案を足す',
                    icon: FLucideIcons.plus,
                    variant: DetentButtonVariant.primary,
                    onPressed: _nextClosed == null ? null : _add,
                  ),
                  SizedBox(
                    width: 160,
                    child: DetentSegmentedControl(
                      options: const [
                        DetentOption(Axis.horizontal, '横'),
                        DetentOption(Axis.vertical, '縦'),
                      ],
                      value: direction,
                      onChanged: (v) => setState(() => direction = v),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: DetentSegmentedControl(
                      options: const [
                        DetentOption(DetentJoinedFramesVariant.outline, '輪郭'),
                        DetentOption(DetentJoinedFramesVariant.inset, '塗り'),
                      ],
                      value: variant,
                      onChanged: (v) => setState(() => variant = v),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Text('master_v2 のミックス案', style: t.textTheme.section),
                    Text(
                      '${open.length} 案を開いています。閉じた案は「案を足す」で戻せます。',
                      style: t.textTheme.body.copyWith(color: t.muted),
                    ),
                    DetentJoinedFrames(
                      direction: direction,
                      variant: variant,
                      // Each proposal pads itself so the empty slot can
                      // hatch the whole cell.
                      padding: EdgeInsets.zero,
                      children: [
                        for (final p in open)
                          Padding(
                            key: ValueKey(p.id),
                            padding: const EdgeInsets.all(16),
                            child: _ProposalCell(
                              proposal: p,
                              compact: vertical,
                              onClose: open.length > 1 ? () => _close(p) : null,
                            ),
                          ),
                        // An empty place to compare one more (§5.16).
                        if (_nextClosed != null)
                          Padding(
                            key: const ValueKey('slot'),
                            padding: const EdgeInsets.all(1),
                            child: DetentHatch(
                              label: '比べる案をここへ',
                              ground: variant == DetentJoinedFramesVariant.inset
                                  ? t.inset
                                  : null,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(DetentRadius.frame - 1),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SpecGroup(
          title: '形',
          lead: '輪郭は Frame と同じ 1px の border.subtle。隣り合う辺の角丸の下から橋が始まり、間隔の上でくぼむ。',
          children: [
            SpecCell(
              label: '輪郭（既定）',
              example: _Sample(variant: DetentJoinedFramesVariant.outline),
              note: '塗らない。どの地の上でも同じ見た目になる。',
            ),
            SpecCell(
              label: '塗り（inset）',
              example: _Sample(variant: DetentJoinedFramesVariant.inset),
              note: '地が騒がしい所で、一つの凹んだ体として読ませたいとき。',
            ),
            SpecCell(
              label: '縦',
              example: _Sample(direction: Axis.vertical),
              note: 'direction: Axis.vertical で上から下へつなぐ。',
            ),
            SpecCell(
              label: '空き',
              example: _Sample(slot: true),
              note: 'まだ何も無い部屋は、同じ輪郭の中を斜線で埋める（§5.16）。破線にはせず、文字の下だけ地の色で抜く。',
            ),
          ],
        ),
        const SpecGroup(
          title: '寸法と動き',
          maxColumns: 1,
          children: [
            SpecCell(
              label: '値',
              example: SpecTable(
                widths: {0: FixedColumnWidth(160), 1: FlexColumnWidth(1)},
                rows: [
                  ['項目', '値'],
                  ['角丸・輪郭', '8px（radius.frame）・1px border.subtle'],
                  ['間隔（gap）', '4px（space.s4）。橋は中央で約 3px くぼむ'],
                  ['幅', '主軸に幅があれば等分（expand: true）。なければ子の大きさ'],
                  ['足す・消す', '280ms（duration.join）。幅 0・高さ半分の塊から育ち、橋は糸から太くなる'],
                  ['中身', '到着の終わり 40% で現れる。消える間は入力・フォーカス・読み上げから外れる'],
                  ['動きの抑制', '最後の並びをすぐ出す'],
                ],
              ),
            ),
          ],
        ),
        const SpecGroup(
          title: '使わない場面',
          maxColumns: 2,
          children: [
            SpecDont(
              '関係のない内容をつなぐ',
              'つながった体は「一つの作業の部屋」と読まれる。別々の内容をつなぐと、関係があるように見える。',
              '間隔を空けた DetentFrame を並べる',
            ),
            SpecDont(
              '枠の中に入れる',
              'Frame の中に置くと枠が二重になる（§5.11）。',
              '外側の枠をやめるか、中を DetentDivider で区切る',
            ),
          ],
        ),
      ],
    );
  }
}

class _ProposalCell extends StatelessWidget {
  const _ProposalCell({
    required this.proposal,
    required this.compact,
    required this.onClose,
  });

  final _Proposal proposal;
  final bool compact;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(proposal.name, style: t.textTheme.label)),
            DetentIconButton(
              icon: FLucideIcons.x,
              tooltip: '${proposal.name}を閉じる',
              onPressed: onClose,
            ),
          ],
        ),
        Text(
          proposal.note,
          style: t.textTheme.caption.copyWith(color: t.muted),
        ),
        if (!compact) ...[
          const SizedBox(height: 16),
          const SpecLines(widths: [.9, .6, .75]),
        ],
      ],
    );
  }
}

/// A settled two-cell group for the shape specimens.
class _Sample extends StatelessWidget {
  const _Sample({
    this.variant = DetentJoinedFramesVariant.outline,
    this.direction = Axis.horizontal,
    this.slot = false,
  });

  final DetentJoinedFramesVariant variant;
  final Axis direction;

  /// The second cell is an empty, hatched place.
  final bool slot;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: direction == Axis.horizontal ? 72 : 152,
    child: slot
        ? DetentJoinedFrames(
            padding: EdgeInsets.zero,
            children: const [
              Padding(
                key: ValueKey('in'),
                padding: EdgeInsets.all(12),
                child: Text('入力'),
              ),
              Padding(
                key: ValueKey('slot'),
                padding: EdgeInsets.all(1),
                child: DetentHatch(
                  label: '出力をここへ',
                  borderRadius: BorderRadius.all(
                    Radius.circular(DetentRadius.frame - 1),
                  ),
                ),
              ),
            ],
          )
        : DetentJoinedFrames(
            variant: variant,
            direction: direction,
            padding: const EdgeInsets.all(12),
            children: const [
              Text('入力', key: ValueKey('in')),
              Text('出力', key: ValueKey('out')),
            ],
          ),
  );
}
