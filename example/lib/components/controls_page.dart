import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

const componentLead = '上の段は触れる例、罫線の下は状態を止めて並べたもの。hover・押下・フォーカスは触って確かめる。';

const viewOptions = [
  DetentOption(0, '一覧', icon: FLucideIcons.list),
  DetentOption(1, 'グリッド', icon: FLucideIcons.layoutGrid),
  DetentOption(2, '比較', icon: FLucideIcons.columns2),
];

/// C01–C12 and C55: buttons, keys, toggles, value controls and the safety
/// cover.
class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  bool bold = true, autosave = true, grid = false;
  bool? check = true;
  int view = 0;
  double value = 68, step = 12.5, notch = 60, dial = 50, start = 30;
  RangeValues range = const RangeValues(25, 80),
      notchRange = const RangeValues(20, 70),
      booking = const RangeValues(9, 11.5);

  @override
  Widget build(BuildContext context) {
    void tap() => showSaved(context);
    return SpecPage(
      part: '部品',
      number: 8,
      title: '操作部品',
      lead:
          'ボタン・キー・切り替え・値の調整。厚みを持つのはこれらの操作部品だけで、底面は面の色を黒へ 35% 寄せた影になる（§5.13）。'
          '$componentLead',
      children: [
        SpecGroup(
          title: 'ボタンとキー',
          children: [
            SpecCell(
              id: 1,
              label: 'Button',
              example: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DetentButton(
                    label: '保存',
                    icon: FLucideIcons.save,
                    variant: DetentButtonVariant.primary,
                    onPressed: tap,
                  ),
                  DetentButton(label: '書き出し', onPressed: tap),
                  DetentButton(
                    label: '削除',
                    variant: DetentButtonVariant.danger,
                    onPressed: tap,
                  ),
                ],
              ),
              states: [
                Specimen(
                  'Secondary',
                  DetentButton(label: '取消', onPressed: () {}),
                ),
                Specimen(
                  'Primary',
                  DetentButton(
                    label: '保存',
                    variant: DetentButtonVariant.primary,
                    onPressed: () {},
                  ),
                ),
                Specimen(
                  'Quiet',
                  DetentButton(
                    label: '詳細',
                    variant: DetentButtonVariant.quiet,
                    onPressed: () {},
                  ),
                ),
                Specimen(
                  'Danger',
                  DetentButton(
                    label: '削除',
                    variant: DetentButtonVariant.danger,
                    onPressed: () {},
                  ),
                ),
                const Specimen(
                  '読み込み中',
                  DetentButton(label: '処理中', loading: true),
                ),
                const Specimen('無効', DetentButton(label: '保存')),
                Specimen(
                  '切り替え（オン）',
                  DetentButton(label: 'グリッド', selected: true, onPressed: () {}),
                ),
                Specimen(
                  '切り替え（オフ）',
                  DetentButton(
                    label: 'グリッド',
                    selected: false,
                    onPressed: () {},
                  ),
                ),
              ],
              note: 'Secondary の輪郭は灰色の border.control、Primary・Danger は輪郭も底面も面の色から作る。',
            ),
            SpecCell(
              id: 2,
              label: 'IconButton',
              example: Wrap(
                spacing: 8,
                children: [
                  DetentIconButton(
                    icon: FLucideIcons.plus,
                    tooltip: '新規作成',
                    onPressed: tap,
                  ),
                  DetentIconButton(
                    icon: FLucideIcons.ellipsis,
                    tooltip: 'その他',
                    onPressed: tap,
                  ),
                ],
              ),
              states: [
                Specimen(
                  '通常',
                  DetentIconButton(
                    icon: FLucideIcons.search,
                    tooltip: '検索',
                    onPressed: () {},
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentIconButton(icon: FLucideIcons.trash2, tooltip: '削除'),
                ),
              ],
              note: 'アイコンだけの操作は tooltip と読み上げの名前を必ず持つ。',
            ),
            SpecCell(
              id: 3,
              label: 'ToggleButton',
              example: DetentToggleButton(
                label: '太字',
                icon: FLucideIcons.bold,
                value: bold,
                onChanged: (v) => setState(() => bold = v),
              ),
              states: [
                Specimen(
                  'オフ',
                  DetentToggleButton(
                    label: '斜体',
                    value: false,
                    onChanged: (_) {},
                  ),
                ),
                Specimen(
                  'オン',
                  DetentToggleButton(
                    label: '斜体',
                    value: true,
                    onChanged: (_) {},
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentToggleButton(label: '斜体', value: true),
                ),
              ],
            ),
            SpecCell(
              id: 4,
              label: 'Keycap',
              example: const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DetentKeycap(label: 'Ctrl'),
                  DetentKeycap(label: 'Shift', units: 1.5),
                  DetentKeycap(label: 'K'),
                ],
              ),
              states: const [
                Specimen('1u', DetentKeycap(label: 'A')),
                Specimen('1.5u', DetentKeycap(label: 'Tab', units: 1.5)),
                Specimen('2u', DetentKeycap(label: 'Enter', units: 2)),
                Specimen('押下', DetentKeycap(label: 'K', pressed: true)),
              ],
              note: '表示用のキー。押せる操作には Button を使う。',
            ),
          ],
        ),
        SpecGroup(
          title: '切り替えと選択',
          children: [
            SpecCell(
              id: 5,
              label: 'SegmentedControl',
              example: DetentSegmentedControl(
                options: viewOptions,
                value: view,
                onChanged: (v) => setState(() => view = v),
              ),
              states: [
                Specimen(
                  '選べない選択肢',
                  DetentSegmentedControl(
                    options: const [
                      DetentOption(0, '前'),
                      DetentOption(1, '後', enabled: false),
                    ],
                    value: 0,
                    onChanged: (_) {},
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentSegmentedControl(
                    options: [DetentOption(0, '前'), DetentOption(1, '後')],
                    value: 1,
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 6,
              label: 'Checkbox',
              example: DetentCheckbox(
                value: check,
                tristate: true,
                label: 'すべて選択',
                onChanged: (v) => setState(() => check = v),
              ),
              states: [
                Specimen('オフ', DetentCheckbox(value: false, onChanged: (_) {})),
                Specimen('オン', DetentCheckbox(value: true, onChanged: (_) {})),
                Specimen(
                  '一部',
                  DetentCheckbox(
                    value: null,
                    tristate: true,
                    onChanged: (_) {},
                  ),
                ),
                const Specimen('無効', DetentCheckbox(value: true)),
              ],
            ),
            SpecCell(
              id: 7,
              label: 'RadioGroup',
              example: DetentRadioGroup(
                options: viewOptions,
                value: view,
                onChanged: (v) => setState(() => view = v),
              ),
              states: [
                Specimen(
                  '選べない選択肢',
                  DetentRadioGroup(
                    options: const [
                      DetentOption(0, '標準'),
                      DetentOption(1, '高画質（要ライセンス）', enabled: false),
                    ],
                    value: 0,
                    onChanged: (_) {},
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 8,
              label: 'Switch',
              example: Wrap(
                spacing: 24,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DetentSwitch(
                    value: autosave,
                    label: '自動保存',
                    onChanged: (v) => setState(() => autosave = v),
                  ),
                  DetentSwitch(
                    value: grid,
                    axis: Axis.horizontal,
                    label: 'グリッド',
                    onChanged: (v) => setState(() => grid = v),
                  ),
                ],
              ),
              states: [
                Specimen('オフ', DetentSwitch(value: false, onChanged: (_) {})),
                Specimen('オン', DetentSwitch(value: true, onChanged: (_) {})),
                const Specimen('無効', DetentSwitch(value: true)),
              ],
              note: '既定は縦のスライドスイッチ。状態はつまみの位置と刻印の濃さで示し、色に頼らない。',
            ),
          ],
        ),
        SpecGroup(
          title: '値の調整',
          children: [
            SpecCell(
              id: 9,
              label: 'Slider',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  DetentSlider(
                    value: value,
                    max: 100,
                    label: '出力品質',
                    onChanged: (v) => setState(() => value = v),
                  ),
                  Text('${value.round()}%'),
                ],
              ),
              states: [
                Specimen(
                  '刻み（5段）',
                  DetentSlider(
                    value: notch,
                    max: 100,
                    divisions: 4,
                    length: 120,
                    label: '刻み（5段）',
                    onChanged: (v) => setState(() => notch = v),
                  ),
                ),
                Specimen(
                  '選べない範囲',
                  DetentSlider(
                    value: start,
                    max: 100,
                    divisions: 10,
                    unavailable: const [RangeValues(40, 60)],
                    label: '選べない範囲',
                    onChanged: (v) => setState(() => start = v),
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentSlider(value: 30, max: 100, length: 120),
                ),
                Specimen(
                  '縦',
                  DetentSlider(
                    value: value,
                    max: 100,
                    axis: Axis.vertical,
                    length: 120,
                    label: '出力品質（縦）',
                    onChanged: (v) => setState(() => value = v),
                  ),
                ),
              ],
              note:
                  '段（divisions）を持つと、新しい段に移るたびその段の目盛りが光って伸び、つまみが 1px 沈む（§5.15）。'
                  'unavailable の範囲は斜線の帯になり、中に入ろうとすると近い端へ、キーでは向こうの端へ飛ぶ（§5.16）。',
            ),
            SpecCell(
              id: 10,
              label: 'RangeSlider',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  DetentRangeSlider(
                    values: range,
                    max: 100,
                    label: '範囲',
                    onChanged: (v) => setState(() => range = v),
                  ),
                  Text('${range.start.round()} – ${range.end.round()}'),
                ],
              ),
              states: [
                Specimen(
                  '刻み（10段）',
                  DetentRangeSlider(
                    values: notchRange,
                    max: 100,
                    divisions: 10,
                    label: '刻み（10段）',
                    onChanged: (v) => setState(() => notchRange = v),
                  ),
                ),
                Specimen(
                  '選べない範囲',
                  DetentRangeSlider(
                    values: booking,
                    min: 9,
                    max: 18,
                    divisions: 18,
                    unavailable: const [RangeValues(13.5, 15)],
                    label: '予約（13:30〜15:00 は予約済み）',
                    onChanged: (v) => setState(() => booking = v),
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentRangeSlider(
                    values: RangeValues(20, 60),
                    max: 100,
                    length: 120,
                  ),
                ),
                Specimen(
                  '縦',
                  DetentRangeSlider(
                    values: range,
                    max: 100,
                    axis: Axis.vertical,
                    length: 120,
                    label: '範囲（縦）',
                    onChanged: (v) => setState(() => range = v),
                  ),
                ),
              ],
              note: '選べない範囲（unavailable）は選んだ範囲に含めず、つまみは帯の端で止まる（§5.16）。',
            ),
            SpecCell(
              id: 11,
              label: 'RotaryKnob',
              example: DetentRotaryKnob(
                value: value,
                label: 'ズーム',
                valueLabel: '${value.round()}%',
                onChanged: (v) => setState(() => value = v),
              ),
              states: [
                Specimen(
                  '刻み（8段）',
                  DetentRotaryKnob(
                    value: dial,
                    divisions: 8,
                    label: '刻み（8段）',
                    size: 64,
                    onChanged: (v) => setState(() => dial = v),
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentRotaryKnob(value: 40, label: '音量', size: 64),
                ),
              ],
              note:
                  '外周の弧が値まで濃く埋まる。ドラッグ・ホイール・矢印キーで回す。'
                  'divisions を持つと段に吸い付き、段を越えるたび目盛りが光る（§5.15）。',
            ),
            SpecCell(
              id: 12,
              label: 'NumberStepper',
              example: DetentNumberStepper(
                value: step,
                min: 0,
                max: 100,
                step: .5,
                fractionDigits: 1,
                unit: '%',
                label: '余白',
                onChanged: (v) => setState(() => step = v),
              ),
              states: [
                Specimen(
                  '下限',
                  DetentNumberStepper(
                    value: 0,
                    min: 0,
                    max: 10,
                    label: '下限の例',
                    onChanged: (_) {},
                  ),
                ),
                const Specimen(
                  '無効',
                  DetentNumberStepper(value: 4, unit: 'px', label: '無効の例'),
                ),
              ],
            ),
          ],
        ),
        const SpecGroup(
          title: '安全カバー',
          maxColumns: 1,
          children: [
            SpecCell(
              id: 55,
              label: 'Guard',
              example: GuardDemo(),
              states: [
                Specimen('閉じた状態', _GuardSpecimen(label: '削除')),
                Specimen(
                  '行から離れた所：ボタンに対象名を入れる',
                  _GuardSpecimen(label: '「同心円」を削除'),
                ),
                Specimen('初期化も守れる', _GuardSpecimen(label: '初期化', icon: null)),
              ],
              note:
                  '一度目でカバーが上の縁へ滑り込み、赤いボタンが現れる。Esc・枠の外を押す・フォーカスが外へ出る・実行で閉じ、開いたままにしない。'
                  '一つの対象の削除・初期化だけに使い、件数が多い削除や回復できない大きな削除は Dialog で確かめる（§5.20・§10.6）。',
            ),
          ],
        ),
      ],
    );
  }
}

/// C55 in use: each row guards the deletion of its own file. The row names
/// the target, so the button says only what it does.
class GuardDemo extends StatefulWidget {
  const GuardDemo({super.key});

  @override
  State<GuardDemo> createState() => _GuardDemoState();
}

class _GuardDemoState extends State<GuardDemo> {
  static const all = ['take_01.wav', 'take_02.wav', 'take_03.wav'];
  final files = [...all];

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final f in files)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: t.border)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    spacing: 12,
                    children: [
                      const Icon(FLucideIcons.fileAudio),
                      Expanded(child: Text(f)),
                      DetentGuard(
                        label: '$fの削除',
                        child: DetentButton(
                          label: '削除',
                          icon: FLucideIcons.trash2,
                          variant: DetentButtonVariant.danger,
                          semanticLabel: '$fを削除',
                          onPressed: () => setState(() => files.remove(f)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (files.length < all.length)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        '${all.length - files.length} 件を削除しました',
                        style: t.textTheme.caption.copyWith(color: t.muted),
                      ),
                    ),
                    DetentButton(
                      label: '見本を戻す',
                      variant: DetentButtonVariant.quiet,
                      onPressed: () => setState(() {
                        files
                          ..clear()
                          ..addAll(all);
                      }),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GuardSpecimen extends StatelessWidget {
  const _GuardSpecimen({required this.label, this.icon = FLucideIcons.trash2});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DetentGuard(
    label: label,
    child: DetentButton(
      label: label,
      icon: icon,
      variant: DetentButtonVariant.danger,
      onPressed: () {},
    ),
  );
}
