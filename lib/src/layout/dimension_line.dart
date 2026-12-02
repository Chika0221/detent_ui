import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// Whether a [DetentDimensionLine] stands at a limit of what it measures.
enum DetentDimensionLimit {
  /// Between the limits: the figure is drawn in `text.primary`.
  none,

  /// At the smallest extent: the figure reads 「最小 …」 in `status.warning`.
  min,

  /// At the largest extent: the figure reads 「最大 …」 in `status.warning`.
  max,
}

/// A drawing's dimension line: the extent of something being resized, shown
/// while it is being resized (DESIGN_SYSTEM.md §5.17).
///
/// A 1px `text.primary` line runs across the whole main axis with a short
/// perpendicular stroke (a terminal, not an arrow) at each end, and [label]
/// sits in the middle on a knockout in [ground]. At a [limit] the figure
/// turns `status.warning` and reads 「最小 …」 or 「最大 …」.
///
/// The line is drawing only: it ignores the pointer, so the content under
/// it keeps working, and it is excluded from semantics. The control that
/// changes the extent announces the same value.
///
/// [DetentSplitView] shows one over its leading panel while the boundary
/// moves. Place one yourself only where a size is changed directly.
class DetentDimensionLine extends StatelessWidget {
  const DetentDimensionLine({
    super.key,
    required this.label,
    this.axis = Axis.horizontal,
    this.limit = DetentDimensionLimit.none,
    this.ground,
  });

  /// The measured extent as text, without the 「最小」/「最大」 prefix.
  final String label;

  /// [Axis.horizontal] measures a width, [Axis.vertical] a height.
  final Axis axis;

  final DetentDimensionLimit limit;

  /// The colour the line is placed on, used for the knockout under [label].
  /// Defaults to `bg.canvas`.
  final Color? ground;

  /// How long the line stays after the pointer lifts or the last key press
  /// (`dimensionLine.hold`).
  static final hold = Duration(
    milliseconds: DetentTokens.dimensionLine_hold.round(),
  );

  /// The text drawn in the middle, prefix included.
  String get text => switch (limit) {
    DetentDimensionLimit.none => label,
    DetentDimensionLimit.min => '最小 $label',
    DetentDimensionLimit.max => '最大 $label',
  };

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final horizontal = axis == Axis.horizontal;
    final tag = DecoratedBox(
      decoration: BoxDecoration(
        color: ground ?? t.canvas,
        borderRadius: BorderRadius.circular(
          DetentTokens.dimensionLine_knockout_radius,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DetentTokens.dimensionLine_knockout_paddingX,
          vertical: DetentTokens.dimensionLine_knockout_paddingY,
        ),
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: t.textTheme.label.copyWith(
            color: limit == DetentDimensionLimit.none ? t.ink : t.warning,
          ),
        ),
      ),
    );
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: horizontal
              ? const BoxConstraints(
                  minHeight: DetentTokens.dimensionLine_terminal,
                  minWidth: double.infinity,
                )
              : const BoxConstraints(
                  minWidth: DetentTokens.dimensionLine_terminal,
                  minHeight: double.infinity,
                ),
          child: CustomPaint(
            painter: _DimensionPainter(color: t.ink, axis: axis),
            child: Align(
              widthFactor: horizontal ? null : 1,
              heightFactor: horizontal ? 1 : null,
              child: tag,
            ),
          ),
        ),
      ),
    );
  }
}

class _DimensionPainter extends CustomPainter {
  const _DimensionPainter({required this.color, required this.axis});

  final Color color;
  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = DetentTokens.dimensionLine_stroke
      ..style = PaintingStyle.stroke;
    const half = DetentTokens.dimensionLine_terminal / 2;
    const s = DetentTokens.dimensionLine_stroke / 2;
    if (axis == Axis.horizontal) {
      // Centre the 1px line on a pixel row so it stays crisp.
      final y = (size.height / 2).floorToDouble() + s;
      final a = s, b = size.width - s;
      canvas
        ..drawLine(Offset(a, y), Offset(b, y), paint)
        ..drawLine(Offset(a, y - half), Offset(a, y + half), paint)
        ..drawLine(Offset(b, y - half), Offset(b, y + half), paint);
    } else {
      final x = (size.width / 2).floorToDouble() + s;
      final a = s, b = size.height - s;
      canvas
        ..drawLine(Offset(x, a), Offset(x, b), paint)
        ..drawLine(Offset(x - half, a), Offset(x + half, a), paint)
        ..drawLine(Offset(x - half, b), Offset(x + half, b), paint);
    }
  }

  @override
  bool shouldRepaint(_DimensionPainter old) =>
      old.color != color || old.axis != axis;
}
