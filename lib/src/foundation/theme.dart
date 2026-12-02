import 'package:flutter/widgets.dart';

import 'palette.dart';
import 'tokens.g.dart';

export 'palette.dart';

abstract final class DetentColors {
  static const transparent = Color(0x00000000),
      black = Color(0xFF000000),
      white = Color(0xFFFFFFFF);
}

enum DetentDensity { compact, standard, comfortable }

enum DetentMotion { system, full, reduced }

enum DetentThemeMode { light, dark, system }

/// Corner radii from `primitive.radius` (DESIGN_SYSTEM.md §5.3).
abstract final class DetentRadius {
  /// Small position marks, meter cells, and thin indicators.
  static const mark = DetentTokens.primitive_radius_mark;

  /// Buttons, inputs, list rows, and other controls.
  static const control = DetentTokens.primitive_radius_button;

  /// Menus, popovers, tooltips, and toasts.
  static const menu = DetentTokens.primitive_radius_menu;

  /// [DetentFrame]: the outline-only container (DESIGN_SYSTEM.md §5.11).
  static const frame = DetentTokens.primitive_radius_frame;

  /// Panels, cards, dialogs, and displays.
  static const panel = DetentTokens.primitive_radius_panel;

  /// The outer chassis of a device-like surface.
  static const chassis = DetentTokens.primitive_radius_shell;
}

Duration _ms(double value) => Duration(milliseconds: value.round());

/// Transition times from `primitive.duration` (DESIGN_SYSTEM.md §9).
/// Pass them through [DetentThemeData.motionDuration] so reduced motion
/// shows the final state at once.
abstract final class DetentDuration {
  /// A face sinking under the pointer or a held key.
  static final press = _ms(DetentTokens.primitive_duration_press);

  /// Surface and outline changes on hover.
  static final hover = _ms(DetentTokens.primitive_duration_hover);

  /// A face returning to rest from where it is.
  static final release = _ms(DetentTokens.primitive_duration_release);

  /// A selection, switch, lamp, or expand mechanism changing state.
  static final selection = _ms(DetentTokens.primitive_duration_selection);

  /// Menus, popovers, and dialogs appearing.
  static final overlay = _ms(DetentTokens.primitive_duration_overlay);

  /// Activity settling into a finished state.
  static final complete = _ms(DetentTokens.primitive_duration_complete);

  /// A [DetentJoinedFrames] cell budding out of its neighbour or folding
  /// back into it.
  static final join = _ms(DetentTokens.primitive_duration_join);
}

Cubic _cubic(List<double> v) => Cubic(v[0], v[1], v[2], v[3]);

/// Curves from `primitive.easing` (DESIGN_SYSTEM.md §9).
abstract final class DetentEasing {
  /// Every state change unless it is leaving the screen.
  static final standard = _cubic(DetentTokens.primitive_easing_standard);

  /// Something leaving: picks up speed and does not settle.
  static final exit = _cubic(DetentTokens.primitive_easing_exit);
}

/// Spacing from `primitive.space` and `component.*.button` (§5.3).
abstract final class DetentSpace {
  static const gap = 8.0;
  static const controlInline =
      DetentTokens.component_light_button_paddingInline;
  static const controlBlock = DetentTokens.component_light_button_paddingBlock;
  static const panel = 16.0;
  static const section = 24.0;
}

/// Type roles from DESIGN_SYSTEM.md §5.2. Manrope draws Latin and figures,
/// IBM Plex Sans JP draws Japanese.
@immutable
class DetentTypography {
  const DetentTypography(this.ink);
  final Color ink;

  /// Running text. 14 / 400.
  TextStyle get body => TextStyle(
    fontFamily: 'packages/detent_ui/Manrope',
    fontFamilyFallback: const ['packages/detent_ui/IBM Plex Sans JP'],
    fontSize: DetentTokens.primitive_typeSize_body,
    height: 1.5,
    color: ink,
  );

  /// Page heading. 32 / 600.
  TextStyle get page => body.copyWith(
    fontSize: DetentTokens.primitive_typeSize_page,
    fontWeight: FontWeight.w600,
    height: DetentTokens.primitive_lineHeight_heading,
  );

  /// Section heading. 20 / 500.
  TextStyle get section => body.copyWith(
    fontSize: DetentTokens.primitive_typeSize_section,
    fontWeight: FontWeight.w500,
    height: DetentTokens.primitive_lineHeight_heading,
  );

  /// Component and panel title. 14 / 600.
  TextStyle get componentTitle => body.copyWith(fontWeight: FontWeight.w600);

  /// Labels on buttons, tabs, and other controls. 14 / 500.
  TextStyle get control => body.copyWith(
    fontWeight: FontWeight.w500,
    height: DetentTokens.primitive_lineHeight_control,
  );

  /// Supporting text, units, and metadata. 12 / 400.
  TextStyle get caption => body.copyWith(
    fontSize: DetentTokens.primitive_typeSize_caption,
    height: DetentTokens.primitive_lineHeight_caption,
  );

  /// Engraved labels on panels and spec sheets: 12 / 600, slightly
  /// tracked, tabular figures. Keep to short names and numbers.
  TextStyle get label => caption.copyWith(
    fontWeight: FontWeight.w600,
    letterSpacing: .6,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Instrument values. 20 / 500 with tabular figures.
  TextStyle get readout => body.copyWith(
    fontSize: DetentTokens.primitive_typeSize_section,
    fontWeight: FontWeight.w500,
    height: DetentTokens.primitive_lineHeight_heading,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @Deprecated('Use body. Will be removed after 0.10.')
  TextStyle get bodyMedium => body;
  @Deprecated('Use caption. Will be removed after 0.10.')
  TextStyle get bodySmall => caption;
  @Deprecated('Use control. Will be removed after 0.10.')
  TextStyle get labelLarge => control;
  @Deprecated('Use section. Will be removed after 0.10.')
  TextStyle get sectionTitle => section;
  @Deprecated('Use page. Will be removed after 0.10.')
  TextStyle get title => page;
}

@immutable
class DetentThemeData {
  const DetentThemeData({
    this.brightness = Brightness.light,
    this.highContrast = false,
    this.density = DetentDensity.standard,
    this.motion = DetentMotion.system,
    this.palette,
  });
  final Brightness brightness;
  final bool highContrast;
  final DetentDensity density;
  final DetentMotion motion;

  /// Replaces the built-in colors (and [brightness]) when set.
  final DetentPalette? palette;
  bool get dark => (palette?.brightness ?? brightness) == Brightness.dark;
  double get controlHeight => switch (density) {
    DetentDensity.compact => 32,
    DetentDensity.standard => 40,
    DetentDensity.comfortable => 44,
  };
  DetentTypography get textTheme => DetentTypography(ink);
  Color _color(String role) =>
      palette?.role(role) ??
      detentPalettes[highContrast
          ? (dark ? 'highDark' : 'highLight')
          : (dark ? 'dark' : 'light')]![role]!;
  Color get canvas => _color('bg.canvas');
  Color get selectionSurface => _color('selection.surface');
  Color get selectionForeground => _color('selection.foreground');

  /// `bg.inset`: a recessed ground, such as the SegmentedControl board.
  Color get inset => _color('bg.inset');

  /// `state.hover`: hover and the transient keyboard highlight.
  Color get hover => _color('state.hover');
  Color get raised => _color('bg.raised');
  Color get display => _color('bg.display');
  Color get ink => _color('text.primary');
  Color get muted => _color('text.secondary');
  Color get inverse => _color('text.inverse');
  Color get border => _color('border.subtle');
  Color get controlBorder => _color('border.control');
  Color get accent => _color('action.primary');
  Color get accentHover => _color('action.primaryHover');
  Color get accentInk => _color('action.onPrimary');
  Color get focus => _color('focus.ring');
  Color get danger => _color('status.danger');
  Color get success => _color('status.success');
  Color get warning => _color('status.warning');
  Color get info => _color('status.info');
  Color get onDanger => _color('status.onDanger');
  bool reduceMotion(BuildContext context) =>
      motion == DetentMotion.reduced ||
      (motion == DetentMotion.system &&
          MediaQuery.disableAnimationsOf(context));

  /// [base], usually a [DetentDuration], or `motion.reduced.duration` when
  /// motion is reduced.
  Duration motionDuration(BuildContext context, Duration base) =>
      reduceMotion(context) ? _ms(DetentTokens.motion_reduced_duration) : base;

  @Deprecated(
    'Use motionDuration with a DetentDuration. '
    'Will be removed after 0.10.',
  )
  Duration duration(BuildContext context, [int milliseconds = 120]) =>
      motionDuration(context, Duration(milliseconds: milliseconds));
  DetentThemeData copyWith({
    Brightness? brightness,
    bool? highContrast,
    DetentDensity? density,
    DetentMotion? motion,
    DetentPalette? palette,
  }) => DetentThemeData(
    brightness: brightness ?? this.brightness,
    highContrast: highContrast ?? this.highContrast,
    density: density ?? this.density,
    motion: motion ?? this.motion,
    palette: palette ?? this.palette,
  );
}

class DetentTheme extends InheritedTheme {
  DetentTheme({super.key, required this.data, required Widget child})
    : super(
        child: DefaultTextStyle(
          style: data.textTheme.body,
          child: IconTheme(
            data: IconThemeData(color: data.ink, size: 16),
            child: child,
          ),
        ),
      );
  final DetentThemeData data;
  static DetentThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DetentTheme>()?.data ??
      DetentThemeData(
        brightness:
            MediaQuery.maybeOf(context)?.platformBrightness ?? Brightness.light,
        highContrast: MediaQuery.maybeOf(context)?.highContrast ?? false,
      );
  @override
  bool updateShouldNotify(DetentTheme oldWidget) => oldWidget.data != data;
  @override
  Widget wrap(BuildContext context, Widget child) =>
      DetentTheme(data: data, child: child);
}

/// Optional convenience host; every component also works in a plain WidgetsApp.
class DetentApp extends StatelessWidget {
  const DetentApp({
    super.key,
    required this.home,
    this.themeMode = DetentThemeMode.system,
    this.density = DetentDensity.standard,
    this.motion = DetentMotion.system,
    this.highContrast,
    this.palette,
    this.title = 'Detent',
  });
  final Widget home;
  final DetentThemeMode themeMode;
  final DetentDensity density;
  final DetentMotion motion;
  final bool? highContrast;

  /// Custom colors, e.g. from `detent_ui_omarchy`. When set, its brightness
  /// overrides [themeMode].
  final DetentPalette? palette;
  final String title;
  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: DetentTokens.primitive_color_yellow_base,
    title: title,
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (ctx, _, _) => builder(ctx),
      transitionDuration: Duration.zero,
    ),
    builder: (context, child) {
      final brightness =
          palette?.brightness ??
          switch (themeMode) {
            DetentThemeMode.light => Brightness.light,
            DetentThemeMode.dark => Brightness.dark,
            DetentThemeMode.system => MediaQuery.platformBrightnessOf(context),
          };
      return DetentTheme(
        data: DetentThemeData(
          brightness: brightness,
          highContrast: highContrast ?? MediaQuery.highContrastOf(context),
          density: density,
          motion: motion,
          palette: palette,
        ),
        child: child!,
      );
    },
    home: home,
  );
}

class DetentDivider extends StatelessWidget {
  const DetentDivider({super.key, this.vertical = false});
  final bool vertical;
  @override
  Widget build(BuildContext context) => vertical
      ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SizedBox(
            width: 1,
            child: ColoredBox(color: DetentTheme.of(context).border),
          ),
        )
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            height: 1,
            child: ColoredBox(color: DetentTheme.of(context).border),
          ),
        );
}

class DetentFocusRing extends StatelessWidget {
  const DetentFocusRing({
    super.key,
    required this.child,
    required this.focused,
    this.radius = DetentRadius.control,
  });
  final Widget child;
  final bool focused;
  final double radius;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius + 4),
      border: Border.all(
        color: focused
            ? DetentTheme.of(context).focus
            : DetentColors.transparent,
        width: 2,
      ),
    ),
    child: Padding(padding: const EdgeInsets.all(4), child: child),
  );
}

/// The bottom face of a key: its face colour sunk 35% toward black
/// (DESIGN_SYSTEM.md §5.13). It is always darker than the face, so a key reads
/// as lit from above in every theme, and a coloured key keeps its colour.
Color detentKeyBase(Color face) => Color.lerp(face, DetentColors.black, .35)!;

const detentPalettes = <String, Map<String, Color>>{
  'light': {
    'bg.canvas': DetentTokens.semantic_light_color_bg_canvas,
    'selection.surface': DetentTokens.semantic_light_color_selection_surface,
    'selection.foreground':
        DetentTokens.semantic_light_color_selection_foreground,
    'bg.inset': DetentTokens.semantic_light_color_bg_inset,
    'state.hover': DetentTokens.semantic_light_color_state_hover,
    'bg.raised': DetentTokens.semantic_light_color_bg_raised,
    'bg.display': DetentTokens.semantic_light_color_bg_display,
    'text.primary': DetentTokens.semantic_light_color_text_primary,
    'text.secondary': DetentTokens.semantic_light_color_text_secondary,
    'text.inverse': DetentTokens.semantic_light_color_text_inverse,
    'border.subtle': DetentTokens.semantic_light_color_border_subtle,
    'border.control': DetentTokens.semantic_light_color_border_control,
    'action.primary': DetentTokens.semantic_light_color_action_primary,
    'action.primaryHover':
        DetentTokens.semantic_light_color_action_primaryHover,
    'action.onPrimary': DetentTokens.semantic_light_color_action_onPrimary,
    'focus.ring': DetentTokens.semantic_light_color_focus_ring,
    'status.danger': DetentTokens.semantic_light_color_status_danger,
    'status.success': DetentTokens.semantic_light_color_status_success,
    'status.warning': DetentTokens.semantic_light_color_status_warning,
    'status.info': DetentTokens.semantic_light_color_status_info,
    'status.onDanger': DetentTokens.semantic_light_color_status_onDanger,
  },
  'dark': {
    'bg.canvas': DetentTokens.semantic_dark_color_bg_canvas,
    'selection.surface': DetentTokens.semantic_dark_color_selection_surface,
    'selection.foreground':
        DetentTokens.semantic_dark_color_selection_foreground,
    'bg.inset': DetentTokens.semantic_dark_color_bg_inset,
    'state.hover': DetentTokens.semantic_dark_color_state_hover,
    'bg.raised': DetentTokens.semantic_dark_color_bg_raised,
    'bg.display': DetentTokens.semantic_dark_color_bg_display,
    'text.primary': DetentTokens.semantic_dark_color_text_primary,
    'text.secondary': DetentTokens.semantic_dark_color_text_secondary,
    'text.inverse': DetentTokens.semantic_dark_color_text_inverse,
    'border.subtle': DetentTokens.semantic_dark_color_border_subtle,
    'border.control': DetentTokens.semantic_dark_color_border_control,
    'action.primary': DetentTokens.semantic_dark_color_action_primary,
    'action.primaryHover': DetentTokens.semantic_dark_color_action_primaryHover,
    'action.onPrimary': DetentTokens.semantic_dark_color_action_onPrimary,
    'focus.ring': DetentTokens.semantic_dark_color_focus_ring,
    'status.danger': DetentTokens.semantic_dark_color_status_danger,
    'status.success': DetentTokens.semantic_dark_color_status_success,
    'status.warning': DetentTokens.semantic_dark_color_status_warning,
    'status.info': DetentTokens.semantic_dark_color_status_info,
    'status.onDanger': DetentTokens.semantic_dark_color_status_onDanger,
  },
  'highLight': {
    'bg.canvas': DetentTokens.semantic_highLight_color_bg_canvas,
    'selection.surface':
        DetentTokens.semantic_highLight_color_selection_surface,
    'selection.foreground':
        DetentTokens.semantic_highLight_color_selection_foreground,
    'bg.inset': DetentTokens.semantic_highLight_color_bg_inset,
    'state.hover': DetentTokens.semantic_highLight_color_state_hover,
    'bg.raised': DetentTokens.semantic_highLight_color_bg_raised,
    'bg.display': DetentTokens.semantic_highLight_color_bg_display,
    'text.primary': DetentTokens.semantic_highLight_color_text_primary,
    'text.secondary': DetentTokens.semantic_highLight_color_text_secondary,
    'text.inverse': DetentTokens.semantic_highLight_color_text_inverse,
    'border.subtle': DetentTokens.semantic_highLight_color_border_subtle,
    'border.control': DetentTokens.semantic_highLight_color_border_control,
    'action.primary': DetentTokens.semantic_highLight_color_action_primary,
    'action.primaryHover':
        DetentTokens.semantic_highLight_color_action_primaryHover,
    'action.onPrimary': DetentTokens.semantic_highLight_color_action_onPrimary,
    'focus.ring': DetentTokens.semantic_highLight_color_focus_ring,
    'status.danger': DetentTokens.semantic_highLight_color_status_danger,
    'status.success': DetentTokens.semantic_highLight_color_status_success,
    'status.warning': DetentTokens.semantic_highLight_color_status_warning,
    'status.info': DetentTokens.semantic_highLight_color_status_info,
    'status.onDanger': DetentTokens.semantic_highLight_color_status_onDanger,
  },
  'highDark': {
    'bg.canvas': DetentTokens.semantic_highDark_color_bg_canvas,
    'selection.surface': DetentTokens.semantic_highDark_color_selection_surface,
    'selection.foreground':
        DetentTokens.semantic_highDark_color_selection_foreground,
    'bg.inset': DetentTokens.semantic_highDark_color_bg_inset,
    'state.hover': DetentTokens.semantic_highDark_color_state_hover,
    'bg.raised': DetentTokens.semantic_highDark_color_bg_raised,
    'bg.display': DetentTokens.semantic_highDark_color_bg_display,
    'text.primary': DetentTokens.semantic_highDark_color_text_primary,
    'text.secondary': DetentTokens.semantic_highDark_color_text_secondary,
    'text.inverse': DetentTokens.semantic_highDark_color_text_inverse,
    'border.subtle': DetentTokens.semantic_highDark_color_border_subtle,
    'border.control': DetentTokens.semantic_highDark_color_border_control,
    'action.primary': DetentTokens.semantic_highDark_color_action_primary,
    'action.primaryHover':
        DetentTokens.semantic_highDark_color_action_primaryHover,
    'action.onPrimary': DetentTokens.semantic_highDark_color_action_onPrimary,
    'focus.ring': DetentTokens.semantic_highDark_color_focus_ring,
    'status.danger': DetentTokens.semantic_highDark_color_status_danger,
    'status.success': DetentTokens.semantic_highDark_color_status_success,
    'status.warning': DetentTokens.semantic_highDark_color_status_warning,
    'status.info': DetentTokens.semantic_highDark_color_status_info,
    'status.onDanger': DetentTokens.semantic_highDark_color_status_onDanger,
  },
};
