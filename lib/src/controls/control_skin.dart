import 'dart:math' as math;

import '../foundation/primitives.dart';

import 'package:flutter/gestures.dart' show kPrimaryButton;

@immutable
class DetentControlState {
  const DetentControlState({
    this.selected = false,
    this.enabled = true,
    this.value = 0,
    this.secondaryValue = 1,
    this.selectionCount = 1,
    this.selectionState = 0,
    this.divisions,
    this.click = DetentClick.none,
    this.unavailable = const [],
  });
  final bool selected, enabled;
  final double value, secondaryValue, selectionCount, selectionState;

  /// Steps of a slider; its ruler then marks each step when they fit.
  final int? divisions;

  /// The step-crossing feedback to draw (DESIGN_SYSTEM.md §5.15).
  final DetentClick click;

  /// Ranges of a slider that cannot be chosen, as fractions of the track
  /// (start, end), drawn as hatched bands (DESIGN_SYSTEM.md §5.16).
  final List<(double, double)> unavailable;
}

/// One frame of the step-crossing feedback (DESIGN_SYSTEM.md §5.15): the
/// ticks of the steps just reached, how lit and how long they are, and how
/// far each thumb has sunk. Index 0 is the value thumb, 1 the secondary.
@immutable
class DetentClick {
  const DetentClick({
    this.ticks = const [],
    this.glow = 0,
    this.reach = 0,
    this.sink = const [0, 0],
  });
  static const none = DetentClick();

  /// Step indices whose ticks light up; at most one per thumb.
  final List<int> ticks;

  /// 0–1 from `border.control` to `text.primary`.
  final double glow;

  /// 0–1 of the extra tick length.
  final double reach;

  /// 0–1 of the 1px sink, per thumb.
  final List<double> sink;

  /// Extra length of a lit tick, away from the track.
  static const grow = 5.0;

  /// How far a thumb and its readout sink on a step.
  static const depth = 1.0;

  /// Draws one ruler tick per step only when they stay this far apart.
  static const minSpacing = 4.0;
}

/// Control motion: a painted mechanism that follows the selection state.
class DetentControlSkin extends StatefulWidget {
  const DetentControlSkin({
    super.key,
    required this.mechanism,
    required this.state,
    required this.inputBuilder,
    this.visualSize,
    this.resize = false,
  });
  final String mechanism;
  final DetentControlState state;
  final Widget Function(BuildContext, bool) inputBuilder;
  final Size? visualSize;
  final bool resize;
  @override
  State<DetentControlSkin> createState() => _DetentControlSkinState();
}

class _DetentControlSkinState extends State<DetentControlSkin> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      if (widget.state.enabled && (e.buttons & kPrimaryButton) != 0) {
        setState(() => pressed = true);
      }
    },
    onPointerUp: (_) => setState(() => pressed = false),
    onPointerCancel: (_) => setState(() => pressed = false),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: widget.state.selected ? 1.0 : 0.0),
      duration: DetentTheme.of(context)
          .motionDuration(context, DetentDuration.selection),
      curve: DetentEasing.standard,
      child: widget.inputBuilder(context, false),
      builder: (ctx, position, input) => Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Center(
              child: SizedBox(
                width: widget.visualSize?.width ?? double.infinity,
                height: widget.visualSize?.height ?? double.infinity,
                child: Opacity(
                  opacity: widget.state.enabled ? 1 : .45,
                  child: RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: pressed ? 1.0 : 0.0),
                      duration: DetentTheme.of(context).motionDuration(
                        context,
                        pressed ? DetentDuration.press : DetentDuration.release,
                      ),
                      curve: DetentEasing.standard,
                      builder: (ctx, press, _) => CustomPaint(
                        painter: _StaticControlPainter(
                          widget.mechanism,
                          widget.state,
                          DetentTheme.of(context),
                          selectionValue: position,
                          press: press,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          input!,
        ],
      ),
    ),
  );
}

class _StaticControlPainter extends CustomPainter {
  _StaticControlPainter(
    this.mechanism,
    this.state,
    this.theme, {
    this.selectionValue,
    this.press = 0,
    this.capShadow = const Offset(1, 2),
    this.turned = false,
  });

  /// Whether the canvas is turned a quarter (a vertical slider), so the
  /// hatching is mirrored to still rise to the right on screen.
  final bool turned;

  /// Offset of the slider cap's base, in the painter's own frame.
  final Offset capShadow;
  final double? selectionValue;
  final double press;
  final String mechanism;
  final DetentControlState state;
  final DetentThemeData theme;
  @override
  void paint(Canvas canvas, Size size) {
    // A vertical slider is the horizontal fader turned a quarter: min at the
    // bottom, ticks on the right, the cap wide and short like a mixer fader.
    if (mechanism == 'SliderVertical' || mechanism == 'RangeSliderVertical') {
      canvas.save();
      canvas.translate(0, size.height);
      canvas.rotate(-math.pi / 2);
      _StaticControlPainter(
        mechanism.replaceFirst('Vertical', ''),
        state,
        theme,
        selectionValue: selectionValue,
        press: press,
        capShadow: const Offset(-2, 1),
        turned: true,
      ).paint(canvas, Size(size.height, size.width));
      canvas.restore();
      return;
    }
    final p = Paint()..isAntiAlias = true;
    void box(Rect rect, Color color, double radius, {bool outline = false}) {
      p
        ..color = color
        ..style = outline ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = 1;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        p,
      );
    }

    void circle(
      Offset center,
      double radius,
      Color color, {
      bool outline = false,
    }) {
      p
        ..color = color
        ..style = outline ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = 1;
      canvas.drawCircle(center, radius, p);
    }

    final center = size.center(Offset.zero);
    if (mechanism == 'SwitchVertical' || mechanism == 'Switch') {
      // A chunky slide switch in the Slider's language: a dark recessed bed,
      // an oversized knob drawn like the Slider's raised cap with its offset
      // base, and short ruler ticks at the two positions beside engraved
      // ON / OFF.
      // Vertical: up is on. Horizontal: right is on.
      final vertical = mechanism == 'SwitchVertical';
      final amount = (selectionValue ?? 0).clamp(0.0, 1.0);
      const long = 48.0, short = 28.0, knobLong = 24.0, inset = 3.0;
      TextPainter engraving(String text, bool active) => TextPainter(
        text: TextSpan(
          text: text,
          style: theme.textTheme.label.copyWith(
            color: active ? theme.ink : theme.muted,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final on = engraving('ON', amount >= .5),
          off = engraving('OFF', amount < .5);
      final bed = vertical
          ? Rect.fromCenter(
              center: Offset(size.width - short / 2 - 1, center.dy - 1),
              width: short,
              height: long,
            )
          : Rect.fromCenter(
              center: Offset(
                (size.width - on.width + off.width) / 2,
                center.dy - 1,
              ),
              width: long,
              height: short,
            );
      // The bed is filled only when on, fading in with the knob's travel.
      final bedFill = theme.highContrast ? theme.canvas : theme.display;
      box(bed, Color.lerp(bedFill.withValues(alpha: 0), bedFill, amount)!, 6);
      box(bed, theme.controlBorder, 6, outline: true);
      final travel = long - inset * 2 - knobLong;
      final lift = 2 * press;
      final knob = vertical
          ? Rect.fromLTWH(
              bed.left + inset,
              bed.top + inset + travel * (1 - amount) + lift,
              short - inset * 2,
              knobLong - 2,
            )
          : Rect.fromLTWH(
              bed.left + inset + travel * amount,
              bed.top + inset + lift,
              knobLong,
              short - inset * 2 - 2,
            );
      box(knob.shift(Offset(1, 2 - lift)), detentKeyBase(theme.raised), 4);
      box(knob, theme.raised, 4);
      box(knob, theme.controlBorder, 4, outline: true);
      // One short mark on the knob, across the direction of travel.
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = theme.controlBorder;
      final c = knob.center;
      canvas.drawLine(
        vertical ? c - const Offset(5, 0) : c - const Offset(0, 5),
        vertical ? c + const Offset(5, 0) : c + const Offset(0, 5),
        p,
      );
      // Ruler ticks at the two knob positions, outside the bed.
      p
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.butt;
      final onAt = vertical
          ? Offset(bed.left, bed.top + inset + knobLong / 2)
          : Offset(bed.right - inset - knobLong / 2, bed.bottom);
      final offAt = vertical
          ? Offset(bed.left, bed.bottom - inset - knobLong / 2)
          : Offset(bed.left + inset + knobLong / 2, bed.bottom);
      for (final at in [onAt, offAt]) {
        canvas.drawLine(
          vertical ? at - const Offset(8, 0) : at + const Offset(0, 3),
          vertical ? at - const Offset(3, 0) : at + const Offset(0, 8),
          p,
        );
      }
      if (vertical) {
        on.paint(
          canvas,
          Offset(onAt.dx - 12 - on.width, onAt.dy - on.height / 2),
        );
        off.paint(
          canvas,
          Offset(offAt.dx - 12 - off.width, offAt.dy - off.height / 2),
        );
      } else {
        off.paint(
          canvas,
          Offset(bed.left - 6 - off.width, bed.center.dy - off.height / 2),
        );
        on.paint(canvas, Offset(bed.right + 6, bed.center.dy - on.height / 2));
      }
      on.dispose();
      off.dispose();
    } else if (mechanism == 'Checkbox') {
      final rect = Rect.fromCenter(center: center, width: 20, height: 20);
      final amount = (selectionValue ?? 0).clamp(0.0, 1.0);
      box(rect, Color.lerp(theme.raised, theme.selectionSurface, amount)!, 4);
      box(rect, theme.controlBorder, 3, outline: true);
      if (amount > 0) {
        final path = Path();
        if (state.selectionState == 2) {
          path.moveTo(center.dx - 6, center.dy);
          path.lineTo(center.dx + 6, center.dy);
        } else {
          path.moveTo(center.dx - 6, center.dy);
          path.lineTo(center.dx - 2, center.dy + 4);
          path.lineTo(center.dx + 6, center.dy - 4);
        }
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = theme.selectionForeground.withValues(alpha: amount);
        canvas.drawPath(path, p);
      }
    } else if (mechanism == 'RadioGroup') {
      circle(center, 10, theme.raised);
      circle(center, 10, theme.controlBorder, outline: true);
      circle(center, 5 * (selectionValue ?? 0).clamp(0.0, 1.0), theme.ink);
    } else if (mechanism == 'Slider' || mechanism == 'RangeSlider') {
      final left = 24.0, right = size.width - 24;
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = theme.border;
      canvas.drawLine(Offset(left, center.dy), Offset(right, center.dy), p);
      final first = left + state.value.clamp(0.0, 1.0) * (right - left);
      final end = mechanism == 'RangeSlider'
          ? left + state.secondaryValue.clamp(0.0, 1.0) * (right - left)
          : first;
      p.color = theme.ink;
      canvas.drawLine(
        Offset(mechanism == 'RangeSlider' ? first : left, center.dy),
        Offset(end, center.dy),
        p,
      );
      // Ranges that cannot be chosen: a hatched band a little taller than
      // the thumb, outlined in the hatch colour (DESIGN_SYSTEM.md §5.16).
      // It stays clear of the ruler below, and the thumbs sit on top.
      final hatch = detentHatchColor(theme);
      for (final (a, b) in state.unavailable) {
        final x0 = left + a.clamp(0.0, 1.0) * (right - left);
        final x1 = left + b.clamp(0.0, 1.0) * (right - left);
        if (x1 - x0 < 1) continue;
        final band = Rect.fromLTRB(
          x0,
          center.dy - DetentTokens.hatch_band_height / 2,
          x1,
          center.dy + DetentTokens.hatch_band_height / 2,
        );
        final shape = RRect.fromRectAndRadius(
          band,
          const Radius.circular(DetentTokens.hatch_band_radius),
        );
        canvas.save();
        canvas.clipRRect(shape);
        paintDetentHatch(canvas, band, hatch, mirror: turned);
        canvas.restore();
        box(
          band.deflate(.5),
          hatch,
          DetentTokens.hatch_band_radius,
          outline: true,
        );
      }
      // The ruler: a tick per step when they fit, otherwise 20 intervals.
      // Quarter marks are longer.
      final steps = state.divisions;
      final n =
          steps != null && (right - left) / steps >= DetentClick.minSpacing
          ? steps
          : 20;
      double tickLength(int i) => (i * 4) % n == 0 ? 8 : 4;
      p
        ..color = theme.controlBorder
        ..strokeWidth = 1;
      for (var i = 0; i <= n; i++) {
        final x = left + (right - left) * i / n;
        canvas.drawLine(
          Offset(x, center.dy + 18),
          Offset(x, center.dy + 18 + tickLength(i)),
          p,
        );
      }
      // The ticks of the steps just reached, lit and reaching further.
      final click = state.click;
      if (steps != null && click.glow > 0) {
        p.color = Color.lerp(theme.controlBorder, theme.ink, click.glow)!;
        for (final i in click.ticks) {
          final x = left + (right - left) * i / steps;
          final base = n == steps ? tickLength(i) : 4.0;
          canvas.drawLine(
            Offset(x, center.dy + 18),
            Offset(x, center.dy + 18 + base + DetentClick.grow * click.reach),
            p,
          );
        }
      }
      final thumbs = [first, if (mechanism == 'RangeSlider') end];
      for (var k = 0; k < thumbs.length; k++) {
        // A step sinks the cap 1px toward its base; the base stays put.
        final sink =
            capShadow / capShadow.distance * DetentClick.depth * click.sink[k];
        final rect = Rect.fromCenter(
          center: Offset(thumbs[k], center.dy) + sink,
          width: 18,
          height: 24 - press * 2,
        );
        box(rect.shift(capShadow - sink), detentKeyBase(theme.raised), 4);
        box(rect, theme.raised, 4);
        box(rect, theme.controlBorder, 4, outline: true);
      }
    }
  }

  @override
  bool shouldRepaint(_StaticControlPainter old) =>
      old.state != state ||
      old.theme != theme ||
      old.mechanism != mechanism ||
      old.selectionValue != selectionValue ||
      old.press != press;
}
