import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import '../feedback/loop.dart';
import 'theme.dart';
import 'tokens.g.dart';

export 'package:flutter/widgets.dart';

export 'theme.dart';
export 'tokens.g.dart';

/// A filled plate: `bg.raised` by default, with an 8px corner.
///
/// Floating plates (menus, popovers, dialogs, toasts) use it with a 1px
/// `border.control` outline and no shadow (DESIGN_SYSTEM.md §5.11, P0).
class DetentSurface extends StatelessWidget {
  const DetentSurface({
    super.key,
    this.color,
    this.shape,
    this.borderRadius,
    @Deprecated(
      'Floating plates have no shadow (DESIGN_SYSTEM.md §5.11), so '
      'elevation has no effect. Give the plate a border.control outline '
      'through shape instead.',
    )
    this.elevation = 0,
    required this.child,
  });
  final Color? color;
  final ShapeBorder? shape;
  final BorderRadius? borderRadius;
  @Deprecated(
    'Floating plates have no shadow (DESIGN_SYSTEM.md §5.11), so elevation '
    'has no effect.',
  )
  final double elevation;
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: color ?? DetentTheme.of(context).raised,
      shape:
          shape ??
          RoundedRectangleBorder(
            borderRadius:
                borderRadius ?? BorderRadius.circular(DetentRadius.menu),
          ),
    ),
    child: child,
  );
}

/// A display window: `bg.display` with a 6px corner, recessed into the
/// ground by a 2px shade along its inner top edge and a 1px `bg.raised` lip
/// along its inner bottom edge (DESIGN_SYSTEM.md §5.12).
///
/// Readouts such as the Meter and the TaskStatus panel sit in one. High
/// contrast drops the shading and outlines the window in `border.control`.
class DetentDisplayWindow extends StatelessWidget {
  const DetentDisplayWindow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(8),
    this.constraints,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BoxConstraints? constraints;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final radius = BorderRadius.circular(DetentRadius.control);
    return CustomPaint(
      foregroundPainter: t.highContrast
          ? null
          : _RecessPainter(radius: radius, lip: t.raised),
      child: Container(
        constraints: constraints,
        padding: padding,
        decoration: BoxDecoration(
          color: t.display,
          borderRadius: radius,
          border: t.highContrast ? Border.all(color: t.controlBorder) : null,
        ),
        child: child,
      ),
    );
  }
}

class _RecessPainter extends CustomPainter {
  const _RecessPainter({required this.radius, required this.lip});
  final BorderRadius radius;
  final Color lip;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(radius.toRRect(rect));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 2),
      Paint()..color = DetentColors.black.withValues(alpha: .55),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1, size.width, 1),
      Paint()..color = lip,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RecessPainter old) =>
      old.radius != radius || old.lip != lip;
}

/// Hatching (DESIGN_SYSTEM.md §5.16): 45° drafting lines, 1px
/// `border.subtle` 7px apart, rising to the right like CSS
/// `repeating-linear-gradient(-45deg)`. High contrast raises the lines to
/// `border.control`.
///
/// It means one of two things only: an empty place where something can go,
/// or a range of values that cannot be chosen. It never marks a disabled
/// control, which keeps its own look, and never draws a loading skeleton,
/// which would show shapes that do not exist yet.
///
/// The lines sit behind [child]. A [label] is centred on top with the ground
/// knocked out under it alone, in [ground] (the colour the hatch is placed
/// on, `bg.canvas` by default), so the text reads without filling the area.
/// Without a [child] the hatch fills the space it is given, or shrinks to
/// the label where that space is unbounded. [borderRadius] clips the lines,
/// for example to sit 1px inside a frame's outline.
class DetentHatch extends StatelessWidget {
  const DetentHatch({
    super.key,
    this.child,
    this.label,
    this.ground,
    this.borderRadius = BorderRadius.zero,
  });

  /// Content drawn over the lines.
  final Widget? child;

  /// Text centred over the lines, on a knockout in [ground].
  final String? label;

  /// The colour the hatch is placed on. Defaults to `bg.canvas`; pass
  /// `bg.inset` or `bg.raised` when the hatch sits on that ground.
  final Color? ground;

  /// Clips the lines to rounded corners.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final tag = label == null
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              color: ground ?? t.canvas,
              borderRadius: BorderRadius.circular(
                DetentTokens.hatch_knockout_radius,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DetentTokens.hatch_knockout_paddingX,
                vertical: DetentTokens.hatch_knockout_paddingY,
              ),
              child: Text(
                label!,
                textAlign: TextAlign.center,
                style: t.textTheme.caption.copyWith(color: t.muted),
              ),
            ),
          );
    final content = child == null
        ? Center(child: tag)
        : tag == null
        ? child!
        : Stack(alignment: Alignment.center, children: [child!, tag]);
    return CustomPaint(
      painter: _HatchPainter(color: detentHatchColor(t), radius: borderRadius),
      child: content,
    );
  }
}

/// The line colour of hatching: `border.subtle`, or `border.control` in
/// high contrast (DESIGN_SYSTEM.md §5.16).
Color detentHatchColor(DetentThemeData t) =>
    t.highContrast ? t.controlBorder : t.border;

/// Paints hatching over [rect], clipped to it: 1px lines 7px apart that rise
/// to the right. [mirror] draws them falling to the right instead, for a
/// canvas that is turned a quarter so they still rise on screen.
void paintDetentHatch(
  Canvas canvas,
  Rect rect,
  Color color, {
  bool mirror = false,
}) {
  if (rect.isEmpty) return;
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = DetentTokens.hatch_stroke
    ..isAntiAlias = true;
  // 7px between the lines, measured across them as in CSS.
  final period = DetentTokens.hatch_spacing * math.sqrt2;
  final w = rect.width, h = rect.height;
  canvas.save();
  canvas.clipRect(rect);
  for (var c = period / 2; c < w + h; c += period) {
    // Rising: x + y = c. Falling: x − y = c − h.
    final a = mirror ? Offset(c - h, 0) : Offset(c, 0);
    final b = mirror ? Offset(c, h) : Offset(c - h, h);
    canvas.drawLine(rect.topLeft + a, rect.topLeft + b, paint);
  }
  canvas.restore();
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter({required this.color, required this.radius});
  final Color color;
  final BorderRadius radius;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    if (radius != BorderRadius.zero) canvas.clipRRect(radius.toRRect(rect));
    paintDetentHatch(canvas, rect, color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HatchPainter old) =>
      old.color != color || old.radius != radius;
}

class DetentBox extends StatelessWidget {
  const DetentBox({super.key, required this.body, this.backgroundColor});
  final Widget body;
  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: backgroundColor ?? DetentTheme.of(context).canvas,
    child: body,
  );
}

class DetentInk extends StatefulWidget {
  const DetentInk({
    super.key,
    required this.child,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.color,
    this.hoverColor,
    this.selected = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus, selected;
  final Color? color, hoverColor;
  @override
  State<DetentInk> createState() => _DetentInkState();
}

class _DetentInkState extends State<DetentInk> {
  bool hover = false, focus = false;
  @override
  Widget build(BuildContext context) => Semantics(
    button: widget.onTap != null,
    enabled: widget.onTap != null,
    selected: widget.selected,
    child: FocusableActionDetector(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.onTap != null,
      onShowFocusHighlight: (v) => setState(() => focus = v),
      onShowHoverHighlight: (v) => setState(() => hover = v),
      mouseCursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        // The focus ring shows at once; only the hover fill eases.
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(
              color: focus
                  ? DetentTheme.of(context).focus
                  : DetentColors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(DetentRadius.control),
          ),
          child: AnimatedContainer(
            duration: DetentTheme.of(context)
                .motionDuration(context, DetentDuration.hover),
            curve: DetentEasing.standard,
            decoration: BoxDecoration(
              // Hover never hides the selection surface.
              color: hover && !widget.selected
                  ? widget.hoverColor ?? DetentTheme.of(context).hover
                  : widget.color ?? DetentColors.transparent,
              borderRadius: BorderRadius.circular(DetentRadius.control),
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

class DetentPlainButton extends StatelessWidget {
  const DetentPlainButton({
    super.key,
    required this.child,
    this.onPressed,
    this.autofocus = false,
    this.focusNode,
  });
  final Widget child;
  final VoidCallback? onPressed;
  final bool autofocus;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) => DetentInk(
    onTap: onPressed,
    autofocus: autofocus,
    focusNode: focusNode,
    child: Padding(padding: const EdgeInsets.all(8), child: child),
  );
}

class DetentIconAction extends StatelessWidget {
  const DetentIconAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.padding = const EdgeInsets.all(6),
    this.constraints = const BoxConstraints(minWidth: 28, minHeight: 28),
  });
  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final EdgeInsetsGeometry padding;
  final BoxConstraints constraints;
  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      label: tooltip,
      child: DetentInk(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: constraints,
          child: Padding(padding: padding, child: icon),
        ),
      ),
    );
    return tooltip == null
        ? button
        : DetentHint(message: tooltip!, child: button);
  }
}

/// The selection lamp (DESIGN_SYSTEM.md §5.10). Every selectable item in a
/// set carries one: lit in `text.primary` when chosen, an unlit
/// `border.control` ring otherwise. It is never yellow (principle 3) and
/// stays the same size in every state so the layout never shifts.
class DetentSelectionLamp extends StatelessWidget {
  const DetentSelectionLamp({
    super.key,
    required this.lit,
    this.enabled = true,
    this.pulse = false,
  });
  final bool lit, enabled;

  /// While [lit], the light breathes to show the control is waiting for
  /// something, such as a key to record. It holds steady with reduced
  /// motion or high contrast, so never rely on it alone.
  final bool pulse;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final ring = lit ? t.ink : t.controlBorder;
    // Only a lit, pulsing lamp carries a loop; rows of plain lamps stay
    // cheap.
    if (!pulse || !lit) {
      return ExcludeSemantics(
        child: Opacity(opacity: enabled ? 1 : .5, child: _lamp(t, ring)),
      );
    }
    return ExcludeSemantics(
      child: DetentLoop(
        period: const Duration(milliseconds: 1600),
        running: !t.highContrast,
        builder: (context, phase) => Opacity(
          // 1 → .35 → 1 once a period.
          opacity:
              (enabled ? 1 : .5) *
              (1 - .65 * (.5 - .5 * math.cos(phase * 2 * math.pi))),
          child: _lamp(t, ring),
        ),
      ),
    );
  }

  Widget _lamp(DetentThemeData t, Color ring) => Builder(
    builder: (context) => AnimatedContainer(
      duration: t.motionDuration(context, DetentDuration.selection),
      curve: DetentEasing.standard,
      width: DetentTokens.selection_lamp_size,
      height: DetentTokens.selection_lamp_size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: lit ? t.ink : DetentColors.transparent,
        border: Border.all(
          color: ring,
          width: DetentTokens.selection_lamp_stroke,
        ),
      ),
    ),
  );
}

class DetentTile extends StatelessWidget {
  const DetentTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.dense = false,
    this.selected = false,
    this.enabled = true,
    this.contentPadding = const EdgeInsets.all(8),
    this.minTileHeight,
    this.tileColor,
    this.hoverColor,
    this.selectedTileColor,
    this.selectedColor,
    this.shape,
    this.lamp = false,
  });
  final Widget title;
  final Widget? subtitle, leading, trailing;
  final VoidCallback? onTap;
  final bool dense, selected, enabled;

  /// Marks the tile as one of a selectable set: it shows a
  /// [DetentSelectionLamp] at its start (after [contentPadding], so tree
  /// indentation stays intact) and a semibold title when [selected]. The
  /// selection paints no surface.
  ///
  /// Without it, [selected] is a transient highlight (e.g. the active command
  /// in a palette) filled with [selectedTileColor] or `state.hover`.
  final bool lamp;
  final EdgeInsetsGeometry contentPadding;
  final double? minTileHeight;
  final Color? tileColor, hoverColor, selectedTileColor, selectedColor;
  final ShapeBorder? shape;
  @override
  Widget build(BuildContext context) => DetentInk(
    onTap: enabled ? onTap : null,
    selected: selected,
    color: selected && !lamp
        ? selectedTileColor ?? DetentTheme.of(context).hover
        : tileColor,
    hoverColor: hoverColor,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minTileHeight ?? DetentTheme.of(context).controlHeight,
      ),
      child: Padding(
        padding: contentPadding,
        child: Row(
          children: [
            if (lamp) ...[
              DetentSelectionLamp(lit: selected, enabled: enabled),
              const SizedBox(width: DetentTokens.selection_lamp_gap),
            ],
            if (leading != null) ...[leading!, const SizedBox(width: 8)],
            Expanded(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: selected
                      ? selectedColor ?? DetentTheme.of(context).ink
                      : null,
                  fontWeight: selected && lamp ? FontWeight.w600 : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [title, ?subtitle],
                ),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    ),
  );
}

class DetentPopupController {
  _DetentPopupAnchorState? _anchor;
  DetentPopupController get root => _anchor?.parent?.root ?? this;

  /// Whether the popup is open or opening. A popup on its way out counts
  /// as closed, and opening it again turns it back from where it is.
  bool get isOpen => _anchor?.opened ?? false;
  void open({Offset? position}) => _anchor?.open(position);
  void close() => _anchor?.close();
  static DetentPopupController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PopupScope>()?.controller;
  void closeAll() {
    final parent = _anchor?.parent;
    close();
    parent?.closeAll();
  }
}

class _PopupScope extends InheritedWidget {
  const _PopupScope({required this.controller, required super.child});
  final DetentPopupController controller;
  @override
  bool updateShouldNotify(_PopupScope old) => old.controller != controller;
}

class DetentPopupAnchor extends StatefulWidget {
  const DetentPopupAnchor({
    super.key,
    this.controller,
    this.childFocusNode,
    required this.menuChildren,
    required this.builder,
    this.alignmentOffset = const Offset(0, 4),
    this.padding = const EdgeInsets.all(8),
    this.focusMenu = false,
    this.onClose,
    this.surfaceColor,
    this.borderColor,
    this.radius = DetentRadius.menu,
  });
  final DetentPopupController? controller;
  final FocusNode? childFocusNode;
  final List<Widget> menuChildren;
  final Widget Function(BuildContext, DetentPopupController, Widget?) builder;
  final Offset alignmentOffset;
  final EdgeInsetsGeometry padding;
  final bool focusMenu;
  final Color? surfaceColor, borderColor;
  final double radius;
  final VoidCallback? onClose;
  @override
  State<DetentPopupAnchor> createState() => _DetentPopupAnchorState();
}

class _DetentPopupAnchorState extends State<DetentPopupAnchor>
    with SingleTickerProviderStateMixin {
  final portal = OverlayPortalController();
  late final presence = AnimationController(vsync: this)
    ..addStatusListener((s) {
      if (s == AnimationStatus.dismissed && portal.isShowing) portal.hide();
    });
  late final shown = CurvedAnimation(
    parent: presence,
    curve: DetentEasing.standard,
    reverseCurve: DetentEasing.exit.flipped,
  );
  bool opened = false;
  final link = LayerLink();
  final anchor = GlobalKey();
  final menuFocus = FocusScopeNode();
  late final own = DetentPopupController();
  DetentPopupController get control => widget.controller ?? own;
  DetentPopupController? parent;
  Offset? position;
  ScrollPosition? scroll;
  @override
  void initState() {
    super.initState();
    control._anchor = this;
  }

  @override
  void didUpdateWidget(DetentPopupAnchor old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? own)._anchor = null;
      control._anchor = this;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    parent = DetentPopupController.maybeOf(context);
    final next = Scrollable.maybeOf(context)?.position;
    if (next != scroll) {
      scroll?.removeListener(close);
      scroll = next;
      scroll?.addListener(close);
    }
  }

  void open(Offset? at) {
    position = at;
    opened = true;
    presence.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.overlay);
    if (!portal.isShowing) portal.show();
    // Rebuild the overlay so it takes focus and pointers again when it is
    // reopened on its way out.
    setState(() {});
    presence.forward();
    if (widget.focusMenu) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && portal.isShowing) {
          menuFocus.requestFocus();
          menuFocus.nextFocus();
        }
      });
    }
  }

  void close() {
    if (!opened || !mounted) return;
    opened = false;
    presence.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.overlay);
    setState(() {});
    presence.reverse();
    widget.onClose?.call();
  }

  @override
  void dispose() {
    scroll?.removeListener(close);
    control._anchor = null;
    shown.dispose();
    presence.dispose();
    menuFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PopupScope(
    controller: control,
    child: TapRegion(
      groupId: control.root,
      onTapOutside: (_) => close(),
      child: OverlayPortal(
        controller: portal,
        overlayChildBuilder: (ctx) {
          final box = anchor.currentContext!.findRenderObject()! as RenderBox;
          final origin = box.localToGlobal(Offset.zero);
          final rect = origin & box.size;
          final t = DetentTheme.of(context);
          return Positioned.fill(
            child: CompositedTransformFollower(
              link: link,
              showWhenUnlinked: false,
              offset: -origin,
              child: CustomSingleChildLayout(
                delegate: _PopupLayout(
                  rect,
                  position,
                  widget.alignmentOffset,
                  Directionality.of(context),
                  shown,
                ),
                // On its way out the popup no longer takes pointers, focus,
                // or a place in the semantics tree.
                child: _Leaving(
                  leaving: !opened,
                  opacity: shown,
                  child: TapRegion(
                    groupId: control.root,
                    child: FocusScope(
                      node: menuFocus,
                      canRequestFocus: widget.focusMenu,
                      child: Focus(
                        canRequestFocus: false,
                        skipTraversal: true,
                        onKeyEvent: (_, e) {
                          if (e is KeyUpEvent) return KeyEventResult.ignored;
                          if (e.logicalKey == LogicalKeyboardKey.escape) {
                            close();
                            widget.childFocusNode?.requestFocus();
                            return KeyEventResult.handled;
                          }
                          if (widget.focusMenu &&
                              (e.logicalKey == LogicalKeyboardKey.arrowDown ||
                                  e.logicalKey == LogicalKeyboardKey.arrowUp)) {
                            e.logicalKey == LogicalKeyboardKey.arrowDown
                                ? menuFocus.nextFocus()
                                : menuFocus.previousFocus();
                            return KeyEventResult.handled;
                          }
                          return KeyEventResult.ignored;
                        },
                        child: DetentTheme(
                          data: t,
                          child: DetentSurface(
                            color: widget.surfaceColor ?? t.raised,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                widget.radius,
                              ),
                              side: BorderSide(
                                color: widget.borderColor ?? t.controlBorder,
                              ),
                            ),
                            child: Padding(
                              padding: widget.padding,
                              child: IntrinsicWidth(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: widget.menuChildren,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: CompositedTransformTarget(
          link: link,
          child: KeyedSubtree(
            key: anchor,
            child: Builder(
              builder: (ctx) => widget.builder(ctx, control, null),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PopupLayout extends SingleChildLayoutDelegate {
  _PopupLayout(
    this.anchor,
    this.position,
    this.offset,
    this.direction,
    this.shown,
  ) : super(relayout: shown);
  final Rect anchor;
  final Offset? position;
  final Offset offset;
  final TextDirection direction;

  /// 0 hidden … 1 shown. The popup travels [_overlayTravel] towards where
  /// it rests, away from the anchor, while it fades in.
  final Animation<double> shown;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints(
    maxWidth: math.max(0, c.maxWidth - 16),
    maxHeight: math.max(0, c.maxHeight - 16),
  );
  @override
  Offset getPositionForChild(Size size, Size child) {
    final desiredX = position == null
        ? (direction == TextDirection.rtl
              ? anchor.right - child.width
              : anchor.left)
        : anchor.left + position!.dx;
    var y = position == null
        ? anchor.bottom + offset.dy
        : anchor.top + position!.dy;
    final above = y + child.height > size.height - 8;
    if (above) y = anchor.top - child.height - offset.dy;
    final travel = (1 - shown.value) * _overlayTravel * (above ? 1 : -1);
    return Offset(
      (desiredX + offset.dx).clamp(
        8.0,
        math.max(8, size.width - child.width - 8),
      ),
      y.clamp(8.0, math.max(8, size.height - child.height - 8)) + travel,
    );
  }

  @override
  bool shouldRelayout(_PopupLayout old) =>
      old.anchor != anchor ||
      old.position != position ||
      old.offset != offset ||
      old.direction != direction ||
      old.shown != shown;
}

/// How far an overlay moves while it appears (SPECIFICATION.md §7.3).
const _overlayTravel = 4.0;

/// The way Detent overlays arrive and leave: fading in with
/// `easing.standard` while rising [_overlayTravel] px, and fading out with
/// `easing.exit` while sinking back. Drive it with an animation that runs
/// for `DetentDuration.overlay`.
class DetentOverlayTransition extends StatefulWidget {
  const DetentOverlayTransition({
    super.key,
    required this.animation,
    required this.child,
  });
  final Animation<double> animation;
  final Widget child;
  @override
  State<DetentOverlayTransition> createState() =>
      _DetentOverlayTransitionState();
}

class _DetentOverlayTransitionState extends State<DetentOverlayTransition> {
  late CurvedAnimation shown = _curve(widget.animation);
  static CurvedAnimation _curve(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: DetentEasing.standard,
    reverseCurve: DetentEasing.exit.flipped,
  );
  @override
  void didUpdateWidget(DetentOverlayTransition old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      shown.dispose();
      shown = _curve(widget.animation);
    }
  }

  @override
  void dispose() {
    shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: shown,
    child: AnimatedBuilder(
      animation: shown,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, (1 - shown.value) * _overlayTravel),
        child: child,
      ),
    ),
  );
}

/// Fades an overlay by [opacity] and, while [leaving], keeps it out of
/// pointer, focus, and semantics so the screen behind is usable at once.
class _Leaving extends StatelessWidget {
  const _Leaving({
    required this.leaving,
    required this.opacity,
    required this.child,
  });
  final bool leaving;
  final Animation<double> opacity;
  final Widget child;
  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: opacity,
    child: IgnorePointer(
      ignoring: leaving,
      child: ExcludeFocus(
        excluding: leaving,
        child: ExcludeSemantics(excluding: leaving, child: child),
      ),
    ),
  );
}

class DetentHint extends StatefulWidget {
  const DetentHint({
    super.key,
    required this.message,
    required this.child,
    this.excludeFromSemantics = false,
  });
  final String message;
  final Widget child;
  final bool excludeFromSemantics;
  @override
  State<DetentHint> createState() => _DetentHintState();
}

class _DetentHintState extends State<DetentHint> {
  final controller = DetentPopupController();
  Timer? timer;
  void hide() {
    timer?.cancel();
    controller.close();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DetentPopupAnchor(
    controller: controller,
    surfaceColor: DetentTheme.of(context).display,
    // A floating plate: outlined like the others (DESIGN_SYSTEM.md §5.11).
    borderColor: DetentTheme.of(context).controlBorder,
    radius: DetentRadius.menu,
    padding: const EdgeInsets.all(8),
    menuChildren: [
      Text(
        widget.message,
        style: DetentTheme.of(context).textTheme.caption
            .copyWith(color: DetentTheme.of(context).inverse),
      ),
    ],
    builder: (ctx, c, _) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (v) {
        if (v) {
          c.open();
        } else {
          hide();
        }
      },
      child: MouseRegion(
        onEnter: (_) {
          timer = Timer(const Duration(milliseconds: 400), () => c.open());
        },
        onExit: (_) => hide(),
        child: widget.excludeFromSemantics
            ? widget.child
            : Semantics(tooltip: widget.message, child: widget.child),
      ),
    ),
  );
}

Future<T?> showDetentDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
  bool dismissOnEscape = true,
}) {
  final data = DetentTheme.of(context);
  Widget contents(BuildContext ctx) => DetentTheme(
    data: data,
    child: Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DetentDismissIntent(),
      },
      child: Actions(
        actions: {
          DetentDismissIntent: CallbackAction<DetentDismissIntent>(
            onInvoke: (_) {
              if (dismissOnEscape) Navigator.pop(ctx);
              return null;
            },
          ),
        },
        child: PopScope(
          canPop: dismissOnEscape,
          child: FocusTraversalGroup(
            child: FocusScope(
              autofocus: true,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: builder(ctx),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return Navigator.of(context).push<T>(
    RawDialogRoute<T>(
      barrierDismissible: barrierDismissible,
      barrierLabel: '閉じる',
      barrierColor: DetentColors.black.withValues(alpha: .4),
      transitionDuration: data.motionDuration(context, DetentDuration.overlay),
      transitionBuilder: (ctx, animation, _, child) =>
          DetentOverlayTransition(animation: animation, child: child),
      pageBuilder: (ctx, _, _) => contents(ctx),
    ),
  );
}

class DetentDismissIntent extends Intent {
  const DetentDismissIntent();
}

class DetentDialogFrame extends StatelessWidget {
  const DetentDialogFrame({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.child,
  });
  final Widget? title, content, child;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 456),
    child: DetentSurface(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DetentRadius.panel),
        side: BorderSide(color: DetentTheme.of(context).controlBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child:
            child ??
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null) ...[
                  DefaultTextStyle.merge(
                    style: DetentTheme.of(context).textTheme.section,
                    child: title!,
                  ),
                  const SizedBox(height: 16),
                ],
                ?content,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ],
              ],
            ),
      ),
    ),
  );
}

/// Grows [child] open and fades it in when [visible] turns true, and
/// shrinks and fades it out when it turns false, over
/// `DetentDuration.selection`, so content below slides instead of jumping.
///
/// While hiding, the last non-null [child] stays on screen but takes no
/// pointers, focus, or semantics. Wrap things that come and go in place,
/// such as an error under a field or a [DetentInlineAlert]:
///
/// ```dart
/// DetentReveal(
///   visible: error != null,
///   child: error == null ? null : DetentInlineAlert(title: error),
/// )
/// ```
class DetentReveal extends StatefulWidget {
  const DetentReveal({
    super.key,
    required this.visible,
    this.child,
    this.appear = false,
    this.onHidden,
  });
  final bool visible;
  final Widget? child;

  /// Grows open on first build too, instead of starting open.
  final bool appear;

  /// Called once the content has finished hiding.
  final VoidCallback? onHidden;
  @override
  State<DetentReveal> createState() => _DetentRevealState();
}

class _DetentRevealState extends State<DetentReveal>
    with SingleTickerProviderStateMixin {
  late final presence = AnimationController(
    vsync: this,
    value: widget.visible && !widget.appear ? 1 : 0,
  )..addStatusListener(_status);
  late final shown = CurvedAnimation(
    parent: presence,
    curve: DetentEasing.standard,
    reverseCurve: DetentEasing.exit.flipped,
  );
  Widget? last;

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.dismissed && !widget.visible) {
      setState(() {});
      // With reduced motion this can fire while building; tell the parent
      // once the frame is done.
      _notifyHidden();
    }
  }

  @override
  void initState() {
    super.initState();
    last = widget.child;
    // Built already hidden (e.g. scrolled into view mid-collapse): there
    // is nothing to animate, so it is hidden now.
    if (!widget.visible) _notifyHidden();
  }

  void _notifyHidden() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && !widget.visible) widget.onHidden?.call();
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    presence.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.selection);
    if (widget.visible && presence.isDismissed) presence.forward();
  }

  @override
  void didUpdateWidget(DetentReveal old) {
    super.didUpdateWidget(old);
    if (widget.child != null) last = widget.child;
    if (widget.visible != old.visible) {
      widget.visible ? presence.forward() : presence.reverse();
    }
  }

  @override
  void dispose() {
    shown.dispose();
    presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = last;
    if (content == null || (!widget.visible && presence.isDismissed)) {
      return const SizedBox.shrink();
    }
    final hiding = !widget.visible;
    return SizeTransition(
      sizeFactor: shown,
      alignment: Alignment.topCenter,
      child: FadeTransition(
        opacity: shown,
        child: IgnorePointer(
          ignoring: hiding,
          child: ExcludeFocus(
            excluding: hiding,
            child: ExcludeSemantics(excluding: hiding, child: content),
          ),
        ),
      ),
    );
  }
}
