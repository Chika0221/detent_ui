import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// DESIGN_SYSTEM.md §10.2: explanation → related fields → actions. Settings
/// that apply at once are marked apart from the ones that need saving.
class SettingsPattern extends StatelessWidget {
  const SettingsPattern({super.key});

  @override
  Widget build(BuildContext context) => const SpecPage(
    part: '画面作例',
    number: 14,
    title: '設定フォーム',
    lead:
        '説明 → 関連する項目 → 操作の順。保存が要る設定と即時に反映される設定を分けて示す。'
        'エラーは対象の近くに置き、内容を保ったまま最初のエラーへ案内する。「保存」と「すべて元に戻す」の位置は変えない。'
        '変えた欄には変えた順の改訂マークを付け、欄ごとに戻せる。',
    children: [SettingsWindow(), _Notes()],
  );
}

class _Saved {
  const _Saved({
    required this.name,
    required this.folder,
    required this.format,
    required this.shortcut,
  });
  final String name;
  final int? folder;
  final int format;
  final DetentShortcut? shortcut;
}

/// The settings window on its own, without the spec page around it. The
/// landing page in `site/` embeds it too.
class SettingsWindow extends StatefulWidget {
  const SettingsWindow({super.key});

  @override
  State<SettingsWindow> createState() => _SettingsWindowState();
}

class _SettingsWindowState extends State<SettingsWindow> {
  static const _folders = [
    DetentOption(0, '書類 / 書き出し', icon: FLucideIcons.folder),
    DetentOption(1, 'デスクトップ', icon: FLucideIcons.monitor),
    DetentOption(2, '外部ディスク', icon: FLucideIcons.hardDrive),
  ];
  static const _formats = [
    DetentOption(0, 'WAV'),
    DetentOption(1, 'FLAC'),
    DetentOption(2, 'MP3'),
  ];

  var saved = const _Saved(
    name: 'master',
    folder: 0,
    format: 0,
    shortcut: DetentShortcut(LogicalKeyboardKey.keyE, control: true),
  );
  late final name = TextEditingController(text: saved.name)
    ..addListener(() => setState(_noteRevisions));
  late int? folder = saved.folder;
  late int format = saved.format;
  late DetentShortcut? shortcut = saved.shortcut;
  final nameFocus = FocusNode();
  String? nameError;
  int section = 0;

  // Applied at once: not part of the saved form.
  bool grid = true, meters = true;
  double scale = 100;

  // The leader-line notes (§5.18) are the app's to switch. Showing them only
  // on the first visit is the app's job too: a real app would keep "seen" in
  // its own settings. This window opens as a first visit, so they start on.
  bool notes = true;

  // Revision marks (§5.19): the window knows what was saved; the package
  // only numbers the changed fields in the order they were changed.
  final revisions = DetentRevisions<String>();

  void _noteRevisions() => revisions
    ..note('name', changed: name.text != saved.name)
    ..note('folder', changed: folder != saved.folder)
    ..note('format', changed: format != saved.format)
    ..note('shortcut', changed: shortcut?.label != saved.shortcut?.label);

  bool get dirty => revisions.isNotEmpty;

  @override
  void dispose() {
    name.dispose();
    nameFocus.dispose();
    super.dispose();
  }

  void _save() {
    final error = name.text.trim().isEmpty ? '名前を入力してください' : null;
    setState(() => nameError = error);
    if (error != null) {
      nameFocus.requestFocus();
      return;
    }
    setState(() {
      saved = _Saved(
        name: name.text,
        folder: folder,
        format: format,
        shortcut: shortcut,
      );
      revisions.clear();
    });
    showSaved(context, '書き出し設定を保存しました');
  }

  void _revertAll() => setState(() {
    name.text = saved.name;
    folder = saved.folder;
    format = saved.format;
    shortcut = saved.shortcut;
    nameError = null;
    revisions.clear();
  });

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    Widget heading(String title, String note) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(title, style: t.textTheme.section),
        Text(note, style: t.textTheme.caption.copyWith(color: t.muted)),
      ],
    );
    final export = DetentAnnotations(
      visible: notes,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The fields keep a margin on their left for the revision
              // marks; the heading lines up with the fields.
              const SizedBox(width: DetentTokens.revision_gutter),
              Expanded(child: heading('書き出し', '「保存」を押すまで反映されません。')),
              DetentButton(
                label: '注記',
                icon: FLucideIcons.messageSquareText,
                selected: notes,
                onPressed: () => setState(() => notes = !notes),
              ),
            ],
          ),
          // What must be read stays in the label and description (§11);
          // the notes only add what is handy to know.
          DetentRevisionMark(
            revision: revisions.numberOf('name'),
            label: '名前',
            onRevert: () => name.text = saved.name,
            child: DetentFormField(
              label: '名前',
              required: true,
              description: '書き出すファイルの名前になります。',
              child: DetentAnnotated(
                number: 1,
                note: '拡張子は形式から付きます',
                child: DetentTextField(
                  controller: name,
                  focusNode: nameFocus,
                  errorText: nameError,
                  semanticLabel: 'ファイル名',
                ),
              ),
            ),
          ),
          DetentRevisionMark(
            revision: revisions.numberOf('folder'),
            label: '保存先',
            onRevert: () => setState(() {
              folder = saved.folder;
              _noteRevisions();
            }),
            child: DetentFormField(
              label: '保存先',
              child: DetentAnnotated(
                number: 2,
                note: '接続中のディスクだけ選べます',
                child: DetentSelect(
                  options: _folders,
                  value: folder,
                  onChanged: (v) => setState(() {
                    folder = v;
                    _noteRevisions();
                  }),
                ),
              ),
            ),
          ),
          DetentRevisionMark(
            revision: revisions.numberOf('format'),
            label: '形式',
            onRevert: () => setState(() {
              format = saved.format;
              _noteRevisions();
            }),
            child: DetentFormField(
              label: '形式',
              child: DetentRadioGroup(
                options: _formats,
                value: format,
                onChanged: (v) => setState(() {
                  format = v;
                  _noteRevisions();
                }),
              ),
            ),
          ),
          DetentRevisionMark(
            revision: revisions.numberOf('shortcut'),
            label: 'ショートカット',
            onRevert: () => setState(() {
              shortcut = saved.shortcut;
              _noteRevisions();
            }),
            child: DetentShortcutRecorder(
              value: shortcut,
              onChanged: (v) => setState(() {
                shortcut = v;
                _noteRevisions();
              }),
            ),
          ),
        ],
      ),
    );
    final display = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        heading('表示', 'すぐに反映されます。保存は要りません。'),
        DetentSwitch(
          value: grid,
          label: 'グリッドを表示',
          onChanged: (v) => setState(() => grid = v),
        ),
        DetentSwitch(
          value: meters,
          label: 'メーターを表示',
          onChanged: (v) => setState(() => meters = v),
        ),
        DetentFormField(
          label: '表示の倍率',
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: DetentSlider(
                  value: scale,
                  min: 50,
                  max: 200,
                  divisions: 6,
                  label: '表示の倍率',
                  onChanged: (v) => setState(() => scale = v),
                ),
              ),
              SizedBox(width: 48, child: Text('${scale.round()}%')),
            ],
          ),
        ),
      ],
    );
    final footer = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // The count names the same state as a tab's ` *`.
            Expanded(
              child: Text(
                dirty ? '改訂 ${revisions.length} 件・保存していません' : '変更はすべて保存済みです',
                style: t.textTheme.caption.copyWith(
                  color: dirty ? t.ink : t.muted,
                ),
              ),
            ),
            DetentButton(
              label: 'すべて元に戻す',
              onPressed: dirty ? _revertAll : null,
            ),
            const SizedBox(width: 8),
            DetentButton(
              label: '保存',
              variant: DetentButtonVariant.primary,
              onPressed: dirty ? _save : null,
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 720;
        final body = DetentScrollArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: section == 0 ? export : display,
              ),
            ),
          ),
        );
        final nav = Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetentSidebarItem(
                label: '書き出し',
                icon: FLucideIcons.download,
                selected: section == 0,
                onPressed: () => setState(() => section = 0),
              ),
              DetentSidebarItem(
                label: '表示',
                icon: FLucideIcons.eye,
                selected: section == 1,
                onPressed: () => setState(() => section = 1),
              ),
            ],
          ),
        );
        return SpecWindow(
          height: 620,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: t.border),
                              ),
                            ),
                            child: SizedBox(width: 200, child: nav),
                          ),
                          Expanded(child: body),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: DetentSegmentedControl(
                              options: const [
                                DetentOption(0, '書き出し'),
                                DetentOption(1, '表示'),
                              ],
                              value: section,
                              onChanged: (v) => setState(() => section = v),
                            ),
                          ),
                          Expanded(child: body),
                        ],
                      ),
              ),
              if (section == 0) footer,
            ],
          ),
        );
      },
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes();

  @override
  Widget build(BuildContext context) => const SpecGroup(
    title: 'この作例の決まり',
    maxColumns: 3,
    children: [
      SpecCell(
        label: '保存と即時反映',
        example: Text('「書き出し」は保存が要り、足元に「保存」「キャンセル」がある。「表示」は即時に反映し、足元を出さない。'),
      ),
      SpecCell(
        label: 'エラー',
        example: Text('名前を空にして「保存」を押すと、欄の下にエラーが出て、その欄にフォーカスが移る。入力した内容は消さない。'),
      ),
      SpecCell(
        label: '未保存の変更',
        example: Text('変更があるときだけ「保存」「すべて元に戻す」が押せる。普通の保存を何度も確認させない。'),
      ),
      SpecCell(
        label: '改訂マーク',
        example: Text(
          '変えた欄の左に △ と変えた順の番号が出て、足元に「改訂 n 件」と数が出る。△ を押すとその欄だけ元に戻る。'
          '保存すると全部消える。即時に反映する「表示」の設定には付けない（§5.19）。',
        ),
      ),
      SpecCell(
        label: '引き出し線の注記',
        example: Text(
          '「注記」ボタンで、知っていると便利な補足を番号付きで出す。必須の説明は欄の説明に書き、注記にしない。'
          '出し入れはアプリが持ち、初回だけ出すならアプリが覚えておく（§5.18）。',
        ),
      ),
    ],
  );
}
