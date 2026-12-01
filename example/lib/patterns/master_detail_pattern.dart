import 'dart:math' as math;

import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// DESIGN_SYSTEM.md §10.3 as a material workspace: a library, the selected
/// material, and its settings. The selection is kept by a stable id, and
/// loading / empty / filtered-empty / error / ready are told apart.
class MasterDetailPattern extends StatefulWidget {
  const MasterDetailPattern({super.key});

  @override
  State<MasterDetailPattern> createState() => _MasterDetailPatternState();
}

enum _Load { ready, loading, empty, error }

class _Material {
  _Material(this.id, this.name, this.icon);
  final String id, name;
  final IconData icon;
  double value = 50, saved = 50;
  bool get dirty => value != saved;
}

class _MasterDetailPatternState extends State<MasterDetailPattern> {
  final materials = [
    _Material('rings', '同心円', FLucideIcons.circle)..value = 64,
    _Material('wave', '波形', FLucideIcons.activity),
    _Material('grid', '格子', FLucideIcons.grid2x2),
  ];
  String current = 'rings';
  String query = '';
  int view = 0;
  _Load load = _Load.ready;
  final search = TextEditingController();

  _Material get material => materials.firstWhere((m) => m.id == current);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '画面作例',
      number: 15,
      title: '一覧と詳細',
      lead:
          '素材を選び、密度を調整し、確定値と比べる。一覧・選んだ内容・補助設定の3つの領域を、'
          '塗らずに一辺の罫線で区切る（§10.1）。下の「作例の状態」で、読み込み中・空・エラーの見え方も確かめられる。',
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('作例の状態', style: t.textTheme.label.copyWith(color: t.muted)),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: DetentSegmentedControl<_Load>(
                options: const [
                  DetentOption(_Load.ready, '準備完了'),
                  DetentOption(_Load.loading, '読み込み中'),
                  DetentOption(_Load.empty, '空'),
                  DetentOption(_Load.error, 'エラー'),
                ],
                value: load,
                onChanged: (v) => setState(() => load = v),
              ),
            ),
          ],
        ),
        _window(t),
        const SpecGroup(
          title: 'この作例の決まり',
          children: [
            SpecCell(
              label: '選択は安定した ID で持つ',
              example: Text('検索で一覧が絞られても、選んだ素材は ID で残る。並びが変わっても別の項目へ飛ばない。'),
            ),
            SpecCell(
              label: '空と検索結果なしを分ける',
              example: Text('素材が一つもないときは「作成」へ、検索で見つからないときは「条件を変える」へ案内する。'),
            ),
            SpecCell(
              label: '値はひとつ、表示はいくつも',
              example: Text('ノブ・数値入力・ドット表示は同じ値を指す。確定するまで確定値は変わらない。'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _window(DetentThemeData t) {
    final m = material;
    return SpecWindow(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetentToolbar(
            children: [
              Text('素材編集ワークスペース', style: t.textTheme.componentTitle),
              const SizedBox(width: 8),
              DetentButton(
                label: '調整を確定',
                variant: DetentButtonVariant.primary,
                onPressed: load == _Load.ready && m.dirty
                    ? () {
                        setState(() => m.saved = m.value);
                        showSaved(context, '${m.name}の調整を確定しました');
                      }
                    : null,
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, box) {
              final library = _library(t);
              final detail = _detail(t);
              final inspector = _inspector(t);
              final scaled = MediaQuery.textScalerOf(context).scale(14) > 20;
              if (box.maxWidth < 940 || scaled) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [library, _rule(t), detail, _rule(t), inspector],
                );
              }
              // Window regions: unfilled, ruled on the side facing the
              // detail (§5.11).
              // The regions share one height and scroll on their own.
              final rule = BorderSide(color: t.border);
              return SizedBox(
                height: 600,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(border: Border(right: rule)),
                      child: SizedBox(
                        width: 232,
                        child: DetentScrollArea(child: library),
                      ),
                    ),
                    Expanded(child: DetentScrollArea(child: detail)),
                    DecoratedBox(
                      decoration: BoxDecoration(border: Border(left: rule)),
                      child: SizedBox(
                        width: 272,
                        child: DetentScrollArea(child: inspector),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          DetentStatusBar(
            children: [
              Flexible(
                child: Text(switch (load) {
                  _Load.ready =>
                    '${m.name} / ${view == 0 ? '調整後を表示' : '確定値を表示'} / ${m.dirty ? '未確定' : '確定済み'}',
                  _Load.loading => '素材を読み込んでいます',
                  _Load.empty => '素材 0 件',
                  _Load.error => '読み込みに失敗しました',
                }, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rule(DetentThemeData t) =>
      SizedBox(height: 1, child: ColoredBox(color: t.border));

  Widget _library(DetentThemeData t) {
    final matching = [
      for (final m in materials)
        if (m.name.contains(query)) m,
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('素材ライブラリ', style: t.textTheme.label.copyWith(color: t.muted)),
          const SizedBox(height: 12),
          DetentSearchField(
            controller: search,
            hintText: '素材を検索',
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 16),
          ...switch (load) {
            _Load.loading => const [
              DetentSkeleton(width: 160),
              SizedBox(height: 12),
              DetentSkeleton(width: 120),
              SizedBox(height: 12),
              DetentSkeleton(width: 140),
            ],
            _Load.empty => [Text('素材がありません', style: t.textTheme.caption)],
            _Load.error => [Text('一覧を読み込めませんでした', style: t.textTheme.caption)],
            _Load.ready when matching.isEmpty => [
              Text('「$query」に一致する素材がありません', style: t.textTheme.caption),
            ],
            _Load.ready => [
              for (final m in matching)
                DetentTile(
                  lamp: true,
                  leading: Icon(m.icon),
                  title: Text(m.name),
                  subtitle: m.dirty
                      ? Text(
                          '未確定の調整あり',
                          style: t.textTheme.caption.copyWith(color: t.muted),
                        )
                      : null,
                  selected: m.id == current,
                  onTap: () => setState(() => current = m.id),
                ),
            ],
          },
        ],
      ),
    );
  }

  Widget _detail(DetentThemeData t) {
    final matching = materials.where((m) => m.name.contains(query));
    final content = switch (load) {
      _Load.loading => const Center(
        child: DetentProgress(
          variant: DetentProgressVariant.circular,
          label: '素材を読み込み中',
        ),
      ),
      _Load.empty => DetentEmptyState(
        title: 'まだ素材がありません',
        description: '最初の素材を作成します。',
        action: DetentButton(
          label: '素材を作成',
          icon: FLucideIcons.plus,
          onPressed: () => setState(() => load = _Load.ready),
        ),
      ),
      _Load.error => Center(
        child: SizedBox(
          width: 360,
          child: DetentInlineAlert(
            title: '素材を読み込めませんでした',
            message: 'ネットワークを確認して再試行してください。',
            action: DetentPlainButton(
              onPressed: () => setState(() => load = _Load.ready),
              child: const Text('再試行'),
            ),
          ),
        ),
      ),
      _Load.ready when matching.isEmpty => DetentEmptyState(
        icon: FLucideIcons.searchX,
        title: '一致する素材がありません',
        description: '検索条件を変更してください。',
        action: DetentButton(
          label: '検索を消す',
          onPressed: () => setState(() {
            query = '';
            search.clear();
          }),
        ),
      ),
      _Load.ready => _preview(t),
    };
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 440),
        child: content,
      ),
    );
  }

  Widget _preview(DetentThemeData t) {
    final m = material;
    final shown = view == 0 ? m.value : m.saved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(m.name, style: t.textTheme.section)),
            DetentSegmentedControl<int>(
              options: const [DetentOption(0, '調整後'), DetentOption(1, '確定値')],
              value: view,
              onChanged: (v) => setState(() => view = v),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          image: true,
          label:
              '${m.name}、${view == 0 ? '調整後' : '確定値'}、密度 ${shown.round()}パーセント',
          child: Container(
            height: 360,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DetentRadius.frame),
              border: Border.all(color: t.border),
            ),
            child: CustomPaint(
              painter: _MaterialPainter(m.id, shown, t.ink, t.border),
            ),
          ),
        ),
      ],
    );
  }

  Widget _inspector(DetentThemeData t) {
    final m = material;
    final ready = load == _Load.ready;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('素材の調整', style: t.textTheme.label.copyWith(color: t.muted)),
          const SizedBox(height: 16),
          DetentFormField(
            label: '密度',
            child: DetentNumberStepper(
              label: '素材の密度',
              value: m.value,
              min: 0,
              max: 100,
              unit: '%',
              onChanged: ready ? (v) => setState(() => m.value = v) : null,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: DetentRotaryKnob(
              label: '素材の密度',
              value: m.value,
              valueLabel: '${m.value.round()}%',
              onChanged: ready ? (v) => setState(() => m.value = v) : null,
            ),
          ),
          const SizedBox(height: 16),
          DetentDisplayWindow(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: DetentDotMatrix(
                text: '${m.value.round()}%',
                dotSize: 4,
                semanticLabel: '密度 ${m.value.round()}パーセント',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const DetentDivider(),
          Text(
            m.dirty ? '未確定の調整があります' : '調整は確定済みです',
            style: t.textTheme.caption,
          ),
          const SizedBox(height: 12),
          DetentButton(
            label: '確定値に戻す',
            onPressed: ready && m.dirty
                ? () => setState(() => m.value = m.saved)
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            '確定値は画面を開いている間だけ保持されます。',
            style: t.textTheme.caption.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _MaterialPainter extends CustomPainter {
  const _MaterialPainter(this.material, this.value, this.ink, this.border);
  final String material;
  final double value;
  final Color ink, border;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = border
      ..strokeWidth = 1;
    // Edge graduations belong to the frame; the artwork stays pattern-free.
    for (double x = 12; x < size.width - 12; x += 12) {
      canvas.drawLine(Offset(x, 0), Offset(x, x % 60 == 0 ? 10 : 5), p);
      canvas.drawLine(Offset(x, size.height), Offset(x, size.height - 5), p);
    }
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(16, 18, math.max(0, size.width - 32), size.height - 36),
    );
    p
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final count = 3 + (value / 6).round();
    final center = size.center(Offset.zero);
    switch (material) {
      case 'rings':
        for (var i = 1; i <= count; i++) {
          canvas.drawCircle(
            center,
            i * math.min(size.width, size.height) * .4 / count,
            p,
          );
        }
      case 'wave':
        final path = Path();
        for (var x = 0.0; x <= size.width; x += 2) {
          final y =
              center.dy +
              math.sin(x / size.width * math.pi * count) * size.height * .28;
          x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        canvas.drawPath(path, p);
      default:
        final pitch = 120 / count;
        for (double x = center.dx % pitch; x < size.width; x += pitch) {
          canvas.drawLine(Offset(x, 20), Offset(x, size.height - 20), p);
        }
        for (double y = center.dy % pitch; y < size.height - 20; y += pitch) {
          canvas.drawLine(Offset(20, y), Offset(size.width - 20, y), p);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MaterialPainter old) =>
      material != old.material ||
      value != old.value ||
      ink != old.ink ||
      border != old.border;
}
