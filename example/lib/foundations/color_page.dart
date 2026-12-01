import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// The color system of DESIGN_SYSTEM.md §5.1 and §5.12: one green neutral
/// scale, roles picked from it, and the four themes side by side.
class ColorPage extends StatelessWidget {
  const ColorPage({super.key});

  static const _neutral = <int, Color>{
    0: DetentTokens.primitive_color_neutral_0,
    50: DetentTokens.primitive_color_neutral_50,
    100: DetentTokens.primitive_color_neutral_100,
    150: DetentTokens.primitive_color_neutral_150,
    200: DetentTokens.primitive_color_neutral_200,
    250: DetentTokens.primitive_color_neutral_250,
    300: DetentTokens.primitive_color_neutral_300,
    350: DetentTokens.primitive_color_neutral_350,
    400: DetentTokens.primitive_color_neutral_400,
    450: DetentTokens.primitive_color_neutral_450,
    500: DetentTokens.primitive_color_neutral_500,
    550: DetentTokens.primitive_color_neutral_550,
    600: DetentTokens.primitive_color_neutral_600,
    650: DetentTokens.primitive_color_neutral_650,
    700: DetentTokens.primitive_color_neutral_700,
    750: DetentTokens.primitive_color_neutral_750,
    800: DetentTokens.primitive_color_neutral_800,
    850: DetentTokens.primitive_color_neutral_850,
    900: DetentTokens.primitive_color_neutral_900,
    950: DetentTokens.primitive_color_neutral_950,
    1000: DetentTokens.primitive_color_neutral_1000,
  };

  /// The neutral step a role sits on, or its hex when it is off the scale
  /// (a synced Omarchy palette).
  static String _step(Color c) {
    for (final e in _neutral.entries) {
      if (e.value.toARGB32() == c.toARGB32()) return 'neutral.${e.key}';
    }
    return hex(c);
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '基礎',
      number: 1,
      title: '色',
      lead:
          'グレーは緑（H 160）にそろえた一本のスケールで、ライトもダークもここから段を選ぶ。'
          '色を持つのは主要操作の黄色と状態色だけ。上のツールバーの Dark・High contrast・Omarchy を'
          '切り替えると、役割の色が今のテーマに合わせて変わる。',
      children: [
        SpecGroup(
          title: '原色のスケール',
          lead:
              'primitive.color.neutral.0〜1000（50刻みの21段）。正本は OKLCH で書き、'
              'tool/generate_tokens.py が sRGB に変換する。彩度は中間で 0.007、両端で 0.003 に細くなる。',
          maxColumns: 1,
          children: [const _NeutralScale(_neutral)],
        ),
        SpecGroup(
          title: '色を持つ原色',
          lead:
              '黄色は H 112（少し緑の見える黄色）。状態色は明るさと彩度をそろえ、'
              'ライトの文字・ダークの文字・高コントラストの3段を持つ。',
          maxColumns: 1,
          children: const [_HueTable()],
        ),
        SpecGroup(
          title: '背景の役割',
          lead: '入れ物と窓の領域は塗らない（§5.11）。塗るのは操作面・浮く板・表示窓・凹んだ地だけ。',
          minCellWidth: 200,
          maxColumns: 5,
          children: [
            _RoleSwatch('bg.canvas', t.canvas, _step(t.canvas), '作業面と窓の地'),
            _RoleSwatch('bg.raised', t.raised, _step(t.raised), '操作面・浮く板'),
            _RoleSwatch('bg.inset', t.inset, _step(t.inset), '凹んだ地（溝）'),
            _RoleSwatch(
              'state.hover',
              t.hover,
              _step(t.hover),
              'hover と一時的な強調',
            ),
            _RoleSwatch(
              'bg.display',
              t.display,
              _step(t.display),
              '表示窓',
              ink: t.inverse,
            ),
          ],
        ),
        SpecGroup(
          title: '文字と線',
          lead: '本文は 4.5:1、操作の識別に要る境界・状態・フォーカスは 3:1 以上（canvas に対する比）。',
          minCellWidth: 200,
          maxColumns: 4,
          children: [
            _InkSample('text.primary', t.ink, t.canvas, _step(t.ink), 4.5),
            _InkSample(
              'text.secondary',
              t.muted,
              t.canvas,
              _step(t.muted),
              4.5,
            ),
            _InkSample(
              'text.inverse',
              t.inverse,
              t.display,
              _step(t.inverse),
              4.5,
              onDisplay: true,
            ),
            _LineSample('border.subtle', t.border, t.canvas, '区切り（3:1 の対象外）'),
            _LineSample(
              'border.control',
              t.controlBorder,
              t.canvas,
              '入力枠・操作の輪郭',
              min: 3,
            ),
            _LineSample('focus.ring', t.focus, t.canvas, 'フォーカスの外周', min: 3),
          ],
        ),
        SpecGroup(
          title: '操作と状態',
          lead: '黄色は主要操作だけに使い、警告や選択に流用しない。状態色は色だけで伝えず、文言かアイコンを添える。',
          minCellWidth: 200,
          maxColumns: 4,
          children: [
            _FillSample('action.primary', t.accent, t.accentInk, '主要操作の面'),
            _FillSample(
              'action.primaryHover',
              t.accentHover,
              t.accentInk,
              '主要操作の hover',
            ),
            _FillSample(
              'status.danger',
              t.danger,
              t.onDanger,
              '危険の面と onDanger',
            ),
            _InkSample('status.danger', t.danger, t.canvas, hex(t.danger), 4.5),
            _InkSample(
              'status.success',
              t.success,
              t.canvas,
              hex(t.success),
              4.5,
            ),
            _InkSample(
              'status.warning',
              t.warning,
              t.canvas,
              hex(t.warning),
              4.5,
            ),
            _InkSample('status.info', t.info, t.canvas, hex(t.info), 4.5),
          ],
        ),
        SpecGroup(
          title: '4つのテーマ',
          lead: '同じ部品を Detent の4テーマで並べる。ツールバーの切り替えに関係なく、いつも4枚とも表示する。',
          minCellWidth: 260,
          maxColumns: 4,
          children: const [
            _ThemeBoard('LIGHT', Brightness.light, false),
            _ThemeBoard('DARK', Brightness.dark, false),
            _ThemeBoard('HIGH LIGHT', Brightness.light, true),
            _ThemeBoard('HIGH DARK', Brightness.dark, true),
          ],
        ),
      ],
    );
  }
}

class _NeutralScale extends StatelessWidget {
  const _NeutralScale(this.scale);
  final Map<int, Color> scale;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecCell(
      label: 'neutral',
      tag: 'H 160',
      example: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final e in scale.entries)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: e.value,
                      border: Border.all(color: t.border, width: .5),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${e.key}',
                      style: t.textTheme.label.copyWith(color: t.ink),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      hex(e.value).substring(1),
                      style: t.textTheme.caption.copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HueTable extends StatelessWidget {
  const _HueTable();

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    Widget chip(Color c) => Container(
      height: 28,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(DetentRadius.mark),
        border: Border.all(color: t.border, width: .5),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          hex(c),
          style: t.textTheme.caption.copyWith(
            color: c.computeLuminance() > .3
                ? DetentColors.black
                : DetentColors.white,
          ),
        ),
      ),
    );
    TableRow row(String name, String hue, List<Color> colors) => TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(name, style: t.textTheme.label),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(hue, style: t.textTheme.caption.copyWith(color: t.muted)),
        ),
        for (final c in colors)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: chip(c),
          ),
      ],
    );
    Widget head(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(s, style: t.textTheme.label.copyWith(color: t.muted)),
    );
    return SpecCell(
      label: 'yellow / red / green / amber / blue',
      example: Table(
        columnWidths: const {0: FixedColumnWidth(72), 1: FixedColumnWidth(56)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            children: [
              const SizedBox(),
              const SizedBox(),
              head('LIGHT'),
              head('DARK'),
              head('HIGH LIGHT'),
              head('HIGH DARK'),
            ],
          ),
          row('yellow', 'H 112', [
            for (final key in ['light', 'dark', 'highLight', 'highDark'])
              detentPalettes[key]!['action.primary']!,
          ]),
          row('red', 'H 23', const [
            DetentTokens.primitive_color_red_light,
            DetentTokens.primitive_color_red_dark,
            DetentTokens.primitive_color_red_highLight,
            DetentTokens.primitive_color_red_highDark,
          ]),
          row('green', 'H 140', const [
            DetentTokens.primitive_color_green_light,
            DetentTokens.primitive_color_green_dark,
            DetentTokens.primitive_color_green_highLight,
            DetentTokens.primitive_color_green_highDark,
          ]),
          row('amber', 'H 59', const [
            DetentTokens.primitive_color_amber_light,
            DetentTokens.primitive_color_amber_dark,
            DetentTokens.primitive_color_amber_highLight,
            DetentTokens.primitive_color_amber_highDark,
          ]),
          row('blue', 'H 248', const [
            DetentTokens.primitive_color_blue_light,
            DetentTokens.primitive_color_blue_dark,
            DetentTokens.primitive_color_blue_highLight,
            DetentTokens.primitive_color_blue_highDark,
          ]),
        ],
      ),
      note: 'yellow は主要操作の面（action.primary）。どのテーマでも同じ値を使う。',
    );
  }
}

class _RoleSwatch extends StatelessWidget {
  const _RoleSwatch(this.role, this.color, this.step, this.use, {this.ink});
  final String role, step, use;
  final Color color;
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecCell(
      label: role,
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(DetentRadius.control),
              border: Border.all(color: t.border),
            ),
            padding: const EdgeInsets.all(8),
            alignment: Alignment.bottomLeft,
            child: Text(
              step,
              style: t.textTheme.label.copyWith(color: ink ?? t.ink),
            ),
          ),
          Text(use, style: t.textTheme.caption.copyWith(color: t.muted)),
        ],
      ),
    );
  }
}

class _InkSample extends StatelessWidget {
  const _InkSample(
    this.role,
    this.color,
    this.ground,
    this.step,
    this.min, {
    this.onDisplay = false,
  });
  final String role, step;
  final Color color, ground;
  final double min;
  final bool onDisplay;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final ratio = contrast(color, ground);
    return SpecCell(
      label: role,
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Container(
            height: 72,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ground,
              borderRadius: BorderRadius.circular(DetentRadius.control),
              border: Border.all(color: t.border),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              '作業を保存 Aa 0123',
              style: t.textTheme.componentTitle.copyWith(color: color),
            ),
          ),
          _Ratio(
            ratio: ratio,
            min: min,
            text: '$step・${onDisplay ? 'display' : 'canvas'} に',
          ),
        ],
      ),
    );
  }
}

class _LineSample extends StatelessWidget {
  const _LineSample(this.role, this.color, this.ground, this.use, {this.min});
  final String role, use;
  final Color color, ground;
  final double? min;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecCell(
      label: role,
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Container(
            height: 72,
            padding: const EdgeInsets.all(16),
            color: ground,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DetentRadius.control),
                border: Border.all(
                  color: color,
                  width: role == 'focus.ring' ? 2 : 1,
                ),
              ),
            ),
          ),
          if (min == null)
            Text(
              '$use・${contrast(color, ground).toStringAsFixed(2)}:1',
              style: t.textTheme.caption.copyWith(color: t.muted),
            )
          else
            _Ratio(
              ratio: contrast(color, ground),
              min: min!,
              text: '$use・canvas に',
            ),
        ],
      ),
    );
  }
}

class _FillSample extends StatelessWidget {
  const _FillSample(this.role, this.fill, this.ink, this.use);
  final String role, use;
  final Color fill, ink;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecCell(
      label: role,
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Container(
            height: 72,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(DetentRadius.control),
            ),
            alignment: Alignment.bottomLeft,
            child: Text(
              hex(fill),
              style: t.textTheme.componentTitle.copyWith(color: ink),
            ),
          ),
          _Ratio(ratio: contrast(ink, fill), min: 4.5, text: '$use・面の上の文字'),
        ],
      ),
    );
  }
}

class _Ratio extends StatelessWidget {
  const _Ratio({required this.ratio, required this.min, required this.text});
  final double ratio, min;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final ok = ratio >= min;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$text '),
          TextSpan(
            text: '${ratio.toStringAsFixed(2)}:1',
            style: TextStyle(color: t.ink, fontWeight: FontWeight.w600),
          ),
          TextSpan(text: ok ? '' : '（基準 $min:1 未満）'),
        ],
      ),
      style: t.textTheme.caption.copyWith(color: ok ? t.muted : t.danger),
    );
  }
}

/// One built-in theme, whatever the toolbar says.
class _ThemeBoard extends StatelessWidget {
  const _ThemeBoard(this.name, this.brightness, this.high);
  final String name;
  final Brightness brightness;
  final bool high;

  @override
  Widget build(BuildContext context) {
    final outer = DetentTheme.of(context);
    final theme = DetentThemeData(
      brightness: brightness,
      highContrast: high,
      density: outer.density,
      motion: outer.motion,
    );
    return SpecCell(
      label: name,
      example: DetentTheme(
        data: theme,
        child: Builder(
          builder: (context) {
            final t = DetentTheme.of(context);
            return Container(
              decoration: BoxDecoration(
                color: t.canvas,
                borderRadius: BorderRadius.circular(DetentRadius.panel),
                border: Border.all(color: outer.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text('書き出し設定', style: t.textTheme.componentTitle),
                  Text(
                    '品質と保存先を選びます。',
                    style: t.textTheme.caption.copyWith(color: t.muted),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DetentButton(
                        label: '書き出す',
                        variant: DetentButtonVariant.primary,
                        onPressed: () {},
                      ),
                      DetentButton(label: '取消', onPressed: () {}),
                    ],
                  ),
                  const Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      DetentBadge(label: '完了', tone: DetentTone.success),
                      DetentBadge(label: '注意', tone: DetentTone.warning),
                      DetentBadge(label: '失敗', tone: DetentTone.danger),
                    ],
                  ),
                  const DetentMeter(value: 64, segments: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
