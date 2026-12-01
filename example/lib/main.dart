import 'package:detent_ui/detent_ui.dart';
import 'package:detent_ui_omarchy/detent_ui_omarchy.dart';
import 'package:flutter/widgets.dart';

import 'pages.dart';
import 'performance_probe.dart';

void main() => runApp(const DetentGallery());

/// The Detent UI gallery: foundations, components and screen patterns, one
/// page at a time, with the theme axes in the toolbar.
class DetentGallery extends StatefulWidget {
  const DetentGallery({super.key, this.initialPage = GalleryPage.color});

  final GalleryPage initialPage;

  @override
  State<DetentGallery> createState() => _DetentGalleryState();
}

class _DetentGalleryState extends State<DetentGallery> {
  late GalleryPage page = widget.initialPage;
  DetentThemeMode mode = DetentThemeMode.light;
  bool high = false, reduced = false;
  DetentDensity density = DetentDensity.standard;
  GalleryPerformanceProbe? _performanceProbe;

  /// Created only while the Omarchy toggle is on, so the gallery (and its
  /// tests) never touch the file system or leave polling timers by default.
  OmarchyThemeController? _omarchy;
  bool keepDetentAccent = false;

  /// The synced palette; it overrides Dark and High contrast while set.
  DetentPalette? get _omarchyPalette => _omarchy?.palette;

  @override
  void initState() {
    super.initState();
    if (const bool.fromEnvironment('DETENT_PERF')) {
      _performanceProbe = GalleryPerformanceProbe();
    }
  }

  @override
  void dispose() {
    _omarchy?.dispose();
    _performanceProbe?.dispose();
    super.dispose();
  }

  void _setOmarchy(bool enabled) {
    _omarchy?.dispose();
    _omarchy = null;
    if (enabled) {
      _omarchy = OmarchyThemeController(keepDetentAccent: keepDetentAccent)
        ..addListener(_onOmarchyChanged)
        ..start().then((_) => _onOmarchyChanged());
    }
    setState(() {});
  }

  void _onOmarchyChanged() {
    if (mounted) setState(() {});
  }

  String get _omarchyStatus {
    final controller = _omarchy;
    if (controller == null) return 'Omarchy off';
    final theme = controller.theme;
    if (theme != null) return 'Omarchy: ${theme.name ?? 'custom'}';
    return controller.resolvedLocation == null
        ? 'Omarchy not found'
        : 'Omarchy loading…';
  }

  void _open(GalleryPage next) => setState(() => page = next);

  @override
  Widget build(BuildContext context) {
    final synced = _omarchyPalette != null;
    return DetentApp(
      title: 'Detent UI Gallery',
      themeMode: mode,
      density: density,
      motion: reduced ? DetentMotion.reduced : DetentMotion.full,
      highContrast: high,
      palette: _omarchyPalette,
      home: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 760;
          return DetentAppShell(
            toolbar: DetentToolbar(
              children: [
                const Text(
                  'Detent UI',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 16),
                DetentToggleButton(
                  label: 'Dark',
                  icon: FLucideIcons.moon,
                  value: mode == DetentThemeMode.dark,
                  onChanged: synced
                      ? null
                      : (v) => setState(
                          () => mode = v
                              ? DetentThemeMode.dark
                              : DetentThemeMode.light,
                        ),
                ),
                DetentToggleButton(
                  label: 'High contrast',
                  icon: FLucideIcons.contrast,
                  value: high,
                  onChanged: synced ? null : (v) => setState(() => high = v),
                ),
                DetentToggleButton(
                  label: 'Reduced motion',
                  value: reduced,
                  onChanged: (v) => setState(() => reduced = v),
                ),
                DetentToggleButton(
                  label: 'Omarchy',
                  value: _omarchy != null,
                  onChanged: _setOmarchy,
                ),
                DetentToggleButton(
                  label: 'Keep Detent accent',
                  value: keepDetentAccent,
                  onChanged: _omarchy == null
                      ? null
                      : (v) => setState(() {
                          keepDetentAccent = v;
                          _omarchy!.keepDetentAccent = v;
                        }),
                ),
                DetentDropdownMenu(
                  label: density.name,
                  items: [
                    for (final d in DetentDensity.values)
                      DetentMenuItem(
                        label: d.name,
                        checked: d == density,
                        onPressed: () => setState(() => density = d),
                      ),
                  ],
                ),
              ],
            ),
            navigation: compact
                ? null
                : GalleryNavigation(page: page, onChanged: _open),
            body: GalleryBody(page: page, onChanged: _open, compact: compact),
            statusBar: DetentStatusBar(
              children: [
                Expanded(
                  child: Text(
                    '${page.part.title} / ${page.title}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(_omarchyStatus),
                const SizedBox(width: 16),
                const Text('0.9.0'),
              ],
            ),
          );
        },
      ),
    );
  }
}
