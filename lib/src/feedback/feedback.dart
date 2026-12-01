import 'dart:async';
import 'dart:math' as math;

import '../foundation/primitives.dart';

import 'package:forui_lucide/forui_lucide.dart';

import '../controls/controls.dart';
import 'loop.dart';

enum DetentTone { neutral, success, danger, warning }

Color detentToneColor(DetentThemeData t, DetentTone tone) => switch (tone) {
  DetentTone.neutral => t.muted,
  DetentTone.success => t.success,
  DetentTone.danger => t.danger,
  DetentTone.warning => t.warning,
};

class DetentBadge extends StatelessWidget {
  const DetentBadge({
    super.key,
    required this.label,
    this.tone = DetentTone.neutral,
    this.icon,
  });
  final String label;
  final DetentTone tone;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: t.raised,
        borderRadius: BorderRadius.circular(DetentRadius.control),
        border: Border.all(color: t.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: 16, color: detentToneColor(t, tone))
          else
            SizedBox.square(
              dimension: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: detentToneColor(t, tone),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          const SizedBox(width: 8),
          Text(label, style: DetentTheme.of(context).textTheme.caption),
        ],
      ),
    );
  }
}

class DetentTooltip extends StatelessWidget {
  const DetentTooltip({
    super.key,
    required this.message,
    required this.child,
    this.shortcut,
  });
  final String message;
  final String? shortcut;
  final Widget child;
  @override
  Widget build(BuildContext context) => DetentHint(
    message: '$message${shortcut == null ? '' : '  $shortcut'}',
    child: child,
  );
}

enum DetentProgressVariant { linear, circular }

class DetentProgress extends StatelessWidget {
  const DetentProgress({
    super.key,
    this.value,
    this.variant = DetentProgressVariant.linear,
    this.label = '処理中',
    this.color,
  });
  final double? value;
  final Color? color;
  final DetentProgressVariant variant;
  final String label;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context), v = value?.clamp(0.0, 1.0);
    if (t.reduceMotion(context) && v == null) {
      return Semantics(
        liveRegion: true,
        label: variant == DetentProgressVariant.circular ? label : null,
        child: variant == DetentProgressVariant.circular
            ? SizedBox.square(
                dimension: 28,
                child: Icon(FLucideIcons.loader, size: 16, color: color),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FLucideIcons.loader, size: 16, color: color),
                  const SizedBox(width: 8),
                  Text(label),
                ],
              ),
      );
    }
    final ink = color ?? t.ink;
    // A partly done measured bar breathes; an unknown one sweeps a band.
    final pulse = v != null && v > 0 && v < 1 && !t.highContrast;
    final linear = variant == DetentProgressVariant.linear;
    Widget loop(double? shown) => DetentLoop(
      period: Duration(milliseconds: v == null ? 1200 : 2000),
      running: v == null || (linear && pulse),
      builder: (ctx, phase) {
        final paint = CustomPaint(
          painter: _ProgressPainter(
            value: shown,
            phase: phase,
            color: ink,
            // On a coloured host, such as a loading button, the track is
            // a faint version of the given colour, faint enough that the
            // moving arc reads first.
            track: color?.withValues(alpha: .12) ?? t.controlBorder,
            sheen: t.inverse,
            pulse: pulse,
            circular: !linear,
          ),
        );
        return linear
            ? LayoutBuilder(
                builder: (ctx, c) => SizedBox(
                  width: c.hasBoundedWidth ? c.maxWidth : 240,
                  height: 7,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(DetentRadius.mark),
                    child: paint,
                  ),
                ),
              )
            : SizedBox.square(dimension: 28, child: paint);
      },
    );
    return Semantics(
      label: label,
      value: v == null ? '進捗不明' : '${(v * 100).round()}%',
      // A coarse update (say 20% → 60%) fills over `release` instead of
      // jumping. Only the bar moves between two real values; the
      // announced value is always the latest one.
      child: v == null
          ? loop(null)
          : TweenAnimationBuilder<double>(
              tween: Tween(end: v),
              duration: t.motionDuration(context, DetentDuration.release),
              curve: DetentEasing.standard,
              builder: (_, shown, _) => loop(shown),
            ),
    );
  }
}

/// Independent 5×7 numeric glyphs, with ordinary text exposed to accessibility.
class DetentDotMatrix extends StatelessWidget {
  const DetentDotMatrix({
    super.key,
    required this.text,
    this.dotSize = 3,
    this.color,
    this.semanticLabel,
  });
  final String text;
  final double dotSize;
  final Color? color;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final fg = color ?? DetentTheme.of(context).inverse;
    return Semantics(
      label: semanticLabel ?? text,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < text.length; i++)
              SizedBox(
                key: ValueKey('digit-$i'),
                width: 6 * dotSize * 1.6,
                height: 7 * dotSize * 1.6,
                child: AnimatedSwitcher(
                  duration: DetentTheme.of(context)
                      .motionDuration(context, DetentDuration.selection),
                  child: CustomPaint(
                    key: ValueKey(text[i]),
                    size: Size(6 * dotSize * 1.6, 7 * dotSize * 1.6),
                    painter: _DotPainter(text[i], dotSize, fg),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const _glyphs = <String, List<String>>{
  '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
  '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
  '2': ['01110', '10001', '00001', '00010', '00100', '01000', '11111'],
  '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
  '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
  '5': ['11111', '10000', '10000', '11110', '00001', '00001', '11110'],
  '6': ['01110', '10000', '10000', '11110', '10001', '10001', '01110'],
  '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
  '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
  '9': ['01110', '10001', '10001', '01111', '00001', '00001', '01110'],
  '%': ['11001', '11010', '00010', '00100', '01000', '01011', '10011'],
  '.': ['00000', '00000', '00000', '00000', '00000', '00110', '00110'],
  ':': ['00000', '00100', '00100', '00000', '00100', '00100', '00000'],
  '-': ['00000', '00000', '00000', '11111', '00000', '00000', '00000'],
  ' ': ['00000', '00000', '00000', '00000', '00000', '00000', '00000'],
};

class _DotPainter extends CustomPainter {
  _DotPainter(this.text, this.dot, this.color);
  final String text;
  final double dot;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = color;
    for (var i = 0; i < text.length; i++) {
      final g = _glyphs[text[i]] ?? _glyphs['-']!;
      for (var y = 0; y < 7; y++) {
        for (var x = 0; x < 5; x++) {
          if (g[y][x] == '1') {
            c.drawCircle(
              Offset((i * 6 + x + .5) * dot * 1.6, (y + .5) * dot * 1.6),
              dot / 2,
              p,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.text != text || old.dot != dot || old.color != color;
}

class DetentMeter extends StatelessWidget {
  const DetentMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.segments = 32,
    this.label = 'レベル',
    this.active = true,
  });
  final double value, min, max;
  final int segments;
  final String label;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context),
        fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final live = active && fraction > 0 && !t.highContrast;
    return Semantics(
      label: label,
      value: '$value',
      child: DetentDisplayWindow(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 40,
              width: double.infinity,
              child: DetentLoop(
                period: const Duration(milliseconds: 1600),
                running: live,
                builder: (ctx, phase) => CustomPaint(
                  painter: _MeterPainter(
                    fraction: fraction,
                    segments: segments,
                    lit: t.accent,
                    // High contrast keeps unlit segments a solid grey.
                    unlit: t.highContrast
                        ? t.controlBorder
                        : t.accent.withValues(alpha: .16),
                    sheen: t.inverse.withValues(
                      alpha: live
                          ? detentKeyframes(phase, [(0, 0), (.5, .14), (1, 0)])
                          : 0,
                    ),
                    stepped: t.highContrast,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            DefaultTextStyle(
              style: DetentTheme.of(context).textTheme.caption
                  .copyWith(color: t.inverse),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$min'),
                  Text('${(min + max) / 2}'),
                  Text('$max'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetentInlineAlert extends StatelessWidget {
  const DetentInlineAlert({
    super.key,
    required this.title,
    this.message,
    this.tone = DetentTone.danger,
    this.action,
  });
  final String title;
  final String? message;
  final DetentTone tone;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context),
        color = detentToneColor(DetentTheme.of(context), tone);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: t.highContrast
              ? t.raised
              : Color.alphaBlend(color.withValues(alpha: .05), t.raised),
          borderRadius: BorderRadius.circular(DetentRadius.control),
          border: Border.all(color: color),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 16,
              child: AnimatedSwitcher(
                duration: t.motionDuration(context, DetentDuration.selection),
                child: Icon(
                  key: ValueKey(tone),
                  tone == DetentTone.danger
                      ? FLucideIcons.circleAlert
                      : FLucideIcons.info,
                  size: 16,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: color)),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(message!, style: t.textTheme.caption),
                  ],
                ],
              ),
            ),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ],
        ),
      ),
    );
  }
}

class DetentToast extends StatefulWidget {
  const DetentToast({
    super.key,
    required this.message,
    this.onDismiss,
    this.duration = const Duration(seconds: 5),
    this.actionLabel,
    this.onAction,
    this.tone = DetentTone.success,
  });
  final String message;
  final VoidCallback? onDismiss, onAction;
  final String? actionLabel;
  final Duration duration;
  final DetentTone tone;
  static DetentToastHandle show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true),
        data = DetentTheme.of(context);
    // A replaced toast goes at once so two never stack in the same place.
    _activeToasts.remove(overlay)?._remove();
    late final DetentToastHandle handle;
    final presence = GlobalKey<_ToastPresenceState>();
    final entry = OverlayEntry(
      builder: (ctx) => Positioned(
        bottom: 24,
        left: 24,
        right: 24,
        child: Align(
          alignment: Alignment.bottomRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: DetentTheme(
              data: data,
              child: _ToastPresence(
                key: presence,
                child: DetentToast(
                  message: message,
                  actionLabel: actionLabel,
                  onAction: onAction,
                  onDismiss: () => handle.close(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    handle = DetentToastHandle._(entry, presence);
    _activeToasts[overlay] = handle;
    overlay.insert(entry);
    return handle;
  }

  @override
  State<DetentToast> createState() => _DetentToastState();
}

class _DetentToastState extends State<DetentToast> {
  Timer? timer;
  late Duration remaining;
  final watch = Stopwatch();
  bool hover = false, focus = false;
  void schedule() {
    timer?.cancel();
    if (hover || focus || widget.onDismiss == null) return;
    watch
      ..reset()
      ..start();
    timer = Timer(remaining, () {
      watch.stop();
      widget.onDismiss?.call();
    });
  }

  void pause() {
    if (watch.isRunning) {
      watch.stop();
      remaining -= watch.elapsed;
      if (remaining.isNegative) remaining = Duration.zero;
    }
    timer?.cancel();
  }

  @override
  void initState() {
    super.initState();
    remaining = widget.duration;
    schedule();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) {
      pause();
      hover = true;
    },
    onExit: (_) {
      hover = false;
      schedule();
    },
    child: Focus(
      onFocusChange: (v) {
        if (v) pause();
        focus = v;
        if (!v) schedule();
      },
      child: Semantics(
        liveRegion: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: DetentTheme.of(context).raised,
            borderRadius: BorderRadius.circular(DetentRadius.menu),
            border: Border.all(color: DetentTheme.of(context).controlBorder),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: detentToneColor(
                      DetentTheme.of(context),
                      widget.tone,
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.message)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.actionLabel != null)
                    DetentPlainButton(
                      onPressed: widget.onAction,
                      child: Text(
                        widget.actionLabel!,
                        style: DetentTheme.of(context).textTheme.caption,
                      ),
                    ),
                  if (widget.onDismiss != null)
                    DetentIconAction(
                      tooltip: '通知を閉じる',
                      onPressed: widget.onDismiss,
                      icon: const Icon(FLucideIcons.x, size: 16),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class DetentDialog extends StatelessWidget {
  const DetentDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissOnOutside = false,
    bool dismissOnEscape = true,
  }) => showDetentDialog<T>(
    context: context,
    barrierDismissible: dismissOnOutside,
    dismissOnEscape: dismissOnEscape,
    builder: builder,
  );
  @override
  Widget build(BuildContext context) =>
      DetentDialogFrame(title: Text(title), content: child, actions: actions);
}

class DetentPopover extends StatelessWidget {
  const DetentPopover({super.key, required this.label, required this.child});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => DetentPopupAnchor(
    menuChildren: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: child,
        ),
      ),
    ],
    builder: (ctx, c, _) => DetentButton(
      label: label,
      onPressed: () => c.isOpen ? c.close() : c.open(),
    ),
  );
}

class DetentEmptyState extends StatelessWidget {
  const DetentEmptyState({
    super.key,
    required this.title,
    this.description,
    this.action,
    this.icon = FLucideIcons.inbox,
  });
  final String title;
  final String? description;
  final Widget? action;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 32, color: DetentTheme.of(context).muted),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        if (description != null) ...[
          const SizedBox(height: 8),
          Text(description!, textAlign: TextAlign.center),
        ],
        if (action != null) ...[const SizedBox(height: 16), action!],
      ],
    ),
  );
}

class DetentSkeleton extends StatelessWidget {
  const DetentSkeleton({
    super.key,
    this.width = 160,
    this.height = 12,
    this.label = '読み込み中',
  });
  final double width, height;
  final String label;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Semantics(
      label: label,
      child: SizedBox(
        width: width,
        height: height,
        child: DetentLoop(
          period: const Duration(milliseconds: 1500),
          running: !t.highContrast,
          builder: (ctx, phase) => CustomPaint(
            painter: _SkeletonPainter(
              phase: t.highContrast ? null : phase,
              // controlBorder is too bright on the dark canvas.
              base: t.dark && !t.highContrast ? t.border : t.controlBorder,
              sweep: t.raised.withValues(alpha: .35),
            ),
          ),
        ),
      ),
    );
  }
}

enum DetentTaskState { idle, running, canceling, canceled, success, error }

class DetentTaskStatus extends StatelessWidget {
  const DetentTaskStatus({
    super.key,
    required this.state,
    required this.label,
    this.progress,
    this.detail,
    this.onCancel,
    this.onRetry,
  });
  final DetentTaskState state;
  final String label;
  final double? progress;
  final String? detail;
  final VoidCallback? onCancel, onRetry;
  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final status = switch (state) {
      DetentTaskState.idle => '待機中',
      DetentTaskState.running => '処理中',
      DetentTaskState.canceling => '取り消し中',
      DetentTaskState.canceled => '取り消しました',
      DetentTaskState.success => '完了',
      DetentTaskState.error => '失敗',
    };
    final foreground = DetentTheme.of(context).inverse;
    final running =
        state == DetentTaskState.running || state == DetentTaskState.canceling;
    final terminal =
        state == DetentTaskState.success ||
        state == DetentTaskState.error ||
        state == DetentTaskState.canceled;
    final color = state == DetentTaskState.error
        ? t.danger
        : state == DetentTaskState.success
        ? t.success
        : t.accent;
    final fraction = state == DetentTaskState.success
        ? 1.0
        : progress?.clamp(0.0, 1.0) ?? 0;
    return Semantics(
      liveRegion: true,
      label: '$label $status',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetentDisplayWindow(
            constraints: const BoxConstraints(minHeight: 82),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: DefaultTextStyle(
              style: t.textTheme.body.copyWith(color: foreground),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 28,
                    child: AnimatedSwitcher(
                      duration: t.motionDuration(
                        context,
                        DetentDuration.complete,
                      ),
                      // The glyph grows from .7 while it fades in over the
                      // first 88 ms, as a terminal state lands.
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: Interval(0, .4, curve: DetentEasing.standard),
                        ),
                        child: ScaleTransition(
                          scale: Tween(begin: .7, end: 1.0).animate(animation),
                          child: child,
                        ),
                      ),
                      child: terminal
                          ? CustomPaint(
                              key: ValueKey(state),
                              size: const Size(56, 28),
                              painter: _TaskGlyphPainter(
                                state,
                                state == DetentTaskState.canceled
                                    ? t.controlBorder
                                    : color,
                              ),
                            )
                          : DetentLoop(
                              key: const ValueKey('dots'),
                              period: const Duration(milliseconds: 1600),
                              running: running,
                              builder: (ctx, phase) => CustomPaint(
                                size: const Size(56, 28),
                                painter: _TaskDotsPainter(
                                  // Unknown progress lights every dot.
                                  progress: progress == null && running
                                      ? 1
                                      : fraction,
                                  phase: running ? phase : null,
                                  measured: progress != null,
                                  color: color,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label),
                        const SizedBox(height: 8),
                        Text(
                          detail ?? status,
                          // Secondary text in the display window, derived
                          // from its own colours so palettes and high
                          // contrast follow (DESIGN_SYSTEM.md §5.12).
                          style: t.textTheme.caption.copyWith(
                            color: Color.lerp(foreground, t.display, .28),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (progress != null)
                    Text(
                      '${(fraction * 100).round()}%',
                      style: t.textTheme.readout.copyWith(color: foreground),
                    )
                  else
                    Text(
                      status,
                      style: t.textTheme.caption.copyWith(color: foreground),
                    ),
                ],
              ),
            ),
          ),
          if (running && onCancel != null)
            Align(
              alignment: Alignment.centerRight,
              child: DetentPlainButton(
                onPressed: onCancel,
                child: const Text('取り消す'),
              ),
            ),
          if (state == DetentTaskState.error && onRetry != null)
            Align(
              alignment: Alignment.centerRight,
              child: DetentPlainButton(
                onPressed: onRetry,
                child: const Text('再試行'),
              ),
            ),
        ],
      ),
    );
  }
}

final _activeToasts = <OverlayState, DetentToastHandle>{};

class DetentToastHandle {
  @Deprecated('Use DetentToast.show. Will be removed after 0.10.')
  DetentToastHandle(OverlayEntry entry) : this._(entry, null);
  DetentToastHandle._(this._entry, this._presence);
  OverlayEntry? _entry;
  final GlobalKey<_ToastPresenceState>? _presence;

  /// Fades the toast out, then removes it.
  void close() {
    final leave = _presence?.currentState?.leave();
    if (leave == null) return _remove();
    leave.whenCompleteOrCancel(_remove);
  }

  void _remove() {
    final e = _entry;
    _entry = null;
    if (e != null) {
      _activeToasts.removeWhere((_, h) => h == this);
      e.remove();
      e.dispose();
    }
  }
}

/// Brings a toast in and out with [DetentOverlayTransition].
class _ToastPresence extends StatefulWidget {
  const _ToastPresence({super.key, required this.child});
  final Widget child;
  @override
  State<_ToastPresence> createState() => _ToastPresenceState();
}

class _ToastPresenceState extends State<_ToastPresence>
    with SingleTickerProviderStateMixin {
  late final presence = AnimationController(vsync: this);
  TickerFuture? leaving;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    presence.duration = DetentTheme.of(context)
        .motionDuration(context, DetentDuration.overlay);
    if (presence.isDismissed && leaving == null) presence.forward();
  }

  TickerFuture leave() {
    if (leaving == null) {
      final future = presence.reverse();
      setState(() {
        leaving = future;
      });
    }
    return leaving!;
  }

  @override
  void dispose() {
    presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DetentOverlayTransition(
    animation: presence,
    child: IgnorePointer(
      ignoring: leaving != null,
      child: ExcludeFocus(excluding: leaving != null, child: widget.child),
    ),
  );
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.value,
    required this.phase,
    required this.color,
    required this.track,
    required this.sheen,
    required this.pulse,
    required this.circular,
  });
  final double? value;
  final double phase;
  final Color color, track, sheen;
  final bool pulse, circular;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..isAntiAlias = true;
    if (circular) {
      // A 32-unit ring scaled into the box: radius 12, stroke 2.
      final unit = s.shortestSide / 32;
      final rect = Rect.fromCircle(
        center: s.center(Offset.zero),
        radius: 12 * unit,
      );
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * unit
        ..color = track;
      c.drawOval(rect, p);
      p.color = color;
      c.drawArc(
        rect,
        -math.pi / 2 + (value == null ? phase * 2 * math.pi : 0),
        (value ?? .24) * 2 * math.pi,
        false,
        p,
      );
      return;
    }
    p.color = track;
    c.drawRect(Offset.zero & s, p);
    p.color = color;
    final v = value;
    if (v == null) {
      // A band about a quarter wide crosses from beyond either end.
      final band = s.width * 64 / 240;
      final center = s.width * (-64 + 368 * phase) / 240;
      c.drawRect(
        Rect.fromCenter(
          center: Offset(center, s.height / 2),
          width: band,
          height: s.height,
        ),
        p,
      );
      return;
    }
    final done = Rect.fromLTWH(0, 0, s.width * v, s.height);
    c.drawRect(done, p);
    if (pulse) {
      p.color = sheen.withValues(
        alpha: detentKeyframes(phase, [(0, 0), (.5, .16), (1, 0)]),
      );
      c.drawRect(done, p);
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.value != value ||
      old.phase != phase ||
      old.color != color ||
      old.track != track ||
      old.sheen != sheen ||
      old.pulse != pulse ||
      old.circular != circular;
}

class _MeterPainter extends CustomPainter {
  _MeterPainter({
    required this.fraction,
    required this.segments,
    required this.lit,
    required this.unlit,
    required this.sheen,
    required this.stepped,
  });
  final double fraction;
  final int segments;
  final Color lit, unlit, sheen;

  /// Light whole segments only, instead of partly lighting the edge one.
  final bool stepped;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint();
    final cell = s.width / segments;
    // Segments fill 32 of the 40 units of height and 5.5 of 7.5 of width.
    final top = s.height * 4 / 40, height = s.height * 32 / 40;
    final width = cell * 5.5 / 7.5;
    for (var j = 0; j < segments; j++) {
      final reach = fraction * segments - j;
      final amount = stepped ? (reach > 0 ? 1.0 : 0.0) : reach.clamp(0.0, 1.0);
      p.color = Color.lerp(unlit, lit, amount)!;
      c.drawRect(
        Rect.fromLTWH(j * cell + (cell - width) / 2, top, width, height),
        p,
      );
    }
    if (sheen.a > 0) {
      p.color = sheen;
      c.drawRect(Rect.fromLTWH(0, top, s.width * fraction, height), p);
    }
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.fraction != fraction ||
      old.segments != segments ||
      old.lit != lit ||
      old.unlit != unlit ||
      old.sheen != sheen ||
      old.stepped != stepped;
}

class _SkeletonPainter extends CustomPainter {
  _SkeletonPainter({
    required this.phase,
    required this.base,
    required this.sweep,
  });

  /// Null keeps the placeholder still.
  final double? phase;
  final Color base, sweep;
  @override
  void paint(Canvas c, Size s) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & s,
      const Radius.circular(DetentRadius.mark),
    );
    final p = Paint()..color = base;
    c.drawRRect(shape, p);
    final t = phase;
    if (t == null) return;
    // A band a quarter wide sweeps from beyond the left to beyond the right.
    c.save();
    c.clipRRect(shape);
    p.color = sweep;
    c.drawRect(
      Rect.fromCenter(
        center: Offset(s.width * (-.25 + 1.5 * t), s.height / 2),
        width: s.width / 4,
        height: s.height,
      ),
      p,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_SkeletonPainter old) =>
      old.phase != phase || old.base != base || old.sweep != sweep;
}

class _TaskDotsPainter extends CustomPainter {
  _TaskDotsPainter({
    required this.progress,
    required this.phase,
    required this.measured,
    required this.color,
  });
  final double progress;

  /// Null when not running: lit dots stay fully on.
  final double? phase;
  final bool measured;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    final t = phase;
    for (var j = 0; j < 32; j++) {
      final column = j % 8;
      final lit = (progress * 32 - j).clamp(0.0, 1.0);
      var peak = 1.0;
      if (t != null) {
        // A wave runs left to right; each column peaks 0.1 s after the last.
        final start = column * 6 / 96;
        final wave = detentKeyframes(t, [
          (0, 0),
          (start, 0),
          (start + 18 / 96, 1),
          (start + 36 / 96, 0),
          (1, 0),
        ]);
        // Measured dots stay bright enough to read the amount done.
        peak = (measured ? .65 : .35) + (1 - (measured ? .65 : .35)) * wave;
      }
      p.color = color.withValues(alpha: .18 + (peak - .18) * lit);
      canvas.drawCircle(Offset(3.5 + column * 7, 3.5 + (j ~/ 8) * 7), 1.5, p);
    }
  }

  @override
  bool shouldRepaint(_TaskDotsPainter old) =>
      old.progress != progress ||
      old.phase != phase ||
      old.measured != measured ||
      old.color != color;
}

class _TaskGlyphPainter extends CustomPainter {
  _TaskGlyphPainter(this.state, this.color);
  final DetentTaskState state;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 32-unit square, fitted and centred in the box.
    final unit = math.min(size.width, size.height) / 32;
    canvas.save();
    canvas.translate(
      (size.width - 32 * unit) / 2,
      (size.height - 32 * unit) / 2,
    );
    canvas.scale(unit);
    final p = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    switch (state) {
      case DetentTaskState.success:
        canvas.drawPath(
          Path()
            ..moveTo(7, 16)
            ..lineTo(13, 22)
            ..lineTo(26, 8),
          p,
        );
      case DetentTaskState.error:
        canvas.drawLine(const Offset(9, 9), const Offset(23, 23), p);
        canvas.drawLine(const Offset(23, 9), const Offset(9, 23), p);
      case DetentTaskState.canceled:
        canvas.drawLine(const Offset(7, 16), const Offset(25, 16), p);
      default:
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TaskGlyphPainter old) =>
      old.state != state || old.color != color;
}
