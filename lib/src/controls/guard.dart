import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/primitives.dart' show DetentHatch;
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// A safety cover over an action that cannot be undone, like the hinged
/// cover over a switch on a panel (DESIGN_SYSTEM.md §5.20).
///
/// The cover is a hatched plate that fills a frame around [child], which is
/// normally a [DetentButton] with the danger variant. The first press, or
/// Enter / Space, slides the cover up into the 3px rim along the top edge
/// over Selection 160ms and moves focus to the button. Escape, focus leaving
/// the frame, or a press outside it slide the cover back down; Escape also
/// returns focus to the cover. Pressing the button runs its action and
/// closes the cover again, so it never stays open.
///
/// While closed, [child] is out of focus traversal and the semantics tree;
/// the cover reads as "<label> を守るカバー", a button with an expanded
/// state. [coverLabel] is the small text at the foot of the cover.
///
/// Use it for one target inside a row or a field, where a dialog would stop
/// the work for too little and one stray click must not destroy anything.
/// Deleting many items, or anything large that cannot be recovered, still
/// asks in a [DetentDialog] (§10.6).
class DetentGuard extends StatefulWidget {
  const DetentGuard({
    super.key,
    required this.label,
    required this.child,
    this.coverLabel = 'カバーを開く',
  });

  /// The guarded action, read out as "<label> を守るカバー".
  final String label;

  /// The text at the foot of the cover.
  final String coverLabel;

  /// The control under the cover, usually a danger [DetentButton].
  final Widget child;

  @override
  State<DetentGuard> createState() => _DetentGuardState();
}

/// Called by a [DetentButton] after it runs its action, so the cover over it
/// closes again (DESIGN_SYSTEM.md §5.20). Not exported.
void detentGuardActed(BuildContext context) =>
    context.getInheritedWidgetOfExactType<_GuardScope>()?.state._acted();

class _GuardScope extends InheritedWidget {
  const _GuardScope({required this.state, required super.child});

  final _DetentGuardState state;

  @override
  bool updateShouldNotify(_GuardScope old) => false;
}

class _DetentGuardState extends State<DetentGuard>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(vsync: this)
    ..addStatusListener(_status);
  // Opening slows into the rim; closing picks up speed and lands shut. The
  // reverse run of the same decelerating curve accelerates (§9).
  late final slide = CurvedAnimation(
    parent: controller,
    curve: DetentEasing.exit.flipped,
  );
  bool open = false, hovered = false, focused = false, pressed = false;

  // Focus is being handed between the cover and the child: the node that
  // had it is excluded before the other takes it, so the guard briefly has
  // no focus. That is not focus leaving the frame.
  bool moving = false;

  final region = FocusNode(
    debugLabel: 'DetentGuard',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final cover = FocusNode(debugLabel: 'DetentGuard cover');
  final inside = FocusNode(
    debugLabel: 'DetentGuard child',
    canRequestFocus: false,
    skipTraversal: true,
  );

  void _status(AnimationStatus s) {
    if (s.isCompleted || s.isDismissed) {
      if (mounted) setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.selection);
  }

  @override
  void dispose() {
    slide.dispose();
    controller.dispose();
    region.dispose();
    cover.dispose();
    inside.dispose();
    super.dispose();
  }

  void _open() {
    if (open) return;
    setState(() {
      open = true;
      moving = true;
      pressed = false;
      hovered = false;
    });
    controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      moving = false;
      for (final node in inside.traversalDescendants) {
        node.requestFocus();
        break;
      }
    });
  }

  void _close({bool focusCover = false}) {
    if (!open) return;
    setState(() {
      open = false;
      moving = focusCover;
    });
    controller.reverse();
    if (!focusCover) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      moving = false;
      cover.requestFocus();
    });
  }

  // The button ran its action: close, keeping a keyboard user on the cover.
  void _acted() => _close(focusCover: region.hasFocus);

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (open &&
        e is KeyDownEvent &&
        e.logicalKey == LogicalKeyboardKey.escape) {
      _close(focusCover: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    const inset = DetentTokens.guard_inset, rim = DetentTokens.guard_rim;
    final gone = open && controller.isCompleted;
    final tag = _CoverTag(label: widget.coverLabel, ground: t.raised);
    return TapRegion(
      onTapOutside: (_) => _close(),
      child: Focus(
        focusNode: region,
        onKeyEvent: _key,
        onFocusChange: (has) {
          if (!has && !moving) _close();
        },
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: CustomPaint(
            foregroundPainter: _FramePainter(
              outline: t.border,
              rim: t.controlBorder,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The cover is at least as wide as its own text.
                ExcludeSemantics(
                  child: Visibility(
                    visible: false,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(9, rim + 8, 9, 7),
                      child: tag,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    1 + inset,
                    rim + inset,
                    1 + inset,
                    1 + inset,
                  ),
                  child: Semantics(
                    sortKey: const OrdinalSortKey(1),
                    child: ExcludeSemantics(
                      excluding: !open,
                      child: ExcludeFocus(
                        excluding: !open,
                        child: IgnorePointer(
                          ignoring: !open,
                          child: Focus(
                            focusNode: inside,
                            child: _GuardScope(
                              state: this,
                              child: widget.child,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Semantics(
                    sortKey: const OrdinalSortKey(0),
                    container: true,
                    button: true,
                    expanded: open,
                    label: '${widget.label} を守るカバー',
                    onTap: open ? null : _open,
                    child: ExcludeSemantics(
                      child: gone ? const SizedBox.expand() : _cover(t, tag),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cover(DetentThemeData t, Widget tag) {
    const rim = DetentTokens.guard_rim;
    // Inside the frame's 1px outline: square at the rim, rounded below.
    const bottom = BorderRadius.vertical(
      bottom: Radius.circular(DetentRadius.frame - 1),
    );
    final face = hovered ? t.hover : t.raised;
    final plate = Stack(
      children: [
        // The bottom face sinks from the face (§5.13); none in high contrast.
        if (!t.highContrast)
          Positioned.fill(
            top: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: detentKeyBase(t.raised),
                borderRadius: bottom,
              ),
            ),
          ),
        Positioned.fill(
          bottom: t.highContrast ? 0 : 2,
          child: AnimatedContainer(
            duration: t.motionDuration(
              context,
              pressed ? DetentDuration.press : DetentDuration.release,
            ),
            curve: DetentEasing.standard,
            transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
            child: AnimatedContainer(
              duration: t.motionDuration(context, DetentDuration.hover),
              curve: DetentEasing.standard,
              decoration: BoxDecoration(
                color: face,
                borderRadius: bottom,
                border: Border.all(color: t.controlBorder),
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: bottom,
                border: Border.all(
                  color: focused ? t.focus : DetentColors.transparent,
                  width: 2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: DetentHatch(
                  ground: face,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(DetentRadius.frame - 2),
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _CoverTag(label: widget.coverLabel, ground: face),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(1, rim, 1, 1),
      child: ClipRRect(
        borderRadius: bottom,
        child: AnimatedBuilder(
          animation: slide,
          // Slides up by its own height into the rim, cut off by the frame.
          builder: (context, child) => FractionalTranslation(
            translation: Offset(0, -slide.value),
            child: child,
          ),
          child: IgnorePointer(
            ignoring: open,
            child: ExcludeFocus(
              excluding: open,
              child: FocusableActionDetector(
                focusNode: cover,
                enabled: !open,
                mouseCursor: SystemMouseCursors.click,
                onShowFocusHighlight: (v) => setState(() => focused = v),
                onShowHoverHighlight: (v) => setState(() => hovered = v),
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
                  SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
                },
                actions: {
                  ActivateIntent: CallbackAction<ActivateIntent>(
                    onInvoke: (_) {
                      _open();
                      return null;
                    },
                  ),
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => setState(() => pressed = true),
                  onTapCancel: () => setState(() => pressed = false),
                  onTap: _open,
                  child: plate,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The small text at the foot of the cover, on a knockout in [ground] so the
/// hatching does not cross it (§5.16).
class _CoverTag extends StatelessWidget {
  const _CoverTag({required this.label, required this.ground});

  final String label;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(DetentTokens.hatch_knockout_radius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DetentTokens.hatch_knockout_paddingX,
          vertical: DetentTokens.hatch_knockout_paddingY,
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: t.textTheme.caption.copyWith(color: t.muted),
        ),
      ),
    );
  }
}

/// The frame: a 1px `border.subtle` outline with the 8px frame corner, and
/// the 3px `border.control` rim along the top that the cover slides into.
class _FramePainter extends CustomPainter {
  const _FramePainter({required this.outline, required this.rim});

  final Color outline, rim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(.5),
        const Radius.circular(DetentRadius.frame - .5),
      ),
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(DetentRadius.frame)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, DetentTokens.guard_rim),
      Paint()..color = rim,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.outline != outline || old.rim != rim;
}
