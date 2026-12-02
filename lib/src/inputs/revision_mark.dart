import 'package:flutter/widgets.dart';

import '../foundation/primitives.dart' show DetentHint, DetentInk;
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// The order in which the fields of a form were changed, for numbering
/// [DetentRevisionMark]s (DESIGN_SYSTEM.md §5.19).
///
/// It holds keys only, never values: the app compares each field with its
/// saved value and reports the result with [note]. A field changed for the
/// first time takes the next number; a field put back by hand drops out and
/// the later numbers close up. [clear] after saving.
///
/// ```dart
/// final revisions = DetentRevisions<String>();
/// setState(() {
///   name = v;
///   revisions.note('name', changed: v != saved.name);
/// });
/// DetentRevisionMark(revision: revisions.numberOf('name'), ...);
/// ```
class DetentRevisions<K> {
  DetentRevisions();

  final _order = <K>[];

  /// Records whether the field [key] now differs from its saved value.
  /// Calling it again with the same answer changes nothing.
  void note(K key, {required bool changed}) {
    if (!changed) {
      _order.remove(key);
    } else if (!_order.contains(key)) {
      _order.add(key);
    }
  }

  /// The field's revision number, counted from 1 in the order the fields
  /// were changed, or null while it matches the saved value.
  int? numberOf(K key) {
    final i = _order.indexOf(key);
    return i < 0 ? null : i + 1;
  }

  /// The changed fields, first changed first.
  List<K> get keys => List.unmodifiable(_order);

  /// How many fields differ from the saved values.
  int get length => _order.length;
  bool get isEmpty => _order.isEmpty;
  bool get isNotEmpty => _order.isNotEmpty;

  /// Forgets every revision, as after saving or reverting everything.
  void clear() => _order.clear();
}

/// A field with a revision mark in the margin on its left, like the
/// numbered triangles on a revised drawing (DESIGN_SYSTEM.md §5.19).
///
/// While [revision] is set, an outlined triangle holding the number sits in
/// a 34px column to the left of [child], level with its top (the label of a
/// [DetentFormField]). The column is kept while there is no mark, so the
/// field never moves. The mark fades and slides 4px in over Selection 160ms,
/// or switches at once with reduced motion. It is drawn in `text.primary`
/// only, so it never reads as an error or a warning colour.
///
/// Pressing the mark, or Enter / Space on it, calls [onRevert] and moves
/// focus to the first focusable control inside [child]. Screen readers hear
/// "<label> を元に戻す、改訂 n".
///
/// The app owns the values: it knows what was saved and what changed, and
/// passes only the number. [DetentRevisions] keeps the numbers in the order
/// the fields were changed. Use it only for settings that need saving
/// (§10.2), never on ones that apply at once such as a [DetentSwitch].
class DetentRevisionMark extends StatefulWidget {
  const DetentRevisionMark({
    super.key,
    required this.revision,
    required this.label,
    required this.child,
    this.onRevert,
  });

  /// The revision number from 1, or null while the field is unchanged.
  final int? revision;

  /// The field's name, for the screen reader and the hint.
  final String label;

  /// Puts the field back to its saved value. Without it the mark is shown
  /// but cannot be pressed.
  final VoidCallback? onRevert;

  final Widget child;

  @override
  State<DetentRevisionMark> createState() => _DetentRevisionMarkState();
}

class _DetentRevisionMarkState extends State<DetentRevisionMark>
    with SingleTickerProviderStateMixin {
  late final presence = AnimationController(
    vsync: this,
    value: widget.revision != null ? 1 : 0,
  )..addStatusListener(_status);
  late final shown = CurvedAnimation(
    parent: presence,
    curve: DetentEasing.standard,
    reverseCurve: DetentEasing.exit.flipped,
  );
  // The number to draw while the mark leaves.
  late int? last = widget.revision;
  final field = FocusNode(
    debugLabel: 'DetentRevisionMark field',
    canRequestFocus: false,
    skipTraversal: true,
  );

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.dismissed && mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    presence.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.selection);
  }

  @override
  void didUpdateWidget(DetentRevisionMark old) {
    super.didUpdateWidget(old);
    if (widget.revision != null) last = widget.revision;
    if ((widget.revision != null) != (old.revision != null)) {
      widget.revision != null ? presence.forward() : presence.reverse();
    }
  }

  @override
  void dispose() {
    shown.dispose();
    presence.dispose();
    field.dispose();
    super.dispose();
  }

  void _revert() {
    widget.onRevert?.call();
    // The mark goes away; the user carries on in the field.
    for (final node in field.traversalDescendants) {
      node.requestFocus();
      break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = last;
    final leaving = widget.revision == null;
    Widget mark = const SizedBox.shrink();
    if (number != null && !(leaving && presence.isDismissed)) {
      mark = AnimatedBuilder(
        animation: shown,
        builder: (context, child) {
          final dir = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
          return Opacity(
            opacity: shown.value.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(
                dir * DetentTokens.revision_slide * (1 - shown.value),
                0,
              ),
              child: child,
            ),
          );
        },
        // Leaving, the mark is gone for pointer, focus and semantics at
        // once (§9).
        child: IgnorePointer(
          ignoring: leaving,
          child: ExcludeFocus(
            excluding: leaving,
            child: ExcludeSemantics(
              excluding: leaving,
              child: _MarkButton(
                number: number,
                label: widget.label,
                onPressed: widget.onRevert == null ? null : _revert,
              ),
            ),
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: DetentTokens.revision_gutter,
          child: Align(alignment: AlignmentDirectional.topStart, child: mark),
        ),
        Expanded(
          child: Focus(focusNode: field, child: widget.child),
        ),
      ],
    );
  }
}

class _MarkButton extends StatelessWidget {
  const _MarkButton({
    required this.number,
    required this.label,
    required this.onPressed,
  });

  final int number;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$label を元に戻す、改訂 $number',
    child: DetentHint(
      message: '元に戻す',
      excludeFromSemantics: true,
      child: DetentInk(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ExcludeSemantics(child: _Triangle(number: number)),
        ),
      ),
    ),
  );
}

/// A 24×22 outline in `text.primary` with rounded corners and [number] in
/// tabular figures. Two digits widen it to 30px, still inside the margin.
class _Triangle extends StatelessWidget {
  const _Triangle({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final wide = number >= 10;
    return CustomPaint(
      painter: _TrianglePainter(t.ink),
      child: SizedBox(
        width: wide
            ? DetentTokens.revision_wideWidth
            : DetentTokens.revision_width,
        height: DetentTokens.revision_height,
        // The number sits low, where the triangle is wide enough for it.
        // It never grows with the text size: the triangle cannot, and the
        // number is read out in full by the semantics label.
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? 9 : 6,
            wide ? 10 : 9,
            wide ? 9 : 6,
            2,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$number',
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: t.textTheme.label.copyWith(
                color: t.ink,
                letterSpacing: 0,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const s = DetentTokens.revision_stroke / 2;
    const r = DetentTokens.revision_radius;
    final points = [
      Offset(size.width / 2, s),
      Offset(size.width - s, size.height - s),
      Offset(s, size.height - s),
    ];
    // Each corner is cut back by r along both sides and rounded through the
    // corner itself.
    Offset towards(Offset a, Offset b) => a + (b - a) / (b - a).distance * r;
    final path = Path();
    for (var i = 0; i < 3; i++) {
      final p = points[i];
      final prev = points[(i + 2) % 3];
      final next = points[(i + 1) % 3];
      final from = towards(p, prev);
      final to = towards(p, next);
      i == 0 ? path.moveTo(from.dx, from.dy) : path.lineTo(from.dx, from.dy);
      path.quadraticBezierTo(p.dx, p.dy, to.dx, to.dy);
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = DetentTokens.revision_stroke
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}
