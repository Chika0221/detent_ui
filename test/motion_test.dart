import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detent_ui/detent_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('transition times come from tokens and drop to 0 when reduced', (
    t,
  ) async {
    expect(DetentDuration.press, const Duration(milliseconds: 60));
    expect(DetentDuration.hover, const Duration(milliseconds: 90));
    expect(DetentDuration.release, const Duration(milliseconds: 120));
    expect(DetentDuration.selection, const Duration(milliseconds: 160));
    expect(DetentDuration.overlay, const Duration(milliseconds: 140));
    expect(DetentDuration.complete, const Duration(milliseconds: 220));
    List<double> points(Cubic c) => [c.a, c.b, c.c, c.d];
    expect(points(DetentEasing.standard), [.2, 0, .2, 1]);
    expect(points(DetentEasing.exit), [.4, 0, 1, 1]);
    late BuildContext context;
    await t.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    const full = DetentThemeData(motion: DetentMotion.full);
    const reduced = DetentThemeData(motion: DetentMotion.reduced);
    expect(
      full.motionDuration(context, DetentDuration.selection),
      DetentDuration.selection,
    );
    expect(
      reduced.motionDuration(context, DetentDuration.selection),
      Duration.zero,
    );
  });
  testWidgets('switch moves and reverses mid-transition', (t) async {
    var value = false;
    await t.pumpWidget(
      DetentApp(
        home: DetentBox(
          body: Center(
            child: StatefulBuilder(
              builder: (ctx, set) => DetentSwitch(
                value: value,
                onChanged: (v) => set(() => value = v),
              ),
            ),
          ),
        ),
      ),
    );
    double position() =>
        ((t
                        .widget<CustomPaint>(
                          find.descendant(
                            of: find.byType(DetentSwitch),
                            matching: find.byType(CustomPaint),
                          ),
                        )
                        .painter
                    as dynamic)
                .selectionValue
            as double);
    expect(position(), 0);
    await t.tap(find.byType(DetentSwitch));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final mid = position();
    expect(mid, greaterThan(0));
    expect(mid, lessThan(1));
    await t.tap(find.byType(DetentSwitch));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    expect(position(), lessThan(mid));
    await t.pumpAndSettle();
    expect(position(), 0);
  });
  testWidgets('controls retain keyboard activation beside a running loop', (
    t,
  ) async {
    var calls = 0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await t.pumpWidget(
      DetentApp(
        motion: DetentMotion.full,
        home: DetentBox(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DetentButton(
                  label: '保存',
                  focusNode: focus,
                  onPressed: () => calls++,
                ),
                DetentSwitch(value: true, onChanged: (_) {}),
                const DetentProgress(variant: DetentProgressVariant.circular),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<DetentSwitch>(find.byType(DetentSwitch)).value, true);
    expect(
      find.byWidgetPredicate(
        (w) => [
          'Material',
          'MaterialApp',
          'Scaffold',
          'TextField',
          'Theme',
        ].contains(w.runtimeType.toString()),
      ),
      findsNothing,
    );
    await t.tap(find.text('保存'));
    await t.pump();
    expect(calls, 1);
    await t.sendKeyDownEvent(LogicalKeyboardKey.space);
    await t.pump(const Duration(milliseconds: 80));
    expect(calls, 1);
    await t.sendKeyUpEvent(LogicalKeyboardKey.space);
    await t.pump();
    expect(calls, 2);
    await t.sendKeyDownEvent(LogicalKeyboardKey.space);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.sendKeyUpEvent(LogicalKeyboardKey.space);
    await t.pump();
    expect(calls, 2);
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });
  testWidgets('segmented control lights the lamp of the chosen option', (
    t,
  ) async {
    var value = 0;
    await t.pumpWidget(
      DetentApp(
        home: DetentBox(
          body: Center(
            child: SizedBox(
              width: 500,
              child: StatefulBuilder(
                builder: (ctx, set) => DetentSegmentedControl(
                  options: const [DetentOption(0, '一覧'), DetentOption(1, '比較')],
                  value: value,
                  onChanged: (v) => set(() => value = v),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    List<bool> lamps() => t
        .widgetList<DetentSelectionLamp>(find.byType(DetentSelectionLamp))
        .map((l) => l.lit)
        .toList();
    expect(lamps(), [true, false]);
    await t.tap(find.text('比較'));
    await t.pumpAndSettle();
    expect(lamps(), [false, true]);
  });
  testWidgets('motion policy and visibility pause processing loops', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget host(DetentMotion motion) => DetentApp(
      motion: motion,
      home: DetentBox(
        body: SingleChildScrollView(
          controller: scroll,
          child: const Column(
            children: [
              DetentProgress(variant: DetentProgressVariant.circular),
              SizedBox(height: 1500),
            ],
          ),
        ),
      ),
    );
    int frames() => t.binding.transientCallbackCount;
    await t.pumpWidget(host(DetentMotion.full));
    await t.pump();
    expect(frames(), greaterThan(0));
    // Let the scroll's own brief animation settle; a loop never would.
    scroll.jumpTo(1000);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(frames(), 0);
    scroll.jumpTo(0);
    await t.pump();
    await t.pump();
    expect(frames(), greaterThan(0));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    expect(frames(), 0);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(frames(), greaterThan(0));
    await t.pumpWidget(host(DetentMotion.reduced));
    await t.pump();
    expect(frames(), 0);
    expect(find.byType(DetentProgress), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });
  testWidgets(
    'native switch focus and state survive switching to reduced motion',
    (t) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      bool value = false;
      Widget host(bool reduced) => DetentApp(
        motion: reduced ? DetentMotion.reduced : DetentMotion.full,
        home: DetentBox(
          body: StatefulBuilder(
            builder: (ctx, set) => DetentSwitch(
              focusNode: focus,
              value: value,
              onChanged: (v) => set(() => value = v),
            ),
          ),
        ),
      );
      await t.pumpWidget(host(false));
      focus.requestFocus();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump();
      expect(value, true);
      await t.pumpWidget(host(true));
      await t.pump();
      expect(focus.hasFocus, true);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump();
      expect(value, false);
    },
  );
  testWidgets('processing loops keep their values and settle when inactive', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(600, 400);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final (name, busy, still) in [
      (
        'TaskStatus',
        const DetentTaskStatus(
          state: DetentTaskState.running,
          label: '書き出し',
          progress: .68,
        ),
        const DetentTaskStatus(
          state: DetentTaskState.idle,
          label: '書き出し',
          progress: .68,
        ),
      ),
      (
        'Meter',
        const DetentMeter(value: 68),
        const DetentMeter(value: 68, active: false),
      ),
      (
        'Progress',
        const DetentProgress(value: .68),
        const DetentProgress(value: 1),
      ),
    ]) {
      final boundary = GlobalKey();
      Widget host(Widget child) => DetentApp(
        motion: DetentMotion.full,
        home: DetentBox(
          body: Center(
            child: RepaintBoundary(
              key: boundary,
              child: SizedBox(width: 400, child: child),
            ),
          ),
        ),
      );
      Future<List<int>> pixels() async => (await t.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List().toList();
      }))!;
      await t.pumpWidget(host(busy));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      final first = await pixels();
      await t.pump(const Duration(milliseconds: 400));
      expect(await pixels(), isNot(equals(first)), reason: name);
      if (name == 'TaskStatus') expect(find.text('68%'), findsOneWidget);
      await t.pumpWidget(host(still));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(t.binding.transientCallbackCount, 0, reason: '$name stopped');
      final stopped = await pixels();
      await t.pump(const Duration(milliseconds: 400));
      expect(await pixels(), equals(stopped), reason: '$name stopped');
    }
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('a running loop does not repaint a static neighbour', (t) async {
    var paints = 0;
    await t.pumpWidget(
      DetentApp(
        motion: DetentMotion.full,
        home: DetentBox(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DetentProgress(variant: DetentProgressVariant.circular),
                _PaintProbe(
                  onPaint: () => paints++,
                  child: const Text('Static neighbour'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    paints = 0;
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    debugPrint(
      'DETENT_PERF staticNeighbourPaints=$paints for 12 animated frames',
    );
    expect(paints, 0);
  });
}

class _PaintProbe extends SingleChildRenderObjectWidget {
  const _PaintProbe({required this.onPaint, required super.child});
  final VoidCallback onPaint;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _PaintCounter(onPaint);
  @override
  void updateRenderObject(BuildContext context, _PaintCounter renderObject) {
    renderObject.onPaint = onPaint;
  }
}

class _PaintCounter extends RenderProxyBox {
  _PaintCounter(this.onPaint);
  VoidCallback onPaint;
  @override
  void paint(PaintingContext context, Offset offset) {
    onPaint();
    super.paint(context, offset);
  }
}
