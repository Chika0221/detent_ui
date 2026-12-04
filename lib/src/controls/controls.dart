import 'dart:math' as math;

import '../foundation/primitives.dart';
import '../inputs/inputs.dart';

import 'package:flutter/services.dart';

import '../feedback/feedback.dart';
import 'control_skin.dart';
import 'guard.dart' show detentGuardActed;

enum DetentButtonVariant { primary, secondary, quiet, danger }

class DetentButton extends StatefulWidget {
  const DetentButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = DetentButtonVariant.secondary,
    this.loading = false,
    this.selected,
    this.lampPulse = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final DetentButtonVariant variant;

  /// Makes the button one of a selectable set (toggle, option): it shows a
  /// [DetentSelectionLamp] before its content, lit when true, and a semibold
  /// label. The face keeps its variant colors and does not latch down
  /// (DESIGN_SYSTEM.md §5.10). Null means a plain action button.
  final bool? selected;

  /// While [selected] is true, the lamp breathes to show the button is
  /// waiting, e.g. for a key to record. See [DetentSelectionLamp.pulse].
  final bool lampPulse;
  final bool loading;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  @override
  State<DetentButton> createState() => _DetentButtonState();
}

class _DetentButtonState extends State<DetentButton> {
  bool pressed = false, hovered = false, focused = false;
  LogicalKeyboardKey? keyboardPress;
  final ownFocus = FocusNode();
  FocusNode get node => widget.focusNode ?? ownFocus;
  bool get enabled => widget.onPressed != null && !widget.loading;
  void performAction() {
    if (!enabled) return;
    widget.onPressed!();
    // Under a DetentGuard, the cover closes once the action has run (§5.20).
    if (mounted) detentGuardActed(context);
  }

  @override
  void dispose() {
    ownFocus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DetentButton old) {
    super.didUpdateWidget(old);
    if (!enabled) {
      pressed = false;
      keyboardPress = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final lit = widget.selected == true;
    final bg = switch (widget.variant) {
      DetentButtonVariant.primary => hovered ? t.accentHover : t.accent,
      DetentButtonVariant.danger => t.danger,
      DetentButtonVariant.quiet => hovered ? t.hover : DetentColors.transparent,
      DetentButtonVariant.secondary => hovered ? t.hover : t.raised,
    };
    final fg = widget.variant == DetentButtonVariant.primary
        ? t.accentInk
        : widget.variant == DetentButtonVariant.danger
        ? t.onDanger
        : t.ink;
    final curve = DetentEasing.standard;
    Widget face(Widget child) => AnimatedContainer(
      duration: t.motionDuration(
        context,
        pressed ? DetentDuration.press : DetentDuration.release,
      ),
      curve: curve,
      transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
      child: child,
    );
    // The key's resting face; its bottom face sinks from it, and a coloured
    // key takes its outline from it too (DESIGN_SYSTEM.md §5.13).
    final restingFace = switch (widget.variant) {
      DetentButtonVariant.primary => t.accent,
      DetentButtonVariant.danger => t.danger,
      _ => t.raised,
    };
    final coloured =
        widget.variant == DetentButtonVariant.primary ||
        widget.variant == DetentButtonVariant.danger;
    final outline = widget.variant == DetentButtonVariant.quiet
        ? DetentColors.transparent
        : coloured && !t.highContrast
        ? detentKeyBase(restingFace)
        : t.controlBorder;
    final fallback = Stack(
      children: [
        if (widget.variant != DetentButtonVariant.quiet && !t.highContrast)
          Positioned.fill(
            top: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: detentKeyBase(restingFace),
                borderRadius: BorderRadius.circular(DetentRadius.control),
              ),
            ),
          ),
        Positioned.fill(
          bottom: 2,
          child: face(
            AnimatedContainer(
              duration: t.motionDuration(context, DetentDuration.hover),
              curve: curve,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(DetentRadius.control),
                border: Border.all(color: outline),
              ),
            ),
          ),
        ),
      ],
    );
    final content = Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: face(
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: t.controlHeight, minWidth: 28),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.label.isEmpty
                  ? DetentSpace.gap
                  : DetentSpace.controlInline,
              vertical: DetentSpace.controlBlock,
            ),
            child: IconTheme(
              data: IconThemeData(color: fg, size: 16),
              child: DefaultTextStyle(
                style: DetentTheme.of(context).textTheme.control.copyWith(
                  color: fg,
                  fontWeight: lit ? FontWeight.w600 : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.selected != null) ...[
                      DetentSelectionLamp(lit: lit, pulse: widget.lampPulse),
                      SizedBox(
                        width: widget.label.isEmpty
                            ? 6
                            : DetentTokens.selection_lamp_gap,
                      ),
                    ],
                    if (widget.icon != null) Icon(widget.icon),
                    if (widget.icon != null && widget.label.isNotEmpty)
                      const SizedBox(width: 8),
                    if (widget.label.isNotEmpty || widget.loading)
                      Flexible(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Opacity(
                              opacity: widget.loading ? 0 : 1,
                              child: Text(
                                widget.label,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (widget.loading)
                              SizedBox.square(
                                dimension: 16,
                                child: DetentProgress(
                                  variant: DetentProgressVariant.circular,
                                  color: fg,
                                  label: '処理中',
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      excludeSemantics: true,
      enabled: enabled,
      onTap: enabled ? performAction : null,
      label: widget.semanticLabel ?? widget.label,
      value: widget.loading ? '処理中' : null,
      child: Focus(
        skipTraversal: true,
        canRequestFocus: false,
        onKeyEvent: (_, e) {
          if (!enabled) return KeyEventResult.ignored;
          final key = e.logicalKey;
          if (key == LogicalKeyboardKey.escape && keyboardPress != null) {
            setState(() {
              pressed = false;
              keyboardPress = null;
            });
            return KeyEventResult.handled;
          }
          if (key != LogicalKeyboardKey.space &&
              key != LogicalKeyboardKey.enter) {
            return KeyEventResult.ignored;
          }
          if (e is KeyDownEvent) {
            keyboardPress = key;
            setState(() => pressed = true);
          }
          if (e is KeyUpEvent && keyboardPress == key) {
            keyboardPress = null;
            setState(() => pressed = false);
            performAction();
          }
          return KeyEventResult.handled;
        },
        child: FocusableActionDetector(
          focusNode: node,
          autofocus: widget.autofocus,
          enabled: enabled,
          onFocusChange: (v) {
            if (!v && pressed) {
              setState(() {
                pressed = false;
                keyboardPress = null;
              });
            }
          },
          onShowFocusHighlight: (v) => setState(() => focused = v),
          onShowHoverHighlight: (v) => setState(() => hovered = v),
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                performAction();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTap: enabled ? performAction : null,
            onTapDown: enabled
                ? (_) {
                    node.requestFocus();
                    setState(() => pressed = true);
                  }
                : null,
            onTapCancel: () => setState(() => pressed = false),
            onTapUp: (_) => setState(() => pressed = false),
            child: Opacity(
              opacity: enabled || widget.loading ? 1 : .45,
              child: DetentFocusRing(
                focused: focused,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(child: fallback),
                    content,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DetentIconButton extends StatelessWidget {
  const DetentIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.selected,
    this.focusNode,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// See [DetentButton.selected]: non-null turns the button into a toggle
  /// with a lamp; null keeps a plain icon action.
  final bool? selected;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) => DetentHint(
    message: tooltip,
    child: Semantics(
      toggled: selected,
      child: SizedBox(
        width: DetentTheme.of(context).controlHeight + 10,
        child: DetentButton(
          label: '',
          semanticLabel: tooltip,
          icon: icon,
          onPressed: onPressed,
          focusNode: focusNode,
          selected: selected,
        ),
      ),
    ),
  );
}

class DetentToggleButton extends StatelessWidget {
  const DetentToggleButton({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.icon,
  });
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: DetentButton(
      label: label,
      icon: icon,
      selected: value,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
    ),
  );
}

/// Keyboard width in units of the key pitch. A standard 1u face is 40px;
/// the 8px inter-key gap makes 1.5u = 64px, 2u = 88px and 6.25u = 292px.
class DetentKeycap extends StatelessWidget {
  const DetentKeycap({
    super.key,
    required this.label,
    this.pressed = false,
    this.units = 1,
  }) : assert(units >= .5 && units < double.infinity);
  final String label;
  final bool pressed;
  final double units;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context),
        width = (DetentTheme.of(context).controlHeight + 8) * units - 8;
    final bg = pressed ? t.ink : t.raised;
    return Semantics(
      label: label,
      value: pressed ? '押下中' : null,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: t.controlHeight + 2,
        child: Stack(
          children: [
            Positioned.fill(
              child: Stack(
                children: [
                  Positioned.fill(
                    top: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: detentKeyBase(t.raised),
                        borderRadius: BorderRadius.circular(
                          DetentRadius.control,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    bottom: 2,
                    child: AnimatedContainer(
                      duration: t.motionDuration(
                        context,
                        pressed ? DetentDuration.press : DetentDuration.release,
                      ),
                      curve: DetentEasing.standard,
                      transform: Matrix4.translationValues(
                        0,
                        pressed ? 2 : 0,
                        0,
                      ),
                      child: AnimatedContainer(
                        duration: t.motionDuration(
                          context,
                          DetentDuration.hover,
                        ),
                        curve: DetentEasing.standard,
                        decoration: BoxDecoration(
                          color: bg,
                          border: Border.all(color: t.controlBorder),
                          borderRadius: BorderRadius.circular(
                            DetentRadius.control,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: AnimatedContainer(
                duration: t.motionDuration(
                  context,
                  pressed ? DetentDuration.press : DetentDuration.release,
                ),
                curve: DetentEasing.standard,
                transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.caption.copyWith(
                          color: pressed
                              ? (t.dark ? t.display : t.inverse)
                              : t.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@immutable
class DetentOption<T> {
  const DetentOption(this.value, this.label, {this.icon, this.enabled = true});
  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
}

class DetentSegmentedControl<T> extends StatefulWidget {
  const DetentSegmentedControl({
    super.key,
    required this.options,
    required this.value,
    this.onChanged,
  });
  final List<DetentOption<T>> options;
  final T value;
  final ValueChanged<T>? onChanged;
  @override
  State<DetentSegmentedControl<T>> createState() =>
      _DetentSegmentedControlState<T>();
}

class _DetentSegmentedControlState<T> extends State<DetentSegmentedControl<T>> {
  final nodes = <T, FocusNode>{};
  @override
  void dispose() {
    for (final n in nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, t = DetentTheme.of(context);
    // Only the chosen label is full ink; a disabled option fades further.
    Color labelColor(DetentOption<T> o) => !o.enabled
        ? t.muted.withValues(alpha: .5)
        : o.value == w.value
        ? t.ink
        : t.muted;
    // A flat plate of options; the lamp marks the chosen one
    // (DESIGN_SYSTEM.md §5.10). Nothing slides or latches.
    final children = [
      for (final o in w.options)
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, e) {
            if (e is KeyUpEvent || w.onChanged == null) {
              return KeyEventResult.ignored;
            }
            final k = e.logicalKey;
            if (k != LogicalKeyboardKey.arrowLeft &&
                k != LogicalKeyboardKey.arrowRight) {
              return KeyEventResult.ignored;
            }
            final enabled = w.options.where((o) => o.enabled).toList();
            if (enabled.isEmpty) return KeyEventResult.handled;
            final index =
                (enabled.indexOf(o) +
                    (k == LogicalKeyboardKey.arrowRight ? 1 : -1)) %
                enabled.length;
            nodes[enabled[index].value]?.requestFocus();
            w.onChanged!(enabled[index].value);
            return KeyEventResult.handled;
          },
          child: DetentInk(
            focusNode: nodes.putIfAbsent(o.value, FocusNode.new),
            selected: o.value == w.value,
            hoverColor: t.raised,
            onTap: w.onChanged == null || !o.enabled
                ? null
                : () => w.onChanged!(o.value),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: t.controlHeight - 2),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DetentSelectionLamp(
                      lit: o.value == w.value,
                      enabled: w.onChanged != null && o.enabled,
                    ),
                    const SizedBox(width: DetentTokens.selection_lamp_gap),
                    if (o.icon != null) ...[
                      Icon(o.icon, size: 16, color: labelColor(o)),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        o.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: o.value == w.value
                              ? FontWeight.w600
                              : null,
                          color: labelColor(o),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
    return Opacity(
      opacity: w.onChanged == null ? .45 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.inset,
          borderRadius: BorderRadius.circular(DetentRadius.menu),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: LayoutBuilder(
            builder: (ctx, c) => c.hasBoundedWidth
                ? Row(
                    spacing: 2,
                    children: [
                      for (final child in children) Expanded(child: child),
                    ],
                  )
                : IntrinsicWidth(
                    child: Row(
                      spacing: 2,
                      mainAxisSize: MainAxisSize.min,
                      children: children,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class DetentCheckbox extends StatelessWidget {
  const DetentCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.tristate = false,
    this.focusNode,
  }) : assert(tristate || value != null);
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final bool tristate;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) {
    void toggle() => onChanged?.call(
      value == false
          ? true
          : value == true && tristate
          ? null
          : false,
    );
    return Semantics(
      checked: value == true,
      mixed: value == null,
      label: label,
      enabled: onChanged != null,
      onTap: onChanged == null ? null : toggle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DetentInk(
            focusNode: focusNode,
            onTap: onChanged == null ? null : toggle,
            child: DetentControlSkin(
              mechanism: 'Checkbox',
              visualSize: const Size(24, 24),
              state: DetentControlState(
                selected: value != false,
                selectionState: value == null
                    ? 2
                    : value == true
                    ? 1
                    : 0,
                enabled: onChanged != null,
              ),
              inputBuilder: (_, _) => const SizedBox(width: 40, height: 40),
            ),
          ),
          if (label != null) ...[
            const SizedBox(width: 8),
            Flexible(child: ExcludeSemantics(child: Text(label!))),
          ],
        ],
      ),
    );
  }
}

class DetentRadioGroup<T> extends StatefulWidget {
  const DetentRadioGroup({
    super.key,
    required this.options,
    required this.value,
    this.onChanged,
  });
  final List<DetentOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  @override
  State<DetentRadioGroup<T>> createState() => _DetentRadioGroupState<T>();
}

class _DetentRadioGroupState<T> extends State<DetentRadioGroup<T>> {
  final nodes = <T, FocusNode>{};
  @override
  void dispose() {
    for (final node in nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final o in w.options)
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, e) {
              if (e is KeyUpEvent || w.onChanged == null) {
                return KeyEventResult.ignored;
              }
              final k = e.logicalKey;
              if (![
                LogicalKeyboardKey.arrowUp,
                LogicalKeyboardKey.arrowDown,
                LogicalKeyboardKey.arrowLeft,
                LogicalKeyboardKey.arrowRight,
              ].contains(k)) {
                return KeyEventResult.ignored;
              }
              final enabled = w.options.where((o) => o.enabled).toList();
              if (enabled.isEmpty) return KeyEventResult.handled;
              final next =
                  enabled[(enabled.indexOf(o) +
                          (k == LogicalKeyboardKey.arrowUp ||
                                  k == LogicalKeyboardKey.arrowLeft
                              ? -1
                              : 1)) %
                      enabled.length];
              nodes[next.value]?.requestFocus();
              w.onChanged!(next.value);
              return KeyEventResult.handled;
            },
            child: Semantics(
              checked: w.value == o.value,
              inMutuallyExclusiveGroup: true,
              label: o.label,
              enabled: w.onChanged != null && o.enabled,
              child: DetentInk(
                focusNode: nodes.putIfAbsent(o.value, FocusNode.new),
                onTap: w.onChanged == null || !o.enabled
                    ? null
                    : () => w.onChanged!(o.value),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DetentControlSkin(
                      mechanism: 'RadioGroup',
                      visualSize: const Size(24, 24),
                      state: DetentControlState(
                        selected: w.value == o.value,
                        enabled: w.onChanged != null && o.enabled,
                      ),
                      inputBuilder: (_, _) =>
                          const SizedBox(width: 40, height: 40),
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: ExcludeSemantics(child: Text(o.label))),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// An immediate on/off setting drawn as a chunky slide switch that shares
/// the Slider's look: a dark recessed bed, an oversized raised knob, ruler
/// ticks, and engraved ON / OFF.
///
/// [axis] defaults to [Axis.vertical] (up is on). [Axis.horizontal] lays the
/// same switch on its side (right is on). Arrow keys along the axis set the
/// value directly; Enter and Space toggle.
class DetentSwitch extends StatelessWidget {
  const DetentSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.focusNode,
    this.axis = Axis.vertical,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final FocusNode? focusNode;
  final Axis axis;
  @override
  Widget build(BuildContext context) {
    final vertical = axis == Axis.vertical;
    return Semantics(
      toggled: value,
      label: label,
      enabled: onChanged != null,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, e) {
          if (onChanged == null || e is KeyUpEvent) {
            return KeyEventResult.ignored;
          }
          final key = e.logicalKey;
          final on = vertical
              ? LogicalKeyboardKey.arrowUp
              : LogicalKeyboardKey.arrowRight;
          final off = vertical
              ? LogicalKeyboardKey.arrowDown
              : LogicalKeyboardKey.arrowLeft;
          if (key != on && key != off) return KeyEventResult.ignored;
          final next = key == on;
          if (next != value) onChanged!(next);
          return KeyEventResult.handled;
        },
        child: DetentInk(
          focusNode: focusNode,
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DetentControlSkin(
                mechanism: vertical ? 'SwitchVertical' : 'Switch',
                visualSize: vertical ? const Size(68, 56) : const Size(116, 44),
                state: DetentControlState(
                  selected: value,
                  enabled: onChanged != null,
                ),
                inputBuilder: (_, _) => vertical
                    ? const SizedBox(width: 72, height: 60)
                    : const SizedBox(width: 120, height: 48),
              ),
              if (label != null) ...[
                const SizedBox(width: 8),
                Flexible(child: ExcludeSemantics(child: Text(label!))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

double? _adjustValue(
  LogicalKeyboardKey key,
  double value,
  double min,
  double max,
  double step,
) {
  if (key == LogicalKeyboardKey.home) return min;
  if (key == LogicalKeyboardKey.end) return max;
  if (key == LogicalKeyboardKey.pageUp) {
    return (value + step * 10).clamp(min, max);
  }
  if (key == LogicalKeyboardKey.pageDown) {
    return (value - step * 10).clamp(min, max);
  }
  if (key == LogicalKeyboardKey.arrowUp ||
      key == LogicalKeyboardKey.arrowRight) {
    return (value + step).clamp(min, max);
  }
  if (key == LogicalKeyboardKey.arrowDown ||
      key == LogicalKeyboardKey.arrowLeft) {
    return (value - step).clamp(min, max);
  }
  return null;
}

@immutable
class DetentRangeValues {
  const DetentRangeValues(this.start, this.end) : assert(start <= end);
  final double start, end;
  @override
  bool operator ==(Object other) =>
      other is DetentRangeValues && other.start == start && other.end == end;
  @override
  int get hashCode => Object.hash(start, end);
}

typedef RangeValues = DetentRangeValues;

class DetentSlider extends StatefulWidget {
  const DetentSlider({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChanged,
    this.label,
    this.axis = Axis.horizontal,
    this.length = 160,
    this.unavailable = const [],
  }) : assert(min <= max),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);
  final double value, min, max;

  /// Ranges of values that cannot be chosen, such as booked hours, drawn as
  /// hatched bands over the track (DESIGN_SYSTEM.md §5.16). Their ends can
  /// be chosen; the values strictly between cannot. A drag or click that
  /// lands inside takes the nearest end, so dragging across a band jumps
  /// over it; a key or an assistive increase that would land inside skips
  /// to the far end in the direction it moves. A [value] given inside is
  /// drawn as it is. Not for a disabled slider: leave [onChanged] null.
  final List<DetentRangeValues> unavailable;

  /// Splits the range into this many steps: the value snaps to them, the
  /// ruler marks each step when they fit, and landing on a new step lights
  /// its tick and sinks the cap 1px (DESIGN_SYSTEM.md §5.15). Null keeps the
  /// value continuous, with no step feedback.
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final String? label;

  /// [Axis.vertical] draws a mixer-style fader with min at the bottom.
  final Axis axis;

  /// Height of a vertical slider. A horizontal slider fills its width.
  final double length;
  @override
  State<DetentSlider> createState() => _DetentSliderState();
}

class _DetentSliderState extends State<DetentSlider> {
  final focus = FocusNode();
  bool dragging = false;
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  _Scale get _scale =>
      _Scale(widget.min, widget.max, widget.divisions, widget.unavailable);

  /// Sets the selectable value nearest [v]; [toward] (±1) prefers the side
  /// a key moves to when [v] falls in an unavailable range.
  void change(double v, {int toward = 0}) {
    final next = _scale.selectable(v, toward: toward);
    if (next != null) widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, step = (w.max - w.min) / (w.divisions ?? 100);
    final scale = _scale;
    return Semantics(
      label: w.label,
      value: '${w.value}',
      hint: scale.hint,
      increasedValue:
          '${scale.selectable(w.value + step, toward: 1) ?? w.value}',
      decreasedValue:
          '${scale.selectable(w.value - step, toward: -1) ?? w.value}',
      onIncrease: w.onChanged == null
          ? null
          : () => change(w.value + step, toward: 1),
      onDecrease: w.onChanged == null
          ? null
          : () => change(w.value - step, toward: -1),
      child: Focus(
        focusNode: focus,
        onFocusChange: (_) => setState(() {}),
        canRequestFocus: w.onChanged != null,
        onKeyEvent: (_, e) {
          if (e is KeyUpEvent || w.onChanged == null) {
            return KeyEventResult.ignored;
          }
          final next = _adjustValue(e.logicalKey, w.value, w.min, w.max, step);
          if (next == null) return KeyEventResult.ignored;
          change(next, toward: (next - w.value).sign.toInt());
          return KeyEventResult.handled;
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DetentRadius.control),
            border: Border.all(
              width: 2,
              color: focus.hasFocus
                  ? DetentTheme.of(context).focus
                  : DetentColors.transparent,
            ),
          ),
          child: LayoutBuilder(
            builder: (ctx, c) {
              final vertical = w.axis == Axis.vertical;
              void point(Offset p) {
                focus.requestFocus();
                final fraction = vertical
                    ? 1 - (p.dy - 24) / math.max(1, w.length - 48)
                    : (p.dx - 24) / math.max(1, c.maxWidth - 48);
                change(w.min + fraction.clamp(0.0, 1.0) * (w.max - w.min));
              }

              final enabled = w.onChanged != null;
              void grab(Offset p) {
                setState(() => dragging = true);
                point(p);
              }

              void let() => setState(() => dragging = false);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: enabled ? (e) => point(e.localPosition) : null,
                onHorizontalDragStart: enabled && !vertical
                    ? (e) => grab(e.localPosition)
                    : null,
                onHorizontalDragUpdate: enabled && !vertical
                    ? (e) => point(e.localPosition)
                    : null,
                onHorizontalDragEnd: enabled && !vertical ? (_) => let() : null,
                onHorizontalDragCancel: enabled && !vertical ? let : null,
                onVerticalDragStart: enabled && vertical
                    ? (e) => grab(e.localPosition)
                    : null,
                onVerticalDragUpdate: enabled && vertical
                    ? (e) => point(e.localPosition)
                    : null,
                onVerticalDragEnd: enabled && vertical ? (_) => let() : null,
                onVerticalDragCancel: enabled && vertical ? let : null,
                child: _Detent(
                  steps: [_stepOf(w.value, w.min, w.max, w.divisions)],
                  builder: (context, click) => _Glide(
                    value: w.max == w.min
                        ? 0
                        : (w.value - w.min) / (w.max - w.min),
                    following: dragging,
                    builder: (context, value) => DetentControlSkin(
                      mechanism: vertical ? 'SliderVertical' : 'Slider',
                      resize: true,
                      state: DetentControlState(
                        value: value,
                        enabled: enabled,
                        divisions: w.divisions,
                        click: click,
                        unavailable: scale.fractions,
                      ),
                      inputBuilder: (_, _) => vertical
                          ? SizedBox(width: 64, height: w.length)
                          : const SizedBox(height: 64, width: double.infinity),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class DetentRangeSlider extends StatefulWidget {
  const DetentRangeSlider({
    super.key,
    required this.values,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChanged,
    this.label,
    this.axis = Axis.horizontal,
    this.length = 160,
    this.unavailable = const [],
  }) : assert(min <= max),
       assert(divisions == null || divisions > 0);
  final DetentRangeValues values;
  final double min, max;

  /// Ranges of values that cannot be chosen, such as booked hours, drawn as
  /// hatched bands over the track (DESIGN_SYSTEM.md §5.16). The chosen range
  /// never takes them in: each thumb stops at the end of the nearest band
  /// on its way, whether moved by drag, click or key. Their ends can be
  /// chosen. Moving the whole range past a band is left to the host. A
  /// [values] given across a band is drawn as it is.
  final List<DetentRangeValues> unavailable;

  /// Steps as in [DetentSlider.divisions]; landing on a new step lights its
  /// tick and sinks the moved thumb and its readout 1px.
  final int? divisions;
  final ValueChanged<DetentRangeValues>? onChanged;
  final String? label;

  /// [Axis.vertical] draws a mixer-style fader with min at the bottom; the
  /// upper and lower readouts sit beside it at the top and bottom.
  final Axis axis;

  /// Height of a vertical slider. A horizontal slider fills its width.
  final double length;
  @override
  State<DetentRangeSlider> createState() => _DetentRangeSliderState();
}

class _DetentRangeSliderState extends State<DetentRangeSlider> {
  final lower = FocusNode(), upper = FocusNode();
  bool start = true, dragging = false;
  @override
  void dispose() {
    lower.dispose();
    upper.dispose();
    super.dispose();
  }

  _Scale get _scale =>
      _Scale(widget.min, widget.max, widget.divisions, widget.unavailable);

  void change(double v, bool first) {
    final w = widget;
    final next = _scale.within(
      v,
      first ? _scale.floorFor(w.values.end) : w.values.start,
      first ? w.values.end : _scale.ceilingFor(w.values.start),
    );
    if (next == null) return;
    w.onChanged?.call(
      first
          ? DetentRangeValues(next.clamp(w.min, w.values.end), w.values.end)
          : DetentRangeValues(
              w.values.start,
              next.clamp(w.values.start, w.max),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    Widget target(bool first, double sink) {
      final value = first ? w.values.start : w.values.end,
          node = first ? lower : upper;
      return Focus(
        focusNode: node,
        canRequestFocus: w.onChanged != null,
        onFocusChange: (_) => setState(() {}),
        onKeyEvent: (_, e) {
          if (e is KeyUpEvent || w.onChanged == null) {
            return KeyEventResult.ignored;
          }
          final next = _adjustValue(
            e.logicalKey,
            value,
            first ? _scale.floorFor(w.values.end) : w.values.start,
            first ? w.values.end : _scale.ceilingFor(w.values.start),
            (w.max - w.min) / (w.divisions ?? 100),
          );
          if (next == null) return KeyEventResult.ignored;
          change(next, first);
          return KeyEventResult.handled;
        },
        child: DetentFocusRing(
          focused: node.hasFocus,
          child: _sunk(
            sink,
            Text(
              '${first ? '下限' : '上限'} ${value.toStringAsFixed(1)}',
              style: DetentTheme.of(context).textTheme.caption,
            ),
          ),
        ),
      );
    }

    final vertical = w.axis == Axis.vertical;
    final enabled = w.onChanged != null;
    return _Detent(
      steps: [
        _stepOf(w.values.start, w.min, w.max, w.divisions),
        _stepOf(w.values.end, w.min, w.max, w.divisions),
      ],
      builder: (context, click) =>
          _rangeLayout(context, target, vertical, enabled, click),
    );
  }

  Widget _rangeLayout(
    BuildContext context,
    Widget Function(bool first, double sink) target,
    bool vertical,
    bool enabled,
    DetentClick click,
  ) {
    final w = widget;
    final track = LayoutBuilder(
      builder: (ctx, c) {
        double value(Offset p) {
          final fraction = vertical
              ? 1 - (p.dy - 24) / math.max(1, w.length - 48)
              : (p.dx - 24) / math.max(1, c.maxWidth - 48);
          return w.min + fraction.clamp(0.0, 1.0) * (w.max - w.min);
        }

        void begin(Offset p) {
          final v = value(p);
          start = (v - w.values.start).abs() <= (v - w.values.end).abs();
          (start ? lower : upper).requestFocus();
          change(v, start);
        }

        void grab(Offset p) {
          setState(() => dragging = true);
          begin(p);
        }

        void let() => setState(() => dragging = false);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: enabled ? (e) => begin(e.localPosition) : null,
          onHorizontalDragStart: enabled && !vertical
              ? (e) => grab(e.localPosition)
              : null,
          onHorizontalDragUpdate: enabled && !vertical
              ? (e) => change(value(e.localPosition), start)
              : null,
          onHorizontalDragEnd: enabled && !vertical ? (_) => let() : null,
          onHorizontalDragCancel: enabled && !vertical ? let : null,
          onVerticalDragStart: enabled && vertical
              ? (e) => grab(e.localPosition)
              : null,
          onVerticalDragUpdate: enabled && vertical
              ? (e) => change(value(e.localPosition), start)
              : null,
          onVerticalDragEnd: enabled && vertical ? (_) => let() : null,
          onVerticalDragCancel: enabled && vertical ? let : null,
          child: _Glide(
            value: w.max == w.min
                ? 0
                : (w.values.start - w.min) / (w.max - w.min),
            following: dragging,
            builder: (context, lowerValue) => _Glide(
              value: w.max == w.min
                  ? 0
                  : (w.values.end - w.min) / (w.max - w.min),
              following: dragging,
              builder: (context, upperValue) => DetentControlSkin(
                mechanism: vertical ? 'RangeSliderVertical' : 'RangeSlider',
                resize: true,
                state: DetentControlState(
                  value: lowerValue,
                  secondaryValue: upperValue,
                  enabled: enabled,
                  divisions: w.divisions,
                  click: click,
                  unavailable: _scale.fractions,
                ),
                inputBuilder: (_, _) => vertical
                    ? SizedBox(width: 64, height: w.length)
                    : const SizedBox(height: 64, width: double.infinity),
              ),
            ),
          ),
        );
      },
    );

    return Semantics(
      label: w.label,
      hint: _scale.hint,
      child: vertical
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                track,
                const SizedBox(width: 8),
                SizedBox(
                  height: w.length,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      target(false, click.sink[1]),
                      target(true, click.sink[0]),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                track,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    target(true, click.sink[0]),
                    target(false, click.sink[1]),
                  ],
                ),
              ],
            ),
    );
  }
}

/// A rotary value control drawn as an instrument: a 270° track that fills
/// with ink up to the value like the Slider, ruler ticks, and a raised disc
/// with a pointer. The value is shown below the knob.
class DetentRotaryKnob extends StatefulWidget {
  const DetentRotaryKnob({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.onChanged,
    this.label = '値',
    this.valueLabel,
    this.size = 96,
    this.divisions,
  }) : assert(divisions == null || divisions > 0);
  final double value, min, max, step, size;

  /// Splits the range into this many steps, like [DetentSlider.divisions]:
  /// the value snaps to them, keys move one step, the ruler marks each step
  /// when they fit, and landing on a new step lights its tick
  /// (DESIGN_SYSTEM.md §5.15). Null keeps the value continuous and moves
  /// keys by [step].
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final String label;
  final String? valueLabel;
  @override
  State<DetentRotaryKnob> createState() => _DetentRotaryKnobState();
}

class _DetentRotaryKnobState extends State<DetentRotaryKnob> {
  bool focused = false, dragging = false;
  double? drag;
  bool get _stepped => widget.divisions != null && widget.max > widget.min;
  void set(double v) {
    final w = widget;
    var next = v.clamp(w.min, w.max);
    if (_stepped) {
      next =
          w.min +
          ((next - w.min) / (w.max - w.min) * w.divisions!).round() /
              w.divisions! *
              (w.max - w.min);
    }
    w.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final t = DetentTheme.of(context);
    final fraction = (w.value.clamp(w.min, w.max) - w.min) / (w.max - w.min);
    final step = _stepped ? (w.max - w.min) / w.divisions! : w.step;
    return Semantics(
      label: w.label,
      value: w.valueLabel ?? '${w.value}',
      increasedValue: '${(w.value + step).clamp(w.min, w.max)}',
      decreasedValue: '${(w.value - step).clamp(w.min, w.max)}',
      onIncrease: w.onChanged == null ? null : () => set(w.value + step),
      onDecrease: w.onChanged == null ? null : () => set(w.value - step),
      child: Focus(
        onFocusChange: (v) => setState(() => focused = v),
        canRequestFocus: w.onChanged != null,
        onKeyEvent: (_, e) {
          if (w.onChanged == null || e is KeyUpEvent) {
            return KeyEventResult.ignored;
          }
          final k = e.logicalKey;
          if (k == LogicalKeyboardKey.arrowUp ||
              k == LogicalKeyboardKey.arrowRight) {
            set(w.value + step);
          } else if (k == LogicalKeyboardKey.arrowDown ||
              k == LogicalKeyboardKey.arrowLeft) {
            set(w.value - step);
          } else if (k == LogicalKeyboardKey.home) {
            set(w.min);
          } else if (k == LogicalKeyboardKey.end) {
            set(w.max);
          } else if (k == LogicalKeyboardKey.pageUp) {
            set(w.value + 10 * step);
          } else if (k == LogicalKeyboardKey.pageDown) {
            set(w.value - 10 * step);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: GestureDetector(
          onVerticalDragStart: w.onChanged == null
              ? null
              : (_) {
                  drag = w.value;
                  setState(() => dragging = true);
                },
          onVerticalDragEnd: (_) => setState(() => dragging = false),
          onVerticalDragCancel: () => setState(() => dragging = false),
          onVerticalDragUpdate: w.onChanged == null
              ? null
              : (e) {
                  drag = (drag! - e.delta.dy * (w.max - w.min) / 160).clamp(
                    w.min,
                    w.max,
                  );
                  set(drag!);
                },
          onDoubleTap: w.onChanged == null
              ? null
              : () async {
                  final result = await showDetentDialog<double>(
                    context: context,
                    builder: (ctx) => _KnobValueDialog(
                      label: w.label,
                      value: w.value,
                      min: w.min,
                      max: w.max,
                    ),
                  );
                  if (result != null && mounted) set(result);
                },
          child: _Detent(
            steps: [_stepOf(w.value, w.min, w.max, w.divisions)],
            builder: (context, click) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DetentFocusRing(
                  focused: focused,
                  radius: w.size / 2,
                  child: SizedBox.square(
                    dimension: w.size,
                    child: AnimatedScale(
                      scale: dragging ? .98 : 1,
                      duration: t.motionDuration(
                        context,
                        dragging
                            ? DetentDuration.press
                            : DetentDuration.release,
                      ),
                      curve: DetentEasing.standard,
                      child: _Glide(
                        value: fraction,
                        following: dragging,
                        builder: (_, shown) => CustomPaint(
                          painter: _KnobPainter(t, shown, w.divisions, click),
                        ),
                      ),
                    ),
                  ),
                ),
                _sunk(
                  click.sink[0],
                  Text(
                    w.valueLabel ?? w.value.toStringAsFixed(0),
                    style: t.textTheme.readout,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.t, this.fraction, this.divisions, this.click);
  final DetentThemeData t;
  final double fraction;
  final int? divisions;
  final DetentClick click;

  /// Extra length of a lit tick. Shorter than the Slider's so the longest
  /// tick stops at the disc's rim instead of slipping under it.
  static const _grow = 4.0;
  static const _start = math.pi * .75, _sweep = math.pi * 1.5;
  static Offset _dir(double f) =>
      Offset(math.cos(_start + f * _sweep), math.sin(_start + f * _sweep));

  @override
  void paint(Canvas c, Size s) {
    final center = s.center(Offset.zero), r = s.shortestSide / 2;
    // The track: 5px like the Slider, ink up to the value.
    final rect = Rect.fromCircle(center: center, radius: r - 5);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    c.drawArc(rect, _start, _sweep, false, track..color = t.border);
    if (fraction > 0) {
      c.drawArc(rect, _start, _sweep * fraction, false, track..color = t.ink);
    }
    // Ruler ticks: one per step when they fit, otherwise 20 intervals.
    // Quarter marks are longer.
    final steps = divisions;
    final n =
        steps != null && (r - 12) * _sweep / steps >= DetentClick.minSpacing
        ? steps
        : 20;
    double tickLength(int i) => (i * 4) % n == 0 ? 6 : 3;
    final line = Paint()
      ..color = t.controlBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i <= n; i++) {
      final d = _dir(i / n);
      c.drawLine(
        center + d * (r - 12),
        center + d * (r - 12 - tickLength(i)),
        line,
      );
    }
    // The ticks of the steps just reached, lit and reaching inward.
    if (steps != null && click.glow > 0) {
      final lit = Paint()
        ..color = Color.lerp(t.controlBorder, t.ink, click.glow)!
        ..strokeWidth = 1;
      for (final i in click.ticks) {
        final d = _dir(i / steps);
        final base = n == steps ? tickLength(i) : 3.0;
        c.drawLine(
          center + d * (r - 12),
          center + d * (r - 12 - base - _grow * click.reach),
          lit,
        );
      }
    }
    // The raised disc with its offset base and a short pointer at the rim.
    // A step sinks the disc 1px toward its base; the base stays put.
    const base = Offset(1, 2);
    final sunk =
        center + base / base.distance * DetentClick.depth * click.sink[0];
    final disc = r - 22;
    c.drawCircle(center + base, disc, Paint()..color = detentKeyBase(t.raised));
    c.drawCircle(sunk, disc, Paint()..color = t.raised);
    c.drawCircle(sunk, disc, line);
    c.drawLine(
      sunk + _dir(fraction) * (disc - 9),
      sunk + _dir(fraction) * (disc - 2),
      Paint()
        ..color = t.ink
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.t != t ||
      old.fraction != fraction ||
      old.divisions != divisions ||
      old.click != click;
}

class _KnobValueDialog extends StatefulWidget {
  const _KnobValueDialog({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
  });
  final String label;
  final double value, min, max;
  @override
  State<_KnobValueDialog> createState() => _KnobValueDialogState();
}

class _KnobValueDialogState extends State<_KnobValueDialog> {
  late final c = TextEditingController(text: '${widget.value}');
  String? error;
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void submit() {
    final n = double.tryParse(c.text);
    if (n == null || !n.isFinite || n < widget.min || n > widget.max) {
      setState(() => error = '${widget.min}〜${widget.max} の値を入力してください');
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) => DetentDialogFrame(
    title: Text(widget.label),
    content: DetentTextField(
      controller: c,
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      errorText: error,
      onSubmitted: (_) => submit(),
    ),
    actions: [
      DetentPlainButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('キャンセル'),
      ),
      DetentPlainButton(onPressed: submit, child: const Text('適用')),
    ],
  );
}

/// Draws [value] straight away while [following] a pointer, so dragging is
/// never delayed. Jumps from keys, a click on the track, or the host ease
/// over `DetentDuration.press` so the eye can follow where the mark went.
/// Only the drawing glides; readouts and semantics show the true value.
class _Glide extends StatelessWidget {
  const _Glide({
    required this.value,
    required this.following,
    required this.builder,
  });
  final double value;
  final bool following;
  final Widget Function(BuildContext context, double value) builder;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value),
    duration: following
        ? Duration.zero
        : DetentTheme.of(context).motionDuration(context, DetentDuration.press),
    curve: DetentEasing.standard,
    builder: (context, v, _) => builder(context, v),
  );
}

/// A slider's scale: its range, its steps and the ranges that cannot be
/// chosen (DESIGN_SYSTEM.md §5.16). The ends of an unavailable range can be
/// chosen; only the values strictly between are out.
class _Scale {
  _Scale(this.min, this.max, this.divisions, List<DetentRangeValues> ranges)
    : blocked = _merge(ranges, min, max);

  final double min, max;
  final int? divisions;

  /// The unavailable ranges inside [min]–[max], sorted and merged.
  final List<DetentRangeValues> blocked;

  double get _eps => (max - min) * 1e-9;

  static List<DetentRangeValues> _merge(
    List<DetentRangeValues> ranges,
    double min,
    double max,
  ) {
    final sorted = [
      for (final r in ranges)
        if (r.end > min && r.start < max && r.end > r.start)
          DetentRangeValues(math.max(r.start, min), math.min(r.end, max)),
    ]..sort((a, b) => a.start.compareTo(b.start));
    final merged = <DetentRangeValues>[];
    for (final r in sorted) {
      if (merged.isNotEmpty && r.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add(DetentRangeValues(last.start, math.max(last.end, r.end)));
      } else {
        merged.add(r);
      }
    }
    return merged;
  }

  bool get _stepped => divisions != null && max > min;
  double get _unit => (max - min) / divisions!;

  double snap(double v) {
    final c = v.clamp(min, max);
    return _stepped ? min + ((c - min) / _unit).round() * _unit : c;
  }

  /// The nearest step at or below [v] (the value itself when continuous).
  double _floorStep(double v) =>
      _stepped ? min + ((v - min) / _unit + 1e-9).floor() * _unit : v;

  /// The nearest step at or above [v].
  double _ceilStep(double v) =>
      _stepped ? min + ((v - min) / _unit - 1e-9).ceil() * _unit : v;

  DetentRangeValues? _blockOf(double v) {
    for (final r in blocked) {
      if (v > r.start + _eps && v < r.end - _eps) return r;
    }
    return null;
  }

  bool _ok(double v) =>
      v >= min - _eps && v <= max + _eps && _blockOf(v) == null;

  /// The selectable value nearest [v], snapped to the steps. When [v] falls
  /// in an unavailable range, [toward] picks the end on that side (+1 up,
  /// −1 down) if it can be chosen; 0 picks the nearer end. Null when
  /// nothing can be chosen there.
  double? selectable(double v, {int toward = 0}) {
    final s = snap(v);
    final r = _blockOf(s);
    if (r == null) return s;
    final below = _floorStep(r.start), above = _ceilStep(r.end);
    final lo = _ok(below) ? below : null, hi = _ok(above) ? above : null;
    if (lo == null || hi == null) return lo ?? hi;
    if (toward > 0) return hi;
    if (toward < 0) return lo;
    return (v - lo).abs() <= (hi - v).abs() ? lo : hi;
  }

  /// The lowest value the lower thumb can take below [upper] without
  /// taking in an unavailable range.
  double floorFor(double upper) {
    var floor = min;
    for (final r in blocked) {
      if (r.end <= upper + _eps) floor = math.max(floor, r.end);
    }
    return floor;
  }

  /// The highest value the upper thumb can take above [lower].
  double ceilingFor(double lower) {
    var ceiling = max;
    for (final r in blocked.reversed) {
      if (r.start >= lower - _eps) ceiling = math.min(ceiling, r.start);
    }
    return ceiling;
  }

  /// [v] held between [lo] and [hi] and snapped to a step inside them, or
  /// null when no step fits.
  double? within(double v, double lo, double hi) {
    var next = snap(v.clamp(lo, math.max(lo, hi)));
    if (next < lo - _eps) next = _ceilStep(lo);
    if (next > hi + _eps) next = _floorStep(hi);
    return next < lo - _eps || next > hi + _eps ? null : next;
  }

  /// The unavailable ranges as fractions of the track, for the skin.
  List<(double, double)> get fractions => max <= min
      ? const []
      : [
          for (final r in blocked)
            ((r.start - min) / (max - min), (r.end - min) / (max - min)),
        ];

  /// Read out with the value so the ranges are known before landing on
  /// their ends.
  String? get hint => blocked.isEmpty
      ? null
      : '選べない範囲 ${blocked.map((r) => '${r.start}〜${r.end}').join('、')}';
}

/// The step index of [value] on a scale of [divisions], or null when the
/// value is continuous.
int? _stepOf(double value, double min, double max, int? divisions) =>
    divisions == null || max <= min
    ? null
    : ((value.clamp(min, max) - min) / (max - min) * divisions).round();

/// Step-crossing feedback (DESIGN_SYSTEM.md §5.15): when a thumb lands on a
/// new step, that step's tick lights in `text.primary` and reaches further
/// at once, holds for Hover and settles over Selection, while the thumb and
/// its readout sink 1px over Press and come back over Release.
///
/// Only the step reached lights, never the ones passed on the way, so a
/// jump from Home / End, a click on the track or the host lights its
/// destination alone, and a fast drag lights one tick per frame per thumb.
/// It never delays the value: the thumb is drawn where it is and only sinks
/// across the track. Reduced motion keeps the lit color for the same time,
/// switched rather than faded, without the reach or the sink.
class _Detent extends StatefulWidget {
  const _Detent({required this.steps, required this.builder});

  /// The step index of each thumb; null for a continuous value.
  final List<int?> steps;
  final Widget Function(BuildContext context, DetentClick click) builder;
  @override
  State<_Detent> createState() => _DetentState();
}

class _DetentState extends State<_Detent> with SingleTickerProviderStateMixin {
  late final clock = AnimationController(vsync: this);
  List<int> ticks = const [];
  List<bool> moved = const [false, false];

  static Duration get _settle =>
      DetentDuration.hover + DetentDuration.selection;
  static Duration get _sink => DetentDuration.press + DetentDuration.release;

  @override
  void didUpdateWidget(_Detent old) {
    super.didUpdateWidget(old);
    final now = widget.steps, before = old.steps;
    final next = <int>[];
    final thumbs = [false, false];
    for (var k = 0; k < now.length && k < 2; k++) {
      final a = k < before.length ? before[k] : null, b = now[k];
      if (a != null && b != null && a != b) {
        next.add(b);
        thumbs[k] = true;
      }
    }
    if (next.isEmpty) return;
    ticks = next;
    moved = thumbs;
    clock.duration = _settle > _sink ? _settle : _sink;
    clock.forward(from: 0);
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: clock,
    builder: (context, _) {
      if (!clock.isAnimating) return widget.builder(context, DetentClick.none);
      final ms = clock.value * clock.duration!.inMicroseconds / 1000;
      final hold = DetentDuration.hover.inMicroseconds / 1000,
          fade = DetentDuration.selection.inMicroseconds / 1000,
          down = DetentDuration.press.inMicroseconds / 1000,
          up = DetentDuration.release.inMicroseconds / 1000;
      final curve = DetentEasing.standard;
      final reduced = DetentTheme.of(context).reduceMotion(context);
      final double glow;
      if (reduced) {
        glow = ms < hold + fade ? 1 : 0;
      } else {
        glow = ms <= hold
            ? 1
            : 1 - curve.transform(((ms - hold) / fade).clamp(0.0, 1.0));
      }
      final sink = reduced
          ? 0.0
          : ms <= down
          ? curve.transform(ms / down)
          : 1 - curve.transform(((ms - down) / up).clamp(0.0, 1.0));
      return widget.builder(
        context,
        DetentClick(
          ticks: ticks,
          glow: glow,
          reach: reduced ? 0 : glow,
          sink: [moved[0] ? sink : 0, moved[1] ? sink : 0],
        ),
      );
    },
  );
}

/// Sinks a readout by [DetentClick.depth] as its thumb lands on a step.
Widget _sunk(double sink, Widget child) => Transform.translate(
  offset: Offset(0, DetentClick.depth * sink),
  child: child,
);
