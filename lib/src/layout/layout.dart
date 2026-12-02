import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../foundation/primitives.dart';
import '../perforation/perforation.dart';
import 'dimension_line.dart';

import 'package:flutter/services.dart';

import 'package:forui_lucide/forui_lucide.dart';

/// The window's layout: toolbar, navigation, workspace, inspector and status
/// bar.
///
/// No region is filled (DESIGN_SYSTEM.md §5.11): every region sits on
/// `bg.canvas`, and each is separated from the workspace by one 1px
/// `border.subtle` rule on the side that faces it. The navigation gets its
/// rule here, so content placed in [navigation] or [inspector] should not
/// draw its own edge.
class DetentAppShell extends StatelessWidget {
  const DetentAppShell({
    super.key,
    required this.body,
    this.menu,
    this.navigation,
    this.inspector,
    this.statusBar,
    this.toolbar,
  });
  final Widget body;
  final Widget? menu, navigation, inspector, statusBar, toolbar;
  @override
  Widget build(BuildContext context) => DetentBox(
    backgroundColor: DetentTheme.of(context).canvas,
    body: SafeArea(
      child: Column(
        children: [
          ?menu,
          ?toolbar,
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (navigation != null)
                    _RegionEdge(
                      end: true,
                      child: SizedBox(
                        width: c.maxWidth < 800 ? 200 : 240,
                        child: navigation,
                      ),
                    ),
                  Expanded(child: body),
                  if (inspector != null && c.maxWidth >= 1100)
                    _RegionEdge(
                      end: false,
                      child: SizedBox(width: 288, child: inspector),
                    ),
                  if (inspector != null && c.maxWidth < 1100)
                    _RegionEdge(
                      end: false,
                      child: SizedBox(
                        width: 40,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: DetentIconAction(
                            tooltip: '補助パネルを開く',
                            icon: const Icon(
                              FLucideIcons.slidersHorizontal,
                              size: 16,
                            ),
                            onPressed: () => showDetentDialog<void>(
                              context: context,
                              builder: (_) =>
                                  SizedBox(height: 440, child: inspector),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          ?statusBar,
        ],
      ),
    ),
  );
}

/// Draws a 1px `border.subtle` rule on one side of a window region: the
/// trailing side ([end]) for the navigation, the leading side for the
/// inspector (DESIGN_SYSTEM.md §5.11).
class _RegionEdge extends StatelessWidget {
  const _RegionEdge({required this.end, required this.child});
  final bool end;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: DetentTheme.of(context).border);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: end
            ? BorderDirectional(end: side)
            : BorderDirectional(start: side),
      ),
      child: child,
    );
  }
}

/// The basic container: no fill, an 8px corner and a 1px `border.subtle`
/// outline (DESIGN_SYSTEM.md §5.11).
///
/// It groups content in the flow of a page and shows whatever is behind it,
/// so it reads the same on every background. It does not react to the
/// pointer; use [DetentTile] or a button for something to press. Do not nest
/// frames: split the inside with [DetentDivider] instead. Window regions,
/// floating plates, displays and status messages have their own surfaces.
class DetentFrame extends StatelessWidget {
  const DetentFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(DetentRadius.frame),
      border: Border.all(color: DetentTheme.of(context).border),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// A [DetentFrame] with an optional [header] and [footer], each separated
/// from the content by a [DetentDivider].
class DetentPanel extends StatelessWidget {
  const DetentPanel({
    super.key,
    required this.child,
    this.header,
    this.footer,
    @Deprecated(
      'Panels are no longer filled (DESIGN_SYSTEM.md §5.11), so inset has '
      'no effect. Remove the argument.',
    )
    this.inset = false,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final Widget? header, footer;
  @Deprecated(
    'Panels are no longer filled (DESIGN_SYSTEM.md §5.11), so inset has '
    'no effect.',
  )
  final bool inset;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => DetentFrame(
    padding: padding,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[header!, const DetentDivider()],
        child,
        if (footer != null) ...[const DetentDivider(), footer!],
      ],
    ),
  );
}

class DetentToolbar extends StatelessWidget {
  const DetentToolbar({
    super.key,
    required this.children,
    this.overflow = const [],
  });
  final List<Widget> children, overflow;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(8),
    // A window region: unfilled, ruled on the side facing the workspace
    // (DESIGN_SYSTEM.md §5.11).
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: DetentTheme.of(context).border)),
    ),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...children,
        if (overflow.isNotEmpty)
          DetentPopupAnchor(
            menuChildren: overflow,
            builder: (context, c, _) => DetentIconAction(
              tooltip: 'その他の操作',
              icon: const Icon(FLucideIcons.ellipsis, size: 16),
              onPressed: () => c.isOpen ? c.close() : c.open(),
            ),
          ),
      ],
    ),
  );
}

/// Two panels side by side with a boundary that can be dragged, or focused
/// and moved with ← → Home End, to change the leading panel's width.
///
/// While the width is being changed, a [DetentDimensionLine] spans the
/// leading panel and shows its width (DESIGN_SYSTEM.md §5.17). It appears
/// when the drag starts or a key moves the boundary, and fades out
/// [DetentDimensionLine.hold] after the pointer lifts or the last key press.
class DetentSplitView extends StatefulWidget {
  const DetentSplitView({
    super.key,
    required this.leading,
    required this.trailing,
    this.initialExtent = 240,
    this.minLeading = 160,
    this.minTrailing = 240,
    this.onExtentChanged,
    this.collapsed = false,
    this.onCollapsedChanged,
    this.extentLabel,
    this.showDimension = true,
  });
  final Widget leading, trailing;
  final double initialExtent, minLeading, minTrailing;
  final ValueChanged<double>? onExtentChanged;
  final bool collapsed;
  final ValueChanged<bool>? onCollapsedChanged;

  /// Turns the leading panel's width into text, for the dimension line and
  /// the boundary's semantic value alike. Defaults to the rounded number of
  /// logical pixels; pass one when pixels mean nothing to the user (for
  /// example a column count or a percentage).
  final String Function(double extent)? extentLabel;

  /// Whether the dimension line appears while the width changes. Turn it
  /// off when the panel already shows its own size.
  final bool showDimension;
  @override
  State<DetentSplitView> createState() => _DetentSplitViewState();
}

class _DetentSplitViewState extends State<DetentSplitView> {
  late double extent = widget.initialExtent;
  bool focused = false, hovered = false, dragging = false;

  /// Whether the dimension line is shown (it may still be fading out after
  /// this turns false).
  bool measuring = false;
  Timer? _hold;

  /// Handle width: the P1 grip plus 2px on each side for the focus edge.
  static final double _handle = DetentGrip.thickness + 4;
  void resize(double v, double max) {
    setState(() => extent = v.clamp(widget.minLeading, max));
    widget.onExtentChanged?.call(extent);
    if (!dragging) _measure();
  }

  String _label(double v) => widget.extentLabel?.call(v) ?? '${v.round()}';

  /// Shows the dimension line. Unless the boundary is held, it goes again
  /// [DetentDimensionLine.hold] later; each further change restarts that.
  void _measure() {
    _hold?.cancel();
    if (!widget.showDimension) return;
    if (!measuring) setState(() => measuring = true);
    if (!dragging) _hold = Timer(DetentDimensionLine.hold, _settle);
  }

  void _settle() {
    _hold?.cancel();
    if (mounted && measuring) setState(() => measuring = false);
  }

  void _startDrag() {
    setState(() => dragging = true);
    _measure();
  }

  void _endDrag() {
    setState(() => dragging = false);
    _measure();
  }

  @override
  void didUpdateWidget(DetentSplitView old) {
    super.didUpdateWidget(old);
    if (!widget.showDimension || widget.collapsed) _settle();
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (!c.hasBoundedWidth) {
        return Row(
          children: [
            SizedBox(width: extent, child: widget.leading),
            widget.trailing,
          ],
        );
      }
      final max = (c.maxWidth - widget.minTrailing - _handle).clamp(
        0.0,
        double.infinity,
      );
      if (max < widget.minLeading) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: widget.minLeading + widget.minTrailing + _handle,
            height: c.hasBoundedHeight ? c.maxHeight : null,
            child: Row(
              children: [
                SizedBox(width: widget.minLeading, child: widget.leading),
                SizedBox(width: _handle),
                SizedBox(width: widget.minTrailing, child: widget.trailing),
              ],
            ),
          ),
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Collapsing slides the panel shut over `selection`; its content
          // keeps its width and is clipped, so text never rewraps midway.
          // Dragging leaves the factor at 1, so the width follows the
          // pointer directly.
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.collapsed ? 0 : 1),
            duration: DetentTheme.of(context)
                .motionDuration(context, DetentDuration.selection),
            curve: DetentEasing.standard,
            child: ExcludeFocus(
              excluding: widget.collapsed,
              child: widget.leading,
            ),
            builder: (context, open, leading) {
              if (open == 0) return const SizedBox.shrink();
              final width = extent.clamp(widget.minLeading, max);
              return Stack(
                children: [
                  ClipRect(
                    child: SizedBox(
                      width: width * open,
                      child: OverflowBox(
                        alignment: AlignmentDirectional.centerEnd,
                        minWidth: width,
                        maxWidth: width,
                        child: leading,
                      ),
                    ),
                  ),
                  // The dimension line (DESIGN_SYSTEM.md §5.17) lies over
                  // the panel's content; it ignores the pointer and is left
                  // out of semantics, since the boundary below reads the
                  // same value.
                  Positioned.fill(
                    child: _DimensionOverlay(
                      visible: measuring && !widget.collapsed,
                      builder: () => DetentDimensionLine(
                        label: _label(width),
                        limit: width <= widget.minLeading
                            ? DetentDimensionLimit.min
                            : width >= max
                            ? DetentDimensionLimit.max
                            : DetentDimensionLimit.none,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Semantics(
            label: 'パネルの幅',
            value: _label(extent.clamp(widget.minLeading, max)),
            increasedValue: _label((extent + 16).clamp(widget.minLeading, max)),
            decreasedValue: _label((extent - 16).clamp(widget.minLeading, max)),
            onIncrease: () => resize(extent + 16, max),
            onDecrease: () => resize(extent - 16, max),
            child: Focus(
              onFocusChange: (v) => setState(() => focused = v),
              onKeyEvent: (_, e) {
                if (e is KeyUpEvent) return KeyEventResult.ignored;
                if (e.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  resize(extent - 16, max);
                  return KeyEventResult.handled;
                }
                if (e.logicalKey == LogicalKeyboardKey.arrowRight) {
                  resize(extent + 16, max);
                  return KeyEventResult.handled;
                }
                if (e.logicalKey == LogicalKeyboardKey.home) {
                  resize(widget.minLeading, max);
                  return KeyEventResult.handled;
                }
                if (e.logicalKey == LogicalKeyboardKey.end) {
                  resize(max, max);
                  return KeyEventResult.handled;
                }
                if (e.logicalKey == LogicalKeyboardKey.enter &&
                    widget.onCollapsedChanged != null) {
                  widget.onCollapsedChanged!(!widget.collapsed);
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                onEnter: (_) => setState(() => hovered = true),
                onExit: (_) => setState(() => hovered = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: widget.collapsed
                      ? null
                      : (_) => _startDrag(),
                  onHorizontalDragEnd: (_) => _endDrag(),
                  onHorizontalDragCancel: _endDrag,
                  onHorizontalDragUpdate: widget.collapsed
                      ? null
                      : (e) => resize(extent + e.delta.dx, max),
                  onDoubleTap: widget.onCollapsedChanged == null
                      ? null
                      : () => widget.onCollapsedChanged!(!widget.collapsed),
                  // P1 Grip (DESIGN_SYSTEM.md §5.8): the holes fill while
                  // the boundary is hovered, dragged or focused; focus also
                  // draws 2px edges in the focus colour. The strip is unfilled,
                  // like every window region (DESIGN_SYSTEM.md §5.11).
                  child: Container(
                    width: _handle,
                    decoration: BoxDecoration(
                      border: Border.symmetric(
                        vertical: BorderSide(
                          color: focused
                              ? DetentTheme.of(context).focus
                              : DetentTheme.of(context).border,
                          width: focused ? 2 : 1,
                        ),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: DetentGrip(
                      active: hovered || dragging || focused,
                      enabled: !widget.collapsed,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: widget.trailing),
        ],
      );
    },
  );
}

/// Fades the dimension line in and out over `hover` (at once under reduced
/// motion), and drops it from the tree once it has faded out.
class _DimensionOverlay extends StatefulWidget {
  const _DimensionOverlay({required this.visible, required this.builder});
  final bool visible;
  final Widget Function() builder;
  @override
  State<_DimensionOverlay> createState() => _DimensionOverlayState();
}

class _DimensionOverlayState extends State<_DimensionOverlay> {
  late bool built = widget.visible;

  @override
  void didUpdateWidget(_DimensionOverlay old) {
    super.didUpdateWidget(old);
    if (widget.visible) built = true;
  }

  @override
  Widget build(BuildContext context) {
    final duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.hover);
    if (!widget.visible && duration == Duration.zero) built = false;
    // Kept in the tree while hidden so the next appearance fades in from 0.
    return AnimatedOpacity(
      opacity: widget.visible ? 1 : 0,
      duration: duration,
      curve: DetentEasing.standard,
      onEnd: () {
        // Under reduced motion the line was already dropped in build, and
        // this runs inside that build; only a finished fade drops it here.
        if (!widget.visible && built && mounted) {
          setState(() => built = false);
        }
      },
      child: built ? Center(child: widget.builder()) : null,
    );
  }
}

class DetentStatusBar extends StatelessWidget {
  const DetentStatusBar({
    super.key,
    required this.children,
    this.showMark = true,
  });
  final List<Widget> children;

  /// Shows the P3 chassis mark at the right end (DESIGN_SYSTEM.md §5.8).
  /// Keep it on for the window's status bar; turn it off only for a second
  /// status bar in the same window, so each window has exactly one mark.
  final bool showMark;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    // A window region: unfilled, ruled on the side facing the workspace
    // (DESIGN_SYSTEM.md §5.11).
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: DetentTheme.of(context).border)),
    ),
    child: DefaultTextStyle.merge(
      style: DetentTheme.of(context).textTheme.caption,
      child: showMark
          ? _MarkedBar(
              content: Row(children: children),
              mark: const DetentChassisMark(),
            )
          : Row(children: children),
    ),
  );
}

/// Lays out the status bar content and keeps the chassis mark at the right
/// end. The content always wins: when its natural width (Spacers count as
/// zero) leaves no room for the mark — a narrow bar or large text — the mark
/// is not shown, so text is never pushed out.
class _MarkedBar extends MultiChildRenderObjectWidget {
  _MarkedBar({required Widget content, required Widget mark})
    : super(children: [content, mark]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMarkedBar();
}

class _MarkedBarParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderMarkedBar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MarkedBarParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MarkedBarParentData> {
  static const _gap = 16.0;
  bool _showMark = true;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MarkedBarParentData) {
      child.parentData = _MarkedBarParentData();
    }
  }

  RenderBox get _content => firstChild!;
  RenderBox get _mark => lastChild!;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _content.getMinIntrinsicWidth(height);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      _content.getMaxIntrinsicWidth(height) +
      _gap +
      _mark.getMaxIntrinsicWidth(height);
  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    _content.getMinIntrinsicHeight(width),
    _mark.getMinIntrinsicHeight(width),
  );
  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _content.getMaxIntrinsicHeight(width),
    _mark.getMaxIntrinsicHeight(width),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final layout = _plan(constraints, dry: true);
    return layout.size;
  }

  ({Size size, double contentWidth, Size mark}) _plan(
    BoxConstraints constraints, {
    required bool dry,
  }) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _content.getMaxIntrinsicWidth(double.infinity);
    final mark = dry
        ? _mark.getDryLayout(const BoxConstraints())
        : (_mark..layout(const BoxConstraints(), parentUsesSize: true)).size;
    final natural = _content.getMaxIntrinsicWidth(double.infinity);
    final show = width - natural >= mark.width + _gap;
    final contentWidth = show ? width - mark.width - _gap : width;
    final childConstraints = BoxConstraints.tightFor(width: contentWidth)
        .enforce(constraints.loosen());
    final content = dry
        ? _content.getDryLayout(childConstraints)
        : (_content..layout(childConstraints, parentUsesSize: true)).size;
    if (!dry) _showMark = show;
    final height = math.max(content.height, show ? mark.height : 0.0);
    return (
      size: constraints.constrain(Size(width, height)),
      contentWidth: contentWidth,
      mark: mark,
    );
  }

  @override
  void performLayout() {
    final layout = _plan(constraints, dry: false);
    size = layout.size;
    (_content.parentData! as _MarkedBarParentData).offset = Offset(
      0,
      (size.height - _content.size.height) / 2,
    );
    (_mark.parentData! as _MarkedBarParentData).offset = Offset(
      size.width - layout.mark.width,
      (size.height - layout.mark.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.paintChild(
      _content,
      (_content.parentData! as _MarkedBarParentData).offset + offset,
    );
    if (_showMark) {
      context.paintChild(
        _mark,
        (_mark.parentData! as _MarkedBarParentData).offset + offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final data = _content.parentData! as _MarkedBarParentData;
    return result.addWithPaintOffset(
      offset: data.offset,
      position: position,
      hitTest: (result, transformed) =>
          _content.hitTest(result, position: transformed),
    );
  }
}

class DetentScrollArea extends StatefulWidget {
  const DetentScrollArea({
    super.key,
    required this.child,
    this.controller,
    this.alwaysVisible = false,
    this.axis = Axis.vertical,
  });
  final Widget child;
  final ScrollController? controller;
  final bool alwaysVisible;
  final Axis axis;
  @override
  State<DetentScrollArea> createState() => _DetentScrollAreaState();
}

class _DetentScrollAreaState extends State<DetentScrollArea> {
  final own = ScrollController();
  @override
  void dispose() {
    own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller ?? own;
    return RawScrollbar(
      controller: c,
      thumbVisibility: widget.alwaysVisible,
      interactive: true,
      child: SingleChildScrollView(
        controller: c,
        scrollDirection: widget.axis,
        child: widget.child,
      ),
    );
  }
}
