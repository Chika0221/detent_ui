import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'tokens.g.dart';

export 'package:flutter/widgets.dart';

export 'theme.dart';
export 'tokens.g.dart';

class DetentSurface extends StatelessWidget {
  const DetentSurface({
    super.key,
    this.color,
    this.shape,
    this.borderRadius,
    this.elevation = 0,
    required this.child,
  });
  final Color? color;
  final ShapeBorder? shape;
  final BorderRadius? borderRadius;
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
      shadows: elevation == 0
          ? null
          : [
              BoxShadow(
                color: DetentColors.black.withValues(alpha: .15),
                blurRadius: elevation * 3,
                offset: Offset(0, elevation),
              ),
            ],
    ),
    child: child,
  );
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
        child: DecoratedBox(
          decoration: BoxDecoration(
            // Hover never hides the selection surface.
            color: hover && !widget.selected
                ? widget.hoverColor ?? DetentTheme.of(context).surface
                : widget.color,
            border: Border.all(
              color: focus
                  ? DetentTheme.of(context).focus
                  : DetentColors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(DetentRadius.control),
          ),
          child: widget.child,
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
  });
  final bool lit, enabled;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final ring = lit ? t.ink : t.controlBorder;
    return ExcludeSemantics(
      child: Opacity(
        opacity: enabled ? 1 : .5,
        child: AnimatedContainer(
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
      ),
    );
  }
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
  /// in a palette) filled with [selectedTileColor] or `bg.surface`.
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
        ? selectedTileColor ?? DetentTheme.of(context).surface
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
  bool get isOpen => _anchor?.portal.isShowing ?? false;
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

class _DetentPopupAnchorState extends State<DetentPopupAnchor> {
  final portal = OverlayPortalController();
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
    portal.show();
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
    if (portal.isShowing) {
      portal.hide();
      widget.onClose?.call();
    }
  }

  @override
  void dispose() {
    scroll?.removeListener(close);
    control._anchor = null;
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
                ),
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
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(widget.radius),
                            side: BorderSide(
                              color: widget.borderColor ?? t.controlBorder,
                            ),
                          ),
                          child: Padding(
                            padding: widget.padding,
                            child: IntrinsicWidth(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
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
  _PopupLayout(this.anchor, this.position, this.offset, this.direction);
  final Rect anchor;
  final Offset? position;
  final Offset offset;
  final TextDirection direction;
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
    if (y + child.height > size.height - 8) {
      y = anchor.top - child.height - offset.dy;
    }
    return Offset(
      (desiredX + offset.dx).clamp(
        8.0,
        math.max(8, size.width - child.width - 8),
      ),
      y.clamp(8.0, math.max(8, size.height - child.height - 8)),
    );
  }

  @override
  bool shouldRelayout(_PopupLayout old) =>
      old.anchor != anchor ||
      old.position != position ||
      old.offset != offset ||
      old.direction != direction;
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
    borderColor: DetentColors.transparent,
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
