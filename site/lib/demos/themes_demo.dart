import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import 'demo_canvas.dart';

/// A cross-section of components for the theme section. The page's Dark,
/// High contrast and Reduced motion switches restyle it live.
class ThemesDemo extends StatefulWidget {
  const ThemesDemo({super.key});

  @override
  State<ThemesDemo> createState() => _ThemesDemoState();
}

class _ThemesDemoState extends State<ThemesDemo> {
  int view = 0;
  bool snap = true;
  double zoom = 70;

  @override
  Widget build(BuildContext context) {
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        DetentSegmentedControl(
          options: const [
            DetentOption(0, '一覧'),
            DetentOption(1, 'グリッド'),
            DetentOption(2, '詳細'),
          ],
          value: view,
          onChanged: (v) => setState(() => view = v),
        ),
        DetentCheckbox(
          value: snap,
          label: 'グリッドに吸着',
          onChanged: (v) => setState(() => snap = v ?? false),
        ),
        DetentSlider(
          value: zoom,
          label: 'ズーム',
          onChanged: (v) => setState(() => zoom = v),
        ),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            DetentBadge(label: '下書き'),
            DetentBadge(label: '安定', tone: DetentTone.success),
            DetentBadge(label: '検証中', tone: DetentTone.warning),
            DetentBadge(label: '失敗', tone: DetentTone.danger),
          ],
        ),
      ],
    );
    final status = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const DetentTaskStatus(
          state: DetentTaskState.running,
          label: '書き出し中',
          progress: .64,
          detail: '12 / 19 ファイル',
        ),
        const DetentTaskStatus(
          state: DetentTaskState.success,
          label: '同期しました',
        ),
        const DetentProgress(),
        DetentInlineAlert(
          title: '保存先に書き込めません',
          message: 'ディスクの空きを確認してください。',
          action: DetentButton(label: '再試行', onPressed: () {}),
        ),
      ],
    );
    return DemoCanvas(
      child: DetentFrame(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 640
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 32,
                  children: [
                    Expanded(child: controls),
                    Expanded(child: status),
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: [controls, status],
                  ),
                ),
        ),
      ),
    );
  }
}
