import '../foundation/primitives.dart';

import 'package:flutter/services.dart';
import 'package:forui_lucide/forui_lucide.dart';
import 'package:intl/intl.dart';

import '../controls/controls.dart';

class DetentTextField extends StatefulWidget {
  const DetentTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.hintText,
    this.prefix,
    this.suffix,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.errorText,
    this.semanticLabel,
    this.keyboardType,
    this.inputFormatters,
    this.onTap,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final String? hintText, errorText, semanticLabel;
  final Widget? prefix, suffix;
  final bool enabled, readOnly, autofocus, obscureText;
  final int? maxLines, minLines, maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  @override
  State<DetentTextField> createState() => _DetentTextFieldState();
}

class _DetentTextFieldState extends State<DetentTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  GlobalKey<EditableTextState> get editableTextKey => edit;
  @override
  bool get forcePressEnabled => false;
  @override
  bool get selectionEnabled => widget.enabled && !widget.readOnly;
  late final selectionGestures = TextSelectionGestureDetectorBuilder(
    delegate: this,
  );
  final own = TextEditingController(), ownFocus = FocusNode();
  final edit = GlobalKey<EditableTextState>();
  TextEditingController get controller => widget.controller ?? own;
  FocusNode get focus => widget.focusNode ?? ownFocus;
  @override
  void dispose() {
    own.dispose();
    ownFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget, t = DetentTheme.of(context);
    return Semantics(
      label: w.semanticLabel,
      enabled: w.enabled,
      child: ListenableBuilder(
        listenable: Listenable.merge([controller, focus]),
        builder: (ctx, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFieldTapRegion(
              child: Focus(
                descendantsAreFocusable: w.enabled,
                canRequestFocus: false,
                skipTraversal: true,
                child: IgnorePointer(
                  ignoring: !w.enabled,
                  child: Listener(
                    onPointerDown: (e) {
                      if ((e.buttons & 1) != 0) {
                        focus.requestFocus();
                      }
                    },
                    child: selectionGestures.buildGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        constraints: BoxConstraints(minHeight: t.controlHeight),
                        padding: EdgeInsets.symmetric(
                          // The 2px focus border replaces 1px of padding so the
                          // text does not move.
                          horizontal: focus.hasFocus
                              ? DetentSpace.controlInline - 1
                              : DetentSpace.controlInline,
                          vertical: focus.hasFocus ? 4 : 5,
                        ),
                        decoration: BoxDecoration(
                          color: t.raised,
                          borderRadius: BorderRadius.circular(
                            DetentRadius.control,
                          ),
                          border: Border.all(
                            color: w.errorText != null
                                ? t.danger
                                : focus.hasFocus
                                ? t.focus
                                : t.controlBorder,
                            width: focus.hasFocus ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (w.prefix != null) ...[
                              w.prefix!,
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Listener(
                                onPointerDown: (e) {
                                  if ((e.buttons & 1) != 0) w.onTap?.call();
                                },
                                child: Stack(
                                  alignment: w.maxLines == 1
                                      ? AlignmentDirectional.centerStart
                                      : AlignmentDirectional.topStart,
                                  children: [
                                    if (controller.text.isEmpty &&
                                        w.hintText != null)
                                      IgnorePointer(
                                        child: Text(
                                          w.hintText!,
                                          style: t.textTheme.body.copyWith(
                                            color: t.muted,
                                          ),
                                        ),
                                      ),
                                    EditableText(
                                      key: edit,
                                      controller: controller,
                                      focusNode: focus,
                                      autofocus: w.autofocus,
                                      rendererIgnoresPointer: true,
                                      style: t.textTheme.body,
                                      cursorColor: t.ink,
                                      backgroundCursorColor: t.border,
                                      selectionColor: t.accent.withValues(
                                        alpha: .35,
                                      ),
                                      readOnly: w.readOnly || !w.enabled,
                                      showCursor: !w.readOnly && w.enabled,
                                      enableInteractiveSelection: !w.readOnly,
                                      obscureText: w.obscureText,
                                      maxLines: w.maxLines,
                                      minLines: w.minLines,
                                      keyboardType: w.keyboardType,
                                      textInputAction: w.maxLines == 1
                                          ? TextInputAction.done
                                          : TextInputAction.newline,
                                      inputFormatters: [
                                        ...?w.inputFormatters,
                                        if (w.maxLength != null)
                                          LengthLimitingTextInputFormatter(
                                            w.maxLength,
                                          ),
                                      ],
                                      onChanged: w.onChanged,
                                      onSubmitted: w.onSubmitted,
                                      onTapOutside: (_) => focus.unfocus(),
                                      contextMenuBuilder: (ctx, state) => CustomSingleChildLayout(
                                        delegate:
                                            TextSelectionToolbarLayoutDelegate(
                                              anchorAbove: state
                                                  .contextMenuAnchors
                                                  .primaryAnchor,
                                              anchorBelow:
                                                  state
                                                      .contextMenuAnchors
                                                      .secondaryAnchor ??
                                                  state
                                                      .contextMenuAnchors
                                                      .primaryAnchor,
                                            ),
                                        // A floating plate: outlined, no
                                        // shadow (DESIGN_SYSTEM.md §5.11).
                                        child: DetentSurface(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              DetentRadius.menu,
                                            ),
                                            side: BorderSide(
                                              color: DetentTheme.of(ctx)
                                                  .controlBorder,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                for (final item
                                                    in state
                                                        .contextMenuButtonItems)
                                                  DetentPlainButton(
                                                    onPressed: item.onPressed,
                                                    child: Text(
                                                      item.label ??
                                                          switch (item.type) {
                                                            ContextMenuButtonType
                                                                .cut =>
                                                              '切り取り',
                                                            ContextMenuButtonType
                                                                .copy =>
                                                              'コピー',
                                                            ContextMenuButtonType
                                                                .paste =>
                                                              '貼り付け',
                                                            ContextMenuButtonType
                                                                .selectAll =>
                                                              'すべて選択',
                                                            _ => '操作',
                                                          },
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (w.suffix != null) ...[
                              const SizedBox(width: 8),
                              w.suffix!,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (w.errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(w.errorText!, style: TextStyle(color: t.danger)),
                ),
              ),
            if (w.maxLength != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  '${controller.text.characters.length} / ${w.maxLength}',
                  style: t.textTheme.caption.copyWith(color: t.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DetentTextArea extends StatelessWidget {
  const DetentTextArea({
    super.key,
    this.controller,
    this.onChanged,
    this.hintText,
    this.maxLength,
    this.minLines = 6,
    this.maxLines = 8,
    this.readOnly = false,
  });
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hintText;
  final int? maxLength;
  final int minLines, maxLines;
  final bool readOnly;
  @override
  Widget build(BuildContext context) => DetentTextField(
    controller: controller,
    onChanged: onChanged,
    hintText: hintText,
    maxLength: maxLength,
    minLines: minLines,
    maxLines: maxLines,
    readOnly: readOnly,
  );
}

class DetentSearchField extends StatefulWidget {
  const DetentSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hintText = '検索',
    this.shortcut,
  });
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged, onSubmitted;
  final String hintText;
  final String? shortcut;
  @override
  State<DetentSearchField> createState() => _DetentSearchFieldState();
}

class _DetentSearchFieldState extends State<DetentSearchField> {
  late TextEditingController _own;
  TextEditingController get c => widget.controller ?? _own;
  @override
  void initState() {
    super.initState();
    _own = TextEditingController();
  }

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: c,
        builder: (context, value, _) => DetentTextField(
          controller: c,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          hintText: widget.hintText,
          semanticLabel: widget.hintText,
          prefix: const Icon(FLucideIcons.search),
          suffix: value.text.isNotEmpty
              ? DetentIconAction(
                  tooltip: '検索をクリア',
                  icon: const Icon(FLucideIcons.x),
                  onPressed: () {
                    c.clear();
                    widget.onChanged?.call('');
                  },
                )
              : widget.shortcut == null
              ? null
              : Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    widget.shortcut!,
                    style: DetentTheme.of(context).textTheme.caption,
                  ),
                ),
        ),
      );
}

class DetentSelect<T> extends StatelessWidget {
  const DetentSelect({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.hintText,
  });
  final List<DetentOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? hintText;
  @override
  Widget build(BuildContext context) => _DetentOptionPicker<T>(
    options: options,
    value: value,
    editable: false,
    enabled: onChanged != null,
    onPick: onChanged,
    hintText: hintText ?? '選択してください',
  );
}

class DetentComboBox<T extends Object> extends StatelessWidget {
  const DetentComboBox({
    super.key,
    required this.options,
    this.onSelected,
    this.onChanged,
    this.initialText = '',
    this.loading = false,
    this.hintText = '選択または入力',
  });
  final List<DetentOption<T>> options;
  final ValueChanged<T>? onSelected;
  final ValueChanged<String>? onChanged;
  final String initialText, hintText;
  final bool loading;
  @override
  Widget build(BuildContext context) => _DetentOptionPicker<T>(
    options: options,
    editable: true,
    initialText: initialText,
    loading: loading,
    hintText: hintText,
    onPick: onSelected,
    onChanged: onChanged,
  );
}

/// Both controls share their anchor, field decoration, list and row states.
/// A Select has a host-owned value; a ComboBox retains native text editing.
class _DetentOptionPicker<T> extends StatefulWidget {
  const _DetentOptionPicker({
    required this.options,
    required this.editable,
    required this.hintText,
    this.enabled = true,
    this.value,
    this.onPick,
    this.onChanged,
    this.initialText = '',
    this.loading = false,
  });
  final List<DetentOption<T>> options;
  final bool editable, enabled, loading;
  final T? value;
  final ValueChanged<T>? onPick;
  final ValueChanged<String>? onChanged;
  final String hintText, initialText;
  @override
  State<_DetentOptionPicker<T>> createState() => _DetentOptionPickerState<T>();
}

class _DetentOptionPickerState<T> extends State<_DetentOptionPicker<T>> {
  final menu = DetentPopupController(),
      focus = FocusNode(),
      scroll = ScrollController();
  late final text = TextEditingController(
    text: widget.editable ? widget.initialText : selected?.label ?? '',
  );
  DetentOption<T>? picked;
  int highlighted = -1;
  DetentOption<T>? get selected {
    if (widget.editable) return picked?.label == text.text ? picked : null;
    for (final o in widget.options) {
      if (o.value == widget.value) return o;
    }
    return null;
  }

  List<DetentOption<T>> get candidates => widget.loading
      ? []
      : widget.options
            .where(
              (o) =>
                  !widget.editable ||
                  o.label.toLowerCase().contains(text.text.toLowerCase()),
            )
            .toList();
  @override
  void initState() {
    super.initState();
    focus.addListener(onFocus);
  }

  void onFocus() {
    if (!focus.hasFocus && menu.isOpen) menu.close();
  }

  @override
  void didUpdateWidget(_DetentOptionPicker<T> old) {
    super.didUpdateWidget(old);
    if (!widget.editable) {
      final label = selected?.label ?? '';
      if (text.text != label) text.text = label;
    }
    if (!widget.enabled && menu.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) menu.close();
      });
    }
    final rows = candidates;
    if (highlighted >= rows.length) {
      highlighted = rows.indexWhere((o) => o.enabled);
    }
  }

  @override
  void dispose() {
    focus.removeListener(onFocus);
    focus.dispose();
    text.dispose();
    scroll.dispose();
    super.dispose();
  }

  double rowHeight(BuildContext context) {
    final scaled = MediaQuery.textScalerOf(context).scale(14) * 1.5 + 8;
    final minimum = DetentTheme.of(context).controlHeight - 4;
    return scaled > minimum ? scaled : minimum;
  }

  void open() {
    if (!widget.enabled) return;
    final rows = candidates;
    final current = selected;
    highlighted = current == null
        ? -1
        : rows.indexWhere((o) => o.value == current.value && o.enabled);
    if (highlighted < 0) highlighted = rows.indexWhere((o) => o.enabled);
    focus.requestFocus();
    menu.open();
    reveal();
  }

  void reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients && highlighted >= 0) {
        final height = rowHeight(context),
            top = highlighted * rowHeight(context);
        final bottom = top + height,
            offset = scroll.offset,
            viewport = scroll.position.viewportDimension;
        if (top < offset) {
          scroll.jumpTo(top.clamp(0.0, scroll.position.maxScrollExtent));
        } else if (bottom > offset + viewport) {
          scroll.jumpTo(
            (bottom - viewport).clamp(0.0, scroll.position.maxScrollExtent),
          );
        }
      }
    });
  }

  void move(int direction, {bool boundary = false}) {
    final rows = candidates;
    if (rows.isEmpty) return;
    var next = boundary ? (direction > 0 ? rows.length - 1 : 0) : highlighted;
    for (var i = 0; i < rows.length; i++) {
      if (!boundary || i > 0) next = (next + direction) % rows.length;
      if (rows[next].enabled) {
        setState(() => highlighted = next);
        reveal();
        return;
      }
    }
  }

  void choose(DetentOption<T> option) {
    if (!widget.enabled || !option.enabled) return;
    if (widget.editable) {
      picked = option;
      text.value = TextEditingValue(
        text: option.label,
        selection: TextSelection.collapsed(offset: option.label.length),
      );
    }
    menu.close();
    focus.requestFocus();
    widget.onPick?.call(option.value);
  }

  KeyEventResult key(FocusNode node, KeyEvent event) {
    if (!widget.enabled ||
        event is KeyUpEvent ||
        (text.value.composing.isValid && !text.value.composing.isCollapsed)) {
      return KeyEventResult.ignored;
    }
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowUp) {
      if (menu.isOpen) {
        move(k == LogicalKeyboardKey.arrowDown ? 1 : -1);
      } else {
        open();
      }
      return KeyEventResult.handled;
    }
    if (menu.isOpen &&
        (k == LogicalKeyboardKey.home || k == LogicalKeyboardKey.end)) {
      move(k == LogicalKeyboardKey.end ? 1 : -1, boundary: true);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape && menu.isOpen) {
      menu.close();
      focus.requestFocus();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.tab) {
      if (menu.isOpen) menu.close();
      return KeyEventResult.ignored;
    }
    if (k == LogicalKeyboardKey.enter ||
        (!widget.editable && k == LogicalKeyboardKey.space)) {
      if (!menu.isOpen) {
        if (!widget.editable) {
          open();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      }
      final rows = candidates;
      if (highlighted >= 0 && highlighted < rows.length) {
        choose(rows[highlighted]);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = DetentTheme.of(context), rows = candidates;
    return LayoutBuilder(
      builder: (context, bounds) {
        final width = bounds.hasBoundedWidth ? bounds.maxWidth : 320.0;
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: key,
          child: DetentPopupAnchor(
            controller: menu,
            childFocusNode: focus,
            alignmentOffset: const Offset(0, 8),
            radius: DetentRadius.control,
            padding: EdgeInsets.zero,
            menuChildren: [
              TextFieldTapRegion(
                child: SizedBox(
                  width: width,
                  height: rows.isEmpty
                      ? rowHeight(context) + 16
                      : (rows.length * rowHeight(context) + 16).clamp(
                          0.0,
                          256.0,
                        ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: rows.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                widget.loading ? '読み込み中' : '候補がありません',
                                style: TextStyle(color: theme.muted),
                              ),
                            )
                          : RawScrollbar(
                              controller: scroll,
                              child: ListView.builder(
                                controller: scroll,
                                padding: EdgeInsets.zero,
                                itemExtent: rowHeight(context),
                                itemCount: rows.length,
                                itemBuilder: (context, i) {
                                  final option = rows[i],
                                      isSelected =
                                          selected?.value == option.value;
                                  return MouseRegion(
                                    onEnter: (_) {
                                      if (option.enabled) {
                                        setState(() => highlighted = i);
                                      }
                                    },
                                    child: ExcludeFocus(
                                      child: DetentTile(
                                        dense: true,
                                        lamp: true,
                                        enabled: option.enabled,
                                        selected: isSelected,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                        tileColor: highlighted == i
                                            ? theme.surface
                                            : theme.raised,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        title: DetentHint(
                                          message: option.label,
                                          excludeFromSemantics: true,
                                          child: Text(
                                            option.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: DetentTheme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                .copyWith(
                                                  color: option.enabled
                                                      ? theme.ink
                                                      : theme.muted,
                                                ),
                                          ),
                                        ),
                                        trailing: isSelected
                                            ? Icon(
                                                FLucideIcons.check,
                                                size: 16,
                                                color: theme.ink,
                                              )
                                            : const SizedBox(width: 16),
                                        onTap: option.enabled
                                            ? () => choose(option)
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
            builder: (context, controller, _) => DetentTextField(
              controller: text,
              focusNode: focus,
              enabled: widget.enabled,
              readOnly: !widget.editable,
              onTap: open,
              hintText: widget.hintText,
              onChanged: widget.editable
                  ? (value) {
                      picked = null;
                      highlighted = candidates.indexWhere((o) => o.enabled);
                      setState(() {});
                      if (!menu.isOpen) menu.open();
                      widget.onChanged?.call(value);
                    }
                  : null,
              suffix: DetentIconAction(
                tooltip: widget.loading ? '読み込み中' : '候補を表示',
                padding: const EdgeInsets.all(4),
                icon: Icon(
                  widget.loading
                      ? FLucideIcons.loader
                      : FLucideIcons.chevronDown,
                  size: 16,
                ),
                onPressed: widget.enabled
                    ? () {
                        if (controller.isOpen) {
                          controller.close();
                        } else {
                          open();
                        }
                      }
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}

class DetentFormField extends StatelessWidget {
  const DetentFormField({
    super.key,
    required this.label,
    required this.child,
    this.description,
    this.error,
    this.required = false,
  });
  final String label;
  final Widget child;
  final String? description, error;
  final bool required;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$label${required ? ' 必須' : ''}',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${required ? ' *' : ''}',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        child,
        if (description != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              description!,
              style: DetentTheme.of(context).textTheme.caption
                  .copyWith(color: DetentTheme.of(context).muted),
            ),
          ),
        // The error grows in and out so the fields below slide.
        DetentReveal(
          visible: error != null,
          child: error == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error!,
                      style: TextStyle(color: DetentTheme.of(context).danger),
                    ),
                  ),
                ),
        ),
      ],
    ),
  );
}

class DetentNumberStepper extends StatefulWidget {
  const DetentNumberStepper({
    super.key,
    required this.value,
    this.min = -double.infinity,
    this.max = double.infinity,
    this.step = 1,
    this.onChanged,
    this.unit = '',
    this.label = '値',
    this.locale,
    this.fractionDigits = 0,
  });
  final double value, min, max, step;
  final ValueChanged<double>? onChanged;
  final String unit, label;
  final String? locale;
  final int fractionDigits;
  @override
  State<DetentNumberStepper> createState() => _DetentNumberStepperState();
}

class _DetentNumberStepperState extends State<DetentNumberStepper> {
  final c = TextEditingController();
  final focus = FocusNode();
  String? error;
  NumberFormat get format => NumberFormat.decimalPattern(widget.locale)
    ..minimumFractionDigits = widget.fractionDigits
    ..maximumFractionDigits = widget.fractionDigits;
  void sync() {
    c.text = format.format(widget.value);
  }

  void commit() {
    try {
      final v = format.parse(c.text).toDouble();
      if (!v.isFinite || v < widget.min || v > widget.max) {
        setState(() => error = '${widget.min}〜${widget.max} の値を入力してください');
        return;
      }
      setState(() => error = null);
      widget.onChanged?.call(v);
      c.text = format.format(v);
    } on FormatException {
      setState(() => error = '数値を入力してください');
    }
  }

  @override
  void initState() {
    super.initState();
    sync();
    focus.addListener(() {
      if (!focus.hasFocus) commit();
    });
  }

  @override
  void didUpdateWidget(DetentNumberStepper old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value || old.locale != widget.locale) sync();
  }

  @override
  void dispose() {
    focus.dispose();
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: DetentTextField(
          controller: c,
          focusNode: focus,
          enabled: widget.onChanged != null,
          semanticLabel: widget.label,
          errorText: error,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          onSubmitted: (_) => commit(),
          suffix: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(widget.unit),
          ),
        ),
      ),
      const SizedBox(width: 8),
      DetentIconButton(
        icon: FLucideIcons.minus,
        tooltip: '${widget.label}を減らす',
        onPressed: widget.onChanged == null || widget.value <= widget.min
            ? null
            : () => widget.onChanged!(
                (widget.value - widget.step).clamp(widget.min, widget.max),
              ),
      ),
      DetentIconButton(
        icon: FLucideIcons.plus,
        tooltip: '${widget.label}を増やす',
        onPressed: widget.onChanged == null || widget.value >= widget.max
            ? null
            : () => widget.onChanged!(
                (widget.value + widget.step).clamp(widget.min, widget.max),
              ),
      ),
    ],
  );
}

@immutable
class DetentShortcut {
  const DetentShortcut(
    this.key, {
    this.control = false,
    this.meta = false,
    this.alt = false,
    this.shift = false,
  });
  final LogicalKeyboardKey key;
  final bool control, meta, alt, shift;
  SingleActivator get activator => SingleActivator(
    key,
    control: control,
    meta: meta,
    alt: alt,
    shift: shift,
  );
  String get label => [
    if (control) 'Ctrl',
    if (meta) 'Cmd',
    if (alt) 'Alt',
    if (shift) 'Shift',
    key.keyLabel,
  ].join(' + ');
}

class DetentShortcutRecorder extends StatefulWidget {
  const DetentShortcutRecorder({
    super.key,
    this.value,
    this.onChanged,
    this.conflict,
  });
  final DetentShortcut? value;
  final ValueChanged<DetentShortcut>? onChanged;
  final String? conflict;
  @override
  State<DetentShortcutRecorder> createState() => _DetentShortcutRecorderState();
}

class _DetentShortcutRecorderState extends State<DetentShortcutRecorder> {
  bool recording = false;
  final focus = FocusNode();
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: focus,
    onFocusChange: (v) {
      if (!v && recording) setState(() => recording = false);
    },
    onKeyEvent: (_, e) {
      if (!recording || e is! KeyDownEvent) return KeyEventResult.ignored;
      if (e.logicalKey == LogicalKeyboardKey.escape) {
        setState(() => recording = false);
        return KeyEventResult.handled;
      }
      if ([
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.controlRight,
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.shiftRight,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.altRight,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.metaRight,
      ].contains(e.logicalKey)) {
        return KeyEventResult.handled;
      }
      final hw = HardwareKeyboard.instance;
      widget.onChanged?.call(
        DetentShortcut(
          e.logicalKey,
          control: hw.isControlPressed,
          meta: hw.isMetaPressed,
          shift: hw.isShiftPressed,
          alt: hw.isAltPressed,
        ),
      );
      setState(() => recording = false);
      return KeyEventResult.handled;
    },
    child: DetentFormField(
      label: 'ショートカット',
      error: widget.conflict,
      // A REC lamp: lit and breathing while waiting for a key. The label
      // says the same in words, so the state never rests on the pulse.
      child: DetentButton(
        label: recording
            ? 'キーを押してください（Escで中止）'
            : widget.value?.label ?? '記録を開始',
        selected: recording,
        lampPulse: true,
        onPressed: widget.onChanged == null
            ? null
            : () {
                setState(() => recording = true);
                focus.requestFocus();
              },
      ),
    ),
  );
}
