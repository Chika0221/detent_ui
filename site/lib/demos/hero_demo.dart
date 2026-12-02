import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import 'demo_canvas.dart';

/// The first thing on the page: a small console where the knob drives the
/// display and the meter, so the controls can be felt right away.
class HeroDemo extends StatefulWidget {
  const HeroDemo({super.key});

  @override
  State<HeroDemo> createState() => _HeroDemoState();
}

class _HeroDemoState extends State<HeroDemo> {
  double level = 62;
  bool monitor = true;
  bool armed = false;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final display = DetentDisplayWindow(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          DetentDotMatrix(
            text: armed ? 'REC ${level.round()}' : 'LVL ${level.round()}',
            color: armed ? t.danger : null,
            semanticLabel: armed ? '録音中 ${level.round()}' : 'レベル ${level.round()}',
          ),
          DetentMeter(value: monitor ? level : 0, active: monitor, segments: 24),
        ],
      ),
    );
    final knob = DetentRotaryKnob(
      value: level,
      label: 'レベル',
      valueLabel: '${level.round()}',
      onChanged: (v) => setState(() => level = v),
    );
    final actions = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DetentSwitch(
          value: monitor,
          label: 'モニター',
          axis: Axis.horizontal,
          onChanged: (v) => setState(() => monitor = v),
        ),
        DetentButton(
          label: armed ? '停止' : '録音',
          icon: armed ? FLucideIcons.square : FLucideIcons.circle,
          variant: armed
              ? DetentButtonVariant.danger
              : DetentButtonVariant.primary,
          onPressed: () => setState(() => armed = !armed),
        ),
        DetentButton(
          label: 'リセット',
          onPressed: level == 62 ? null : () => setState(() => level = 62),
        ),
      ],
    );
    return DemoCanvas(
      child: DetentFrame(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 460;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                wide
                    ? Row(
                        spacing: 24,
                        children: [Expanded(child: display), knob],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [display, Center(child: knob)],
                      ),
                const SizedBox(height: 16),
                actions,
                const SizedBox(height: 16),
                const Row(
                  spacing: 6,
                  children: [
                    DetentKeycap(label: 'Ctrl'),
                    DetentKeycap(label: 'Shift', units: 1.5),
                    DetentKeycap(label: 'R'),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
