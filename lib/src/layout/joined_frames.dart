/// C52 DetentJoinedFrames: frames in a row that read as one body
/// (DESIGN_SYSTEM.md §5.14).
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// How the joined outline is drawn.
enum DetentJoinedFramesVariant {
  /// Unfilled, 1px `border.subtle`: the same weight as [DetentFrame].
  outline,

  /// Filled with `bg.inset` under the same outline, for a group that must
  /// read as one recessed body on a busy canvas.
  inset,
}

/// Frames placed side by side, joined at each meeting edge by a bridge that
/// pinches in at both ends.
///
/// Every child becomes one cell with the frame's 8px corners. Between two
/// neighbours the outline does not break: it runs down the first cell's edge,
/// dips into a shallow notch over the gap and climbs the next cell's edge, so
/// the group reads as one body made of separate rooms.
///
/// Children are matched by [Key], so every child needs a key that is unique
/// among the children. When a child is added it buds out of the neighbour
/// before it (or after it, at the start of the row): it grows from a small
/// blob held by a thin bridge that thickens as the cell settles. A removed
/// child folds back into its neighbour the same way before it is dropped.
/// Leaving cells take no input, focus or semantics. Reduced motion shows
/// the final arrangement at once.
///
/// Like [DetentFrame] the cells cannot be touched, and the group is not
/// nested inside another frame.
class DetentJoinedFrames extends StatefulWidget {
  DetentJoinedFrames({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.gap = DetentTokens.primitive_space_s4,
    this.padding = const EdgeInsets.all(16),
    this.variant = DetentJoinedFramesVariant.outline,
    this.expand = true,
  }) : assert(gap > 0 && gap < double.infinity),
       assert(
         children.every((c) => c.key != null) &&
             children.map((c) => c.key).toSet().length == children.length,
         'Every DetentJoinedFrames child needs a unique key.',
       );

  /// One widget per cell, each with a unique [Key].
  final List<Widget> children;

  /// [Axis.horizontal] lays the cells out in a row, [Axis.vertical] in a
  /// column.
  final Axis direction;

  /// Space between two cells, spanned by the bridge. 4px by default, so the
  /// cells read as one body (DESIGN_SYSTEM.md §5.14).
  final double gap;

  /// Inner padding of every cell.
  final EdgeInsetsGeometry padding;

  final DetentJoinedFramesVariant variant;

  /// With a bounded main axis, share it equally between the cells. Otherwise
  /// (or with an unbounded main axis) each cell takes its child's size.
  final bool expand;

  @override
  State<DetentJoinedFrames> createState() => _DetentJoinedFramesState();
}

class _Entry {
  _Entry(this.key, this.child, this.controller)
    : presence = CurvedAnimation(
        parent: controller,
        curve: DetentEasing.standard,
        reverseCurve: DetentEasing.exit.flipped,
      );

  final Key key;
  Widget child;
  final AnimationController controller;
  final CurvedAnimation presence;
  bool leaving = false;

  void dispose() {
    presence.dispose();
    controller.dispose();
  }
}

class _DetentJoinedFramesState extends State<DetentJoinedFrames>
    with TickerProviderStateMixin {
  late List<_Entry> _entries = [
    for (final child in widget.children) _create(child, 1),
  ];

  _Entry _create(Widget child, double value) =>
      _Entry(child.key!, child, AnimationController(vsync: this, value: value));

  Duration get _duration =>
      DetentTheme.of(context).motionDuration(context, DetentDuration.join);

  @override
  void didUpdateWidget(DetentJoinedFrames oldWidget) {
    super.didUpdateWidget(oldWidget);
    final byKey = {for (final e in _entries) e.key: e};
    final next = <_Entry>[];
    for (final child in widget.children) {
      final existing = byKey.remove(child.key);
      if (existing != null) {
        existing.child = child;
        if (existing.leaving) {
          existing.leaving = false;
          existing.controller
            ..duration = _duration
            ..forward();
        }
        next.add(existing);
      } else {
        next.add(
          _create(child, 0)
            ..controller.duration = _duration
            ..controller.forward(),
        );
      }
    }
    // Keep leaving cells where they were: after the nearest earlier cell
    // that is still present.
    for (var i = 0; i < _entries.length; i++) {
      final e = _entries[i];
      if (!byKey.containsKey(e.key)) continue;
      var at = 0;
      for (var j = i - 1; j >= 0; j--) {
        final index = next.indexOf(_entries[j]);
        if (index >= 0) {
          at = index + 1;
          break;
        }
      }
      next.insert(at, e);
      if (!e.leaving) {
        e.leaving = true;
        e.controller
          ..duration = _duration
          ..reverse().whenCompleteOrCancel(() => _drop(e));
      }
    }
    _entries = next;
  }

  void _drop(_Entry e) {
    if (!mounted || !e.leaving || e.controller.value > 0) return;
    setState(() => _entries.remove(e));
    e.dispose();
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = DetentTheme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([for (final e in _entries) e.presence]),
      builder: (context, _) => _JoinedFramesLayout(
        direction: widget.direction,
        gap: widget.gap,
        radius: DetentRadius.frame,
        expand: widget.expand,
        stroke: theme.border,
        fill: widget.variant == DetentJoinedFramesVariant.inset
            ? theme.inset
            : null,
        children: [
          for (final e in _entries)
            _Slot(
              key: ValueKey<Key>(e.key),
              presence: e.presence.value.clamp(0.0, 1.0),
              child: _guard(
                e.leaving,
                Padding(padding: widget.padding, child: e.child),
              ),
            ),
        ],
      ),
    );
  }

  /// Leaving cells are already gone as far as input is concerned.
  Widget _guard(bool leaving, Widget child) => IgnorePointer(
    ignoring: leaving,
    child: ExcludeFocus(
      excluding: leaving,
      child: ExcludeSemantics(excluding: leaving, child: child),
    ),
  );
}

class _SlotParentData extends ContainerBoxParentData<RenderBox> {
  double presence = 1;

  /// The cell's outline as drawn this frame, in the layout's coordinates.
  Rect cell = Rect.zero;
}

class _Slot extends ParentDataWidget<_SlotParentData> {
  const _Slot({super.key, required this.presence, required super.child});
  final double presence;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _SlotParentData;
    if (data.presence != presence) {
      data.presence = presence;
      renderObject.parent?.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _JoinedFramesLayout;
}

class _JoinedFramesLayout extends MultiChildRenderObjectWidget {
  const _JoinedFramesLayout({
    required this.direction,
    required this.gap,
    required this.radius,
    required this.expand,
    required this.stroke,
    required this.fill,
    super.children,
  });

  final Axis direction;
  final double gap, radius;
  final bool expand;
  final Color stroke;
  final Color? fill;

  @override
  RenderJoinedFrames createRenderObject(BuildContext context) =>
      RenderJoinedFrames(
        direction: direction,
        gap: gap,
        radius: radius,
        expand: expand,
        stroke: stroke,
        fill: fill,
      );

  @override
  void updateRenderObject(BuildContext context, RenderJoinedFrames r) => r
    ..direction = direction
    ..gap = gap
    ..radius = radius
    ..expand = expand
    ..stroke = stroke
    ..fill = fill;
}

/// Lays out and paints [DetentJoinedFrames]. Exposed for tests through
/// [RenderJoinedFrames.cells] and [RenderJoinedFrames.outline].
class RenderJoinedFrames extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData> {
  RenderJoinedFrames({
    required this._direction,
    required this._gap,
    required this._radius,
    required this._expand,
    required this._stroke,
    this._fill,
  });

  Axis _direction;
  set direction(Axis v) {
    if (v == _direction) return;
    _direction = v;
    markNeedsLayout();
  }

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  double _radius;
  set radius(double v) {
    if (v == _radius) return;
    _radius = v;
    markNeedsLayout();
  }

  bool _expand;
  set expand(bool v) {
    if (v == _expand) return;
    _expand = v;
    markNeedsLayout();
  }

  Color _stroke;
  set stroke(Color v) {
    if (v == _stroke) return;
    _stroke = v;
    markNeedsPaint();
  }

  Color? _fill;
  set fill(Color? v) {
    if (v == _fill) return;
    _fill = v;
    markNeedsPaint();
  }

  bool get _vertical => _direction == Axis.vertical;

  /// The outline of every cell as drawn this frame, in order.
  List<Rect> get cells => [
    for (final c in _children) (c.parentData! as _SlotParentData).cell,
  ];

  /// The joined outline (cells and bridges) as drawn this frame.
  Path get outline => _outline ?? Path();
  Path? _outline;

  List<RenderBox> get _children {
    final list = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      list.add(child);
      child = childAfter(child);
    }
    return list;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotParentData) {
      child.parentData = _SlotParentData();
    }
  }

  /// The gap part of a cell's slot opens in the first quarter of its
  /// arrival, so a budding cell is held at bridge distance almost at once.
  static double _gapShare(double p) => (p * 4).clamp(0.0, 1.0);

  BoxConstraints _cellConstraints(double? main, double? cross) {
    final maxMain = _vertical ? constraints.maxHeight : constraints.maxWidth;
    final maxCross = _vertical ? constraints.maxWidth : constraints.maxHeight;
    final (minM, maxM) = (main ?? 0, main ?? maxMain);
    final (minC, maxC) = (cross ?? 0, cross ?? maxCross);
    return _vertical
        ? BoxConstraints(
            minWidth: minC,
            maxWidth: maxC,
            minHeight: minM,
            maxHeight: maxM,
          )
        : BoxConstraints(
            minWidth: minM,
            maxWidth: maxM,
            minHeight: minC,
            maxHeight: maxC,
          );
  }

  double _main(Size s) => _vertical ? s.height : s.width;
  double _crossOf(Size s) => _vertical ? s.width : s.height;

  @override
  void performLayout() {
    final kids = _children;
    final data = [for (final c in kids) c.parentData! as _SlotParentData];
    final maxMain = _vertical ? constraints.maxHeight : constraints.maxWidth;
    final shared = _expand && maxMain.isFinite;
    double? unit;
    if (shared && kids.isNotEmpty) {
      final sumP = data.fold<double>(0, (a, d) => a + d.presence);
      final sumG = data.fold<double>(0, (a, d) => a + _gapShare(d.presence));
      unit = math.max(
        0,
        (maxMain - _gap * math.max(0, sumG - 1)) / math.max(1, sumP),
      );
    }
    // Measure, then give every cell the tallest cross size so the outlines
    // line up.
    var cross = 0.0;
    for (final c in kids) {
      c.layout(_cellConstraints(unit, null), parentUsesSize: true);
      cross = math.max(cross, _crossOf(c.size));
    }
    final crossC = _vertical
        ? (constraints.minWidth, constraints.maxWidth)
        : (constraints.minHeight, constraints.maxHeight);
    cross = cross.clamp(crossC.$1, crossC.$2);
    final mains = <double>[];
    for (final c in kids) {
      c.layout(_cellConstraints(unit, cross), parentUsesSize: true);
      mains.add(_main(c.size));
    }

    // Rest positions of each slot along the main axis.
    final starts = <double>[];
    var cursor = 0.0;
    for (var i = 0; i < kids.length; i++) {
      starts.add(cursor);
      cursor +=
          mains[i] * data[i].presence + _gap * _gapShare(data[i].presence);
    }
    final extent = math.max(0.0, cursor - _gap);
    final mainSize = shared ? maxMain : extent;

    for (var i = 0; i < kids.length; i++) {
      final p = data[i].presence, m = mains[i];
      final hasPrev = i > 0, hasNext = i < kids.length - 1;
      final w = m * p;
      final double begin;
      if (p >= 1) {
        begin = starts[i];
      } else if (hasPrev && hasNext) {
        // Centred between the neighbours, so both bridges open together.
        final prevEnd = starts[i] - _gap * _gapShare(data[i - 1].presence);
        final nextStart = starts[i + 1];
        begin = prevEnd + (nextStart - prevEnd - w) / 2;
      } else if (hasPrev) {
        // Buds out of the cell before it.
        begin = starts[i];
      } else if (hasNext) {
        // At the start of the row, buds out of the cell after it.
        begin = starts[i + 1] - _gap * _gapShare(p) - w;
      } else {
        // Alone: grows from the middle of where it will sit.
        begin = (mainSize - w) / 2;
      }
      final h = cross * lerpDouble(0.5, 1, p)!;
      final crossBegin = (cross - h) / 2;
      data[i].cell = _vertical
          ? Rect.fromLTWH(crossBegin, begin, h, w)
          : Rect.fromLTWH(begin, crossBegin, w, h);
      data[i].offset = _vertical ? Offset(0, begin) : Offset(begin, 0);
    }
    size = constraints.constrain(
      _vertical ? Size(cross, mainSize) : Size(mainSize, cross),
    );
    _outline = null;
  }

  RRect _rrect(Rect r) =>
      RRect.fromRectAndRadius(r, Radius.circular(_cornerOf(r)));

  double _cornerOf(Rect r) =>
      math.min(_radius, math.min(r.width, r.height) / 2);

  Path _buildOutline(Offset offset) {
    final kids = _children;
    Path? acc;
    final rects = <Rect>[];
    final presences = <double>[];
    for (final c in kids) {
      final d = c.parentData! as _SlotParentData;
      // The stroke sits inside the cell, like Border.all on DetentFrame.
      final r = d.cell.shift(offset).deflate(0.5);
      rects.add(r);
      presences.add(d.presence);
      if (r.width <= 0 || r.height <= 0) continue;
      final cell = Path()..addRRect(_rrect(r));
      acc = acc == null ? cell : Path.combine(PathOperation.union, acc, cell);
    }
    if (acc == null) return Path();
    final restHalf = (_crossOf(size) - 1) / 2 - _radius;
    for (var i = 0; i + 1 < rects.length; i++) {
      final bridge = _bridge(
        rects[i],
        rects[i + 1],
        math.min(presences[i], presences[i + 1]),
        restHalf,
      );
      if (bridge != null) {
        acc = Path.combine(PathOperation.union, acc!, bridge);
      }
    }
    return acc!;
  }

  /// The bridge across the gap between [a] and [b] (in main-axis order).
  ///
  /// Each side attaches along the straight part of the cell's edge, below the
  /// corner. The two long sides are cubics that leave both edges at a right
  /// angle and sag towards the middle, which makes the notch over the gap.
  /// [fusion] (0–1) widens the attachment from a thin strand to the full edge.
  Path? _bridge(Rect a, Rect b, double fusion, double restHalf) {
    // Work in (main, cross) coordinates; map to x/y at the end.
    double m0(Rect r) => _vertical ? r.top : r.left;
    double m1(Rect r) => _vertical ? r.bottom : r.right;
    double c(Rect r) => _vertical ? r.center.dx : r.center.dy;
    double half(Rect r) => (_vertical ? r.width : r.height) / 2;
    final x1 = m1(a), x2 = m0(b);
    if (x2 - x1 < 0.5 || restHalf <= 0.5) return null;
    final straightA = half(a) - _cornerOf(a);
    final straightB = half(b) - _cornerOf(b);
    final sA = math.min(fusion * restHalf, straightA);
    final sB = math.min(fusion * restHalf, straightB);
    if (sA < 0.5 || sB < 0.5) return null;
    final centre = (c(a) + c(b)) / 2;
    // A full bridge sags by about half the gap at its middle; a thin one
    // keeps at least half its own width there.
    // A narrow gap still gets a notch deep enough to read (at least 3px).
    final sag = 4 / 3 * math.max((x2 - x1) / 2, 3);
    final kA = math.min(sag, sA), kB = math.min(sag, sB);
    // Overlap each cell slightly so the union leaves no seam.
    final eA = math.min(1.0, (m1(a) - m0(a)) / 2);
    final eB = math.min(1.0, (m1(b) - m0(b)) / 2);
    Offset pt(double main, double cross) =>
        _vertical ? Offset(cross, main) : Offset(main, cross);
    final path = Path();
    void move(double m, double x) => path.moveTo(pt(m, x).dx, pt(m, x).dy);
    void line(double m, double x) => path.lineTo(pt(m, x).dx, pt(m, x).dy);
    void cubic(double m1, double c1, double m2, double c2, double m, double x) {
      final p1 = pt(m1, c1), p2 = pt(m2, c2), p = pt(m, x);
      path.cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, p.dx, p.dy);
    }

    move(x1 - eA, centre - sA);
    line(x1, centre - sA);
    cubic(x1, centre - sA + kA, x2, centre - sB + kB, x2, centre - sB);
    line(x2 + eB, centre - sB);
    line(x2 + eB, centre + sB);
    line(x2, centre + sB);
    cubic(x2, centre + sB - kB, x1, centre + sA - kA, x1, centre + sA);
    line(x1 - eA, centre + sA);
    path.close();
    return path;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shape = _outline ??= _buildOutline(Offset.zero);
    final placed = shape.shift(offset);
    final canvas = context.canvas;
    final fill = _fill;
    if (fill != null) canvas.drawPath(placed, Paint()..color = fill);
    canvas.drawPath(
      placed,
      Paint()
        ..color = _stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    var child = firstChild;
    while (child != null) {
      final d = child.parentData! as _SlotParentData;
      final p = d.presence;
      // Content shows only once the cell has nearly arrived.
      final opacity = ((p - 0.6) / 0.4).clamp(0.0, 1.0);
      if (p >= 1) {
        context.paintChild(child, offset + d.offset);
      } else if (opacity > 0) {
        final box = child;
        context.pushOpacity(offset, (opacity * 255).round(), (ctx, o) {
          ctx.pushClipRRect(
            needsCompositing,
            o,
            d.cell,
            _rrect(d.cell),
            (ctx, o) => ctx.paintChild(box, o + d.offset),
          );
        });
      }
      child = d.nextSibling;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  double _sumMain(double Function(RenderBox) f) {
    final kids = _children;
    if (kids.isEmpty) return 0;
    return kids.fold<double>(0, (a, c) => a + f(c)) + _gap * (kids.length - 1);
  }

  double _maxCross(double Function(RenderBox) f) =>
      _children.fold<double>(0, (a, c) => math.max(a, f(c)));

  @override
  double computeMinIntrinsicWidth(double height) => _vertical
      ? _maxCross((c) => c.getMinIntrinsicWidth(height))
      : _sumMain((c) => c.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) => _vertical
      ? _maxCross((c) => c.getMaxIntrinsicWidth(height))
      : _sumMain((c) => c.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => _vertical
      ? _sumMain((c) => c.getMinIntrinsicHeight(width))
      : _maxCross((c) => c.getMinIntrinsicHeight(double.infinity));

  @override
  double computeMaxIntrinsicHeight(double width) => _vertical
      ? _sumMain((c) => c.getMaxIntrinsicHeight(width))
      : _maxCross((c) => c.getMaxIntrinsicHeight(double.infinity));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    // Approximate: the settled arrangement.
    final kids = _children;
    final maxMain = _vertical ? constraints.maxHeight : constraints.maxWidth;
    final maxCross = _vertical ? constraints.maxWidth : constraints.maxHeight;
    var cross = 0.0, main = 0.0;
    for (final c in kids) {
      final s = c.getDryLayout(
        _vertical
            ? BoxConstraints(maxWidth: maxCross)
            : BoxConstraints(maxHeight: maxCross),
      );
      cross = math.max(cross, _crossOf(s));
      main += _main(s);
    }
    main += kids.isEmpty ? 0 : _gap * (kids.length - 1);
    if (_expand && maxMain.isFinite) main = maxMain;
    return constraints.constrain(
      _vertical ? Size(cross, main) : Size(main, cross),
    );
  }
}
