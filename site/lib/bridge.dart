import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' show FlutterView;
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';

/// The page-wide switches, owned by the HTML page.
@immutable
class SiteSettings {
  const SiteSettings({
    this.dark = false,
    this.highContrast = false,
    this.reducedMotion = false,
  });

  final bool dark, highContrast, reducedMotion;
}

/// `{dark, highContrast, reducedMotion}` as the page sends it.
extension type _JsSettings._(JSObject _) implements JSObject {
  external bool? get dark;
  external bool? get highContrast;
  external bool? get reducedMotion;
}

/// The initial data `flutter_bootstrap.js` passes to `app.addView`.
extension type _JsViewData._(JSObject _) implements JSObject {
  external String? get demo;
}

/// Connects the HTML page and the Flutter views.
///
/// The page keeps its settings in `window.detentSettings` and calls
/// `window.detentApplySettings(settings)` whenever they change.
class SiteBridge {
  final settings = ValueNotifier(const SiteSettings());

  void install() {
    final initial = globalContext.getProperty<JSObject?>('detentSettings'.toJS);
    if (initial != null) _apply(initial as _JsSettings);
    globalContext.setProperty(
      'detentApplySettings'.toJS,
      ((JSObject s) => _apply(s as _JsSettings)).toJS,
    );
  }

  void _apply(_JsSettings s) => settings.value = SiteSettings(
    dark: s.dark ?? false,
    highContrast: s.highContrast ?? false,
    reducedMotion: s.reducedMotion ?? false,
  );

  static String demoOf(FlutterView view) {
    final data = ui_web.views.getInitialData(view.viewId);
    if (data == null) return '';
    return (data as _JsViewData).demo ?? '';
  }
}
