import 'package:flutter/widgets.dart';

import '../foundation/theme.dart';

/// Repeats [period] while [running], the widget is on screen, the app is in
/// the foreground and motion is not reduced. Otherwise no frames are
/// scheduled. When [running] turns off the phase returns to 0.
class DetentLoop extends StatefulWidget {
  const DetentLoop({
    super.key,
    required this.period,
    required this.running,
    required this.builder,
  });
  final Duration period;
  final bool running;
  final Widget Function(BuildContext context, double phase) builder;
  @override
  State<DetentLoop> createState() => _DetentLoopState();
}

class _DetentLoopState extends State<DetentLoop>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  bool visible = false, queued = false;
  ScrollPosition? position;
  bool get foreground =>
      WidgetsBinding.instance.lifecycleState == null ||
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != position) {
      position?.removeListener(scheduleVisibility);
      position = next;
      position?.addListener(scheduleVisibility);
    }
    scheduleVisibility();
    sync();
  }

  @override
  void didUpdateWidget(DetentLoop old) {
    super.didUpdateWidget(old);
    if (old.period != widget.period) controller.duration = widget.period;
    sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => sync();

  void sync() {
    final run =
        widget.running &&
        visible &&
        foreground &&
        !DetentTheme.of(context).reduceMotion(context);
    if (run && !controller.isAnimating) {
      controller.repeat();
    } else if (!run && controller.isAnimating) {
      controller.stop();
    }
    if (!widget.running && controller.value != 0) controller.value = 0;
  }

  void scheduleVisibility() {
    if (queued) return;
    queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      queued = false;
      if (!mounted) return;
      final box = context.findRenderObject();
      var inView = false;
      if (box is RenderBox && box.attached && box.hasSize) {
        final rect = box.localToGlobal(Offset.zero) & box.size;
        var viewport = Offset.zero & MediaQuery.sizeOf(context);
        final scrollBox = Scrollable.maybeOf(context)?.context
            .findRenderObject();
        if (scrollBox is RenderBox && scrollBox.attached && scrollBox.hasSize) {
          viewport = viewport.intersect(
            scrollBox.localToGlobal(Offset.zero) & scrollBox.size,
          );
        }
        inView = rect.overlaps(viewport);
      }
      if (visible != inView) {
        visible = inView;
        sync();
      }
    });
  }

  @override
  void dispose() {
    position?.removeListener(scheduleVisibility);
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: controller,
      builder: (ctx, _) => widget.builder(ctx, controller.value),
    ),
  );
}

/// Linear keyframes over a 0..1 phase, as (time, value) pairs in order.
double detentKeyframes(double t, List<(double, double)> frames) {
  if (t <= frames.first.$1) return frames.first.$2;
  for (var i = 1; i < frames.length; i++) {
    final (t1, v1) = frames[i];
    if (t <= t1) {
      final (t0, v0) = frames[i - 1];
      return t1 == t0 ? v1 : v0 + (v1 - v0) * (t - t0) / (t1 - t0);
    }
  }
  return frames.last.$2;
}
