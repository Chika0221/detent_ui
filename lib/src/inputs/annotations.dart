import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// Shows or hides every [DetentAnnotated] note below it at once, like the
/// numbered callouts on a drawing (DESIGN_SYSTEM.md §5.18).
///
/// The app owns [visible]: put the switch in the screen, typically a
/// [DetentButton] with `selected: visible`. Showing the notes only on the
/// first visit is the app's job too; the package remembers nothing.
///
/// The notes fade and their column grows over Selection 160ms, or switch at
/// once with reduced motion. While hidden they are out of semantics.
///
/// Notes are for what is handy to know. Anything the user must read to fill
/// a field belongs in [DetentFormField.description] or the label (§11).
class DetentAnnotations extends StatefulWidget {
  const DetentAnnotations({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  State<DetentAnnotations> createState() => _DetentAnnotationsState();
}

class _DetentAnnotationsState extends State<DetentAnnotations>
    with SingleTickerProviderStateMixin {
  late final presence = AnimationController(
    vsync: this,
    value: widget.visible ? 1 : 0,
  );
  late final shown = CurvedAnimation(
    parent: presence,
    curve: DetentEasing.standard,
    reverseCurve: DetentEasing.exit.flipped,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    presence.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.selection);
  }

  @override
  void didUpdateWidget(DetentAnnotations old) {
    super.didUpdateWidget(old);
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
  Widget build(BuildContext context) => _AnnotationsScope(
    visible: widget.visible,
    shown: shown,
    child: widget.child,
  );
}

class _AnnotationsScope extends InheritedWidget {
  const _AnnotationsScope({
    required this.visible,
    required this.shown,
    required super.child,
  });

  final bool visible;
  final Animation<double> shown;

  static _AnnotationsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AnnotationsScope>();

  @override
  bool updateShouldNotify(_AnnotationsScope old) =>
      old.visible != visible || old.shown != shown;
}

/// A field with a numbered note drawn out of it on a leader line
/// (DESIGN_SYSTEM.md §5.18).
///
/// From the middle of [child]'s right edge, a 1px `text.primary` line with a
/// 5px dot runs 36px to a 20px circle holding [number], outlined and never
/// filled, so it does not read as a selection lamp or a [DetentBadge]. The
/// [note] sits to the right in caption type.
///
/// When fewer than 480px are available (the field keeps 240px, §10.1's
/// inspector minimum, and the note column takes the other 240px), the note
/// moves under [child] and the line is dropped. Nothing is cut.
///
/// Wrap the control itself (the [DetentTextField] inside a
/// [DetentFormField]) so the line leaves the box being described. While
/// shown, [note] is the control's semantic hint; the circle and the line
/// are decoration. Under a [DetentAnnotations] it follows that switch;
/// without one the note is always shown.
class DetentAnnotated extends StatelessWidget {
  const DetentAnnotated({
    super.key,
    required this.note,
    required this.number,
    required this.child,
  });

  /// The note, kept short: one or two lines of about 14 characters.
  final String note;

  /// The callout number. The app chooses it so that it stays the same when
  /// fields come and go, and text elsewhere can refer to it.
  final int number;

  final Widget child;

  /// Below this width the note goes under the field.
  static const besideWidth =
      DetentTokens.annotation_fieldMinWidth + _columnWidth;

  static const _columnWidth =
      DetentTokens.annotation_leader +
      DetentTokens.annotation_badge +
      DetentTokens.annotation_gap +
      DetentTokens.annotation_noteWidth;

  @override
  Widget build(BuildContext context) {
    final scope = _AnnotationsScope.maybeOf(context);
    final shown = scope?.shown ?? kAlwaysCompleteAnimation;
    final visible = scope?.visible ?? true;
    // Built once, so the field below does not rebuild on each frame.
    final field = Semantics(hint: visible ? note : null, child: child);
    return LayoutBuilder(
      builder: (context, box) {
        final bounded = box.hasBoundedWidth;
        final beside = !bounded || box.maxWidth >= besideWidth;
        return AnimatedBuilder(
          animation: shown,
          builder: (context, _) {
            final v = shown.value;
            // One Flex with the same slots either way, so switching sides
            // keeps the field's state.
            return Flex(
              direction: beside ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: beside
                  ? CrossAxisAlignment.center
                  : bounded
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.start,
              children: [
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    // Beside, the note column takes its 240px from the
                    // field as it grows in.
                    constraints: BoxConstraints(
                      maxWidth: beside && bounded
                          ? box.maxWidth - _columnWidth * v
                          : double.infinity,
                    ),
                    child: field,
                  ),
                ),
                Flexible(
                  flex: beside && bounded ? 1 : 0,
                  fit: beside && bounded ? FlexFit.tight : FlexFit.loose,
                  child: _Note(
                    note: note,
                    number: number,
                    beside: beside,
                    shown: v,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.note,
    required this.number,
    required this.beside,
    required this.shown,
  });

  final String note;
  final int number;
  final bool beside;
  final double shown;

  @override
  Widget build(BuildContext context) {
    if (shown <= 0) return const SizedBox.shrink();
    final t = DetentTheme.of(context);
    final text = Text(note, style: t.textTheme.caption.copyWith(color: t.ink));
    if (!beside) {
      return ExcludeSemantics(
        child: ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: shown,
            child: Opacity(
              opacity: shown.clamp(0, 1),
              child: Padding(
                padding: const EdgeInsets.only(
                  top: DetentTokens.annotation_gap,
                ),
                child: Row(
                  children: [
                    _NumberBadge(number: number),
                    const SizedBox(width: DetentTokens.annotation_gap),
                    Flexible(child: text),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    // Beside: the leader runs from the field's edge to the circle, at least
    // 36px, longer when the field is narrower than its slot, so the notes
    // of a form line up. While growing in, the column is clipped.
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.hasBoundedWidth
              ? math.max(DetentAnnotated._columnWidth, box.maxWidth)
              : DetentAnnotated._columnWidth;
          return UnconstrainedBox(
            constrainedAxis: Axis.vertical,
            alignment: AlignmentDirectional.centerStart,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: width,
              child: Opacity(
                opacity: shown.clamp(0, 1),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomPaint(
                        size: const Size.fromHeight(
                          DetentTokens.annotation_badge,
                        ),
                        painter: _LeaderPainter(t.ink),
                      ),
                    ),
                    _NumberBadge(number: number),
                    const SizedBox(width: DetentTokens.annotation_gap),
                    SizedBox(
                      width: DetentTokens.annotation_noteWidth,
                      child: text,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Container(
      width: DetentTokens.annotation_badge,
      height: DetentTokens.annotation_badge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: t.ink, width: DetentTokens.annotation_stroke),
      ),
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
    );
  }
}

class _LeaderPainter extends CustomPainter {
  const _LeaderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r = DetentTokens.annotation_dot / 2;
    const s = DetentTokens.annotation_stroke / 2;
    final y = (size.height / 2).floorToDouble() + s;
    canvas
      ..drawCircle(Offset(r, y), r, Paint()..color = color)
      ..drawLine(
        Offset(r, y),
        Offset(size.width, y),
        Paint()
          ..color = color
          ..strokeWidth = DetentTokens.annotation_stroke,
      );
  }

  @override
  bool shouldRepaint(_LeaderPainter old) => old.color != color;
}
