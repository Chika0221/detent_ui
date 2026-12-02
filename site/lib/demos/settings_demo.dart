import 'package:detent_gallery/patterns/settings_pattern.dart';
import 'package:flutter/widgets.dart';

import 'demo_canvas.dart';

/// The settings form pattern (DESIGN_SYSTEM.md §10.2), taken as-is from the
/// gallery.
class SettingsDemo extends StatelessWidget {
  const SettingsDemo({super.key});

  @override
  Widget build(BuildContext context) =>
      const DemoCanvas(child: SettingsWindow());
}
