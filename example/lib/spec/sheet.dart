import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

/// The spec-sheet vocabulary every gallery page is built from
/// (DESIGN_SYSTEM.md §5.7): rules and engraved labels instead of filled
/// cards, so only the controls themselves carry depth.

/// One gallery page: a quiet spec line, one large heading and a lead, then
/// the groups below a 2px rule.
class SpecPage extends StatelessWidget {
  const SpecPage({
    super.key,
    required this.part,
    required this.number,
    required this.title,
    required this.lead,
    required this.children,
  });

  final String part;
  final int number;
  final String title;
  final String lead;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'DETENT UI  /  $part  /  ${number.toString().padLeft(2, '0')}',
          style: t.textTheme.label.copyWith(color: t.muted),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: t.textTheme.page.copyWith(
            fontSize: DetentTokens.primitive_typeSize_display,
            height: 1.1,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(lead, style: t.textTheme.body.copyWith(color: t.muted)),
        ),
        const SizedBox(height: 32),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.ink, width: 2)),
          ),
          child: const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 32),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 56,
          children: children,
        ),
      ],
    );
  }
}

/// A titled group of cells laid out in even columns from the width.
class SpecGroup extends StatelessWidget {
  const SpecGroup({
    super.key,
    required this.title,
    this.lead,
    required this.children,
    this.minCellWidth = 300,
    this.maxColumns = 3,
  });

  final String title;
  final String? lead;
  final List<Widget> children;
  final double minCellWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // A small square marker, like a printed index tab.
            SizedBox.square(dimension: 6, child: ColoredBox(color: t.ink)),
            const SizedBox(width: 8),
            Flexible(child: Text(title, style: t.textTheme.componentTitle)),
          ],
        ),
        if (lead != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              lead!,
              style: t.textTheme.caption.copyWith(color: t.muted),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SpecGrid(
          minCellWidth: minCellWidth,
          maxColumns: maxColumns,
          children: children,
        ),
      ],
    );
  }
}

/// Even columns from the available width.
class SpecGrid extends StatelessWidget {
  const SpecGrid({
    super.key,
    required this.children,
    this.minCellWidth = 300,
    this.maxColumns = 3,
    this.gap = 24,
  });

  final List<Widget> children;
  final double minCellWidth;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = ((box.maxWidth + gap) / (minCellWidth + gap))
          .floor()
          .clamp(1, maxColumns);
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: 32,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// One cell under a 1px rule: an engraved name with its catalogue number at
/// the right, the live example, then (optionally) the states held still.
class SpecCell extends StatelessWidget {
  const SpecCell({
    super.key,
    required this.label,
    this.id,
    this.tag,
    required this.example,
    this.states = const [],
    this.note,
    this.height,
  });

  /// The component number, shown as `C01`.
  final int? id;

  /// A free tag at the right edge when there is no number.
  final String? tag;
  final String label;

  /// The live example, placed under the name.
  final Widget example;
  final List<Widget> states;
  final String? note;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final end =
        tag ?? (id == null ? null : 'C${id!.toString().padLeft(2, '0')}');
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.controlBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(label, style: t.textTheme.label)),
                if (end != null)
                  Text(end, style: t.textTheme.label.copyWith(color: t.muted)),
              ],
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.topLeft,
              child: height == null
                  ? example
                  : SizedBox(height: height, child: example),
            ),
            if (states.isNotEmpty) ...[
              const SizedBox(height: 20),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.border)),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(spacing: 20, runSpacing: 16, children: states),
                ),
              ),
            ],
            if (note != null) ...[
              const SizedBox(height: 12),
              Text(note!, style: t.textTheme.caption.copyWith(color: t.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

/// A state held still, with its name engraved underneath.
class Specimen extends StatelessWidget {
  const Specimen(this.caption, this.child, {super.key});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        child,
        Text(caption, style: t.textTheme.caption.copyWith(color: t.muted)),
      ],
    );
  }
}

/// A rule that is not followed, with what to use instead.
class SpecDont extends StatelessWidget {
  const SpecDont(this.label, this.reason, this.instead, {super.key});

  final String label, reason, instead;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.controlBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(label, style: t.textTheme.label)),
                Text(
                  '使わない',
                  style: t.textTheme.label.copyWith(color: t.danger),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(reason, style: t.textTheme.caption.copyWith(color: t.ink)),
            const SizedBox(height: 4),
            Text(
              '→ $instead',
              style: t.textTheme.caption.copyWith(color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// A plain ruled table of short strings, header row first.
class SpecTable extends StatelessWidget {
  const SpecTable({super.key, required this.rows, this.widths});

  final List<List<String>> rows;
  final Map<int, TableColumnWidth>? widths;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Table(
      columnWidths: widths,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final (i, row) in rows.indexed)
          TableRow(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: i == 0 ? t.controlBorder : t.border),
              ),
            ),
            children: [
              for (final cell in row)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: Text(
                    cell,
                    style: i == 0
                        ? t.textTheme.label.copyWith(color: t.muted)
                        : t.textTheme.caption.copyWith(color: t.ink),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// A miniature window: framed so it reads as an example, not the page.
class SpecWindow extends StatelessWidget {
  const SpecWindow({super.key, required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final framed = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: t.controlBorder),
        borderRadius: BorderRadius.circular(DetentRadius.panel),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DetentRadius.panel),
        child: ColoredBox(color: t.canvas, child: child),
      ),
    );
    return height == null ? framed : SizedBox(height: height, child: framed);
  }
}

/// Short placeholder lines for miniatures.
class SpecLines extends StatelessWidget {
  const SpecLines({super.key, this.widths = const [.8, .5, .65]});

  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final f in widths)
          FractionallySizedBox(
            widthFactor: f,
            child: SizedBox(height: 6, child: ColoredBox(color: t.border)),
          ),
      ],
    );
  }
}

/// `#RRGGBB` for a color.
String hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// WCAG contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + .05) / (lo + .05);
}

/// The shared toast used by examples that need "something happened".
void showSaved(BuildContext context, [String message = '変更を保存しました']) =>
    DetentToast.show(
      context,
      message: message,
      actionLabel: '元に戻す',
      onAction: () {},
    );
