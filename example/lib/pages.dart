import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import 'components/controls_page.dart';
import 'components/data_page.dart';
import 'components/feedback_page.dart';
import 'components/inputs_page.dart';
import 'components/layout_page.dart';
import 'components/navigation_page.dart';
import 'foundations/color_page.dart';
import 'foundations/motion_page.dart';
import 'foundations/perforation_page.dart';
import 'foundations/selection_page.dart';
import 'foundations/shape_page.dart';
import 'foundations/surface_page.dart';
import 'foundations/type_page.dart';
import 'patterns/destructive_pattern.dart';
import 'patterns/joined_frames_pattern.dart';
import 'patterns/master_detail_pattern.dart';
import 'patterns/search_pattern.dart';
import 'patterns/settings_pattern.dart';
import 'patterns/task_pattern.dart';

/// The three parts of the gallery, in the order DESIGN_SYSTEM.md reads.
enum GalleryPart {
  foundations('基礎'),
  components('部品'),
  patterns('画面作例');

  const GalleryPart(this.title);
  final String title;
}

/// Every page of the gallery. The sidebar shows one page at a time.
enum GalleryPage {
  color(GalleryPart.foundations, '色', FLucideIcons.palette),
  type(GalleryPart.foundations, '文字', FLucideIcons.type),
  shape(GalleryPart.foundations, '形と余白', FLucideIcons.ruler),
  surface(GalleryPart.foundations, '面と窓の領域', FLucideIcons.panelsTopLeft),
  selection(GalleryPart.foundations, '選択とフォーカス', FLucideIcons.circleDot),
  perforation(GalleryPart.foundations, 'Perforation', FLucideIcons.grid2x2),
  motion(GalleryPart.foundations, '動き', FLucideIcons.play),
  controls(GalleryPart.components, '操作部品', FLucideIcons.slidersHorizontal),
  inputs(GalleryPart.components, '入力', FLucideIcons.keyboard),
  navigation(GalleryPart.components, 'ナビゲーション', FLucideIcons.compass),
  layout(GalleryPart.components, '作業領域', FLucideIcons.layoutDashboard),
  data(GalleryPart.components, '一覧とデータ', FLucideIcons.table),
  feedback(GalleryPart.components, '状態と通知', FLucideIcons.bell),
  settings(GalleryPart.patterns, '設定フォーム', FLucideIcons.settings),
  masterDetail(GalleryPart.patterns, '一覧と詳細', FLucideIcons.columns3),
  task(GalleryPart.patterns, '長い処理', FLucideIcons.hourglass),
  search(GalleryPart.patterns, '検索とコマンド', FLucideIcons.search),
  destructive(GalleryPart.patterns, '削除の確認', FLucideIcons.trash2),
  joined(GalleryPart.patterns, 'つながった入れ物', FLucideIcons.columns2);

  const GalleryPage(this.part, this.title, this.icon);
  final GalleryPart part;
  final String title;
  final IconData icon;

  /// The page number within the whole gallery, from 1.
  int get number => index + 1;

  Widget build() => switch (this) {
    color => const ColorPage(),
    type => const TypePage(),
    shape => const ShapePage(),
    surface => const SurfacePage(),
    selection => const SelectionPage(),
    perforation => const PerforationPage(),
    motion => const MotionPage(),
    controls => const ControlsPage(),
    inputs => const InputsPage(),
    navigation => const NavigationPage(),
    layout => const LayoutPage(),
    data => const DataPage(),
    feedback => const FeedbackPage(),
    settings => const SettingsPattern(),
    masterDetail => const MasterDetailPattern(),
    task => const TaskPattern(),
    search => const SearchPattern(),
    destructive => const DestructivePattern(),
    joined => const JoinedFramesPattern(),
  };
}

/// The gallery's navigation region: part labels and one row per page.
/// Like every destination it marks the current page with the lamp only
/// (DESIGN_SYSTEM.md §5.10).
class GalleryNavigation extends StatelessWidget {
  const GalleryNavigation({
    super.key,
    required this.page,
    required this.onChanged,
  });

  final GalleryPage page;
  final ValueChanged<GalleryPage> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final part in GalleryPart.values) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                8,
                part == GalleryPart.foundations ? 0 : 20,
                8,
                6,
              ),
              child: Text(
                part.title,
                style: t.textTheme.label.copyWith(color: t.muted),
              ),
            ),
            for (final p in GalleryPage.values)
              if (p.part == part)
                DetentSidebarItem(
                  label: p.title,
                  icon: p.icon,
                  selected: p == page,
                  onPressed: () => onChanged(p),
                ),
          ],
        ],
      ),
    );
  }
}

/// The page body: one page in a scroll area that starts at the top.
class GalleryBody extends StatelessWidget {
  const GalleryBody({
    super.key,
    required this.page,
    required this.onChanged,
    required this.compact,
  });

  final GalleryPage page;
  final ValueChanged<GalleryPage> onChanged;

  /// Below the navigation breakpoint the sidebar becomes a menu here.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final inset = box.maxWidth < 640
            ? 16.0
            : box.maxWidth < 1200
            ? 24.0
            : 40.0;
        final scroll = DetentScrollArea(
          key: ValueKey(page),
          alwaysVisible: true,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Padding(
                padding: EdgeInsets.fromLTRB(inset, inset, inset, inset + 32),
                child: page.build(),
              ),
            ),
          ),
        );
        if (!compact) return scroll;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A window region: unfilled, ruled toward the content (§5.11).
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DetentDropdownMenu(
                    label: page.title,
                    icon: page.icon,
                    items: [
                      for (final p in GalleryPage.values)
                        DetentMenuItem(
                          label: '${p.part.title} / ${p.title}',
                          icon: p.icon,
                          checked: p == page,
                          onPressed: () => onChanged(p),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: scroll),
          ],
        );
      },
    );
  }
}
