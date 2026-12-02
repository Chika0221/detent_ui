import 'dart:ui' show FlutterView;

import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import 'bridge.dart';
import 'demos/hero_demo.dart';
import 'demos/settings_demo.dart';
import 'demos/themes_demo.dart';

/// Runs in multi-view mode: `web/flutter_bootstrap.js` adds one view for each
/// `<div data-demo="...">` on the page and passes the demo name as initial
/// data. Every view shares the page's theme switches through [SiteBridge].
void main() {
  final bridge = SiteBridge()..install();
  runWidget(
    MultiViewApp(
      viewBuilder: (context, view) =>
          DemoView(bridge: bridge, demo: SiteBridge.demoOf(view)),
    ),
  );
}

/// Builds one [View] for every [FlutterView] the page has added.
class MultiViewApp extends StatefulWidget {
  const MultiViewApp({super.key, required this.viewBuilder});

  final Widget Function(BuildContext context, FlutterView view) viewBuilder;

  @override
  State<MultiViewApp> createState() => _MultiViewAppState();
}

class _MultiViewAppState extends State<MultiViewApp>
    with WidgetsBindingObserver {
  final _views = <int, Widget>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Views are added and removed by the page, which shows up here as a
  /// metrics change.
  @override
  void didChangeMetrics() => setState(_sync);

  void _sync() {
    final current = {
      for (final view in WidgetsBinding.instance.platformDispatcher.views)
        view.viewId: view,
    };
    _views.removeWhere((id, _) => !current.containsKey(id));
    for (final MapEntry(key: id, value: view) in current.entries) {
      _views.putIfAbsent(
        id,
        () => View(
          key: ValueKey(id),
          view: view,
          child: Builder(builder: (context) => widget.viewBuilder(context, view)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      ViewCollection(views: _views.values.toList(growable: false));
}

/// One demo, themed by the page's switches.
class DemoView extends StatelessWidget {
  const DemoView({super.key, required this.bridge, required this.demo});

  final SiteBridge bridge;
  final String demo;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: bridge.settings,
    builder: (context, s, _) => DetentApp(
      title: 'Detent UI',
      themeMode: s.dark ? DetentThemeMode.dark : DetentThemeMode.light,
      highContrast: s.highContrast,
      motion: s.reducedMotion ? DetentMotion.reduced : DetentMotion.full,
      home: switch (demo) {
        'hero' => const HeroDemo(),
        'themes' => const ThemesDemo(),
        'settings' => const SettingsDemo(),
        _ => Center(child: Text('Unknown demo: $demo')),
      },
    ),
  );
}
