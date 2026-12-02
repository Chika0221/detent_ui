import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

/// Paints the theme's canvas behind a demo so the view blends into the page,
/// whose background uses the same token.
class DemoCanvas extends StatelessWidget {
  const DemoCanvas({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(4),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: DetentTheme.of(context).canvas,
    child: Padding(padding: padding, child: child),
  );
}
