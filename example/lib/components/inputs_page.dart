import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';
import 'controls_page.dart';

/// C13–C19, C53, C54: text entry, choosing, forms, their notes and
/// revision marks.
class InputsPage extends StatefulWidget {
  const InputsPage({super.key});

  @override
  State<InputsPage> createState() => _InputsPageState();
}

void _ignore(DetentShortcut? _) {}

class _InputsPageState extends State<InputsPage> {
  final name = TextEditingController(text: 'Atelier / 新しい作業');
  int? choice = 0;
  DetentShortcut? shortcut = const DetentShortcut(
    LogicalKeyboardKey.keyK,
    control: true,
  );
  String search = '';

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return SpecPage(
      part: '部品',
      number: 9,
      title: '入力',
      lead:
          '文字の入力と選択。値はアプリ側が持ち、部品は見た目だけを持つ。エラーは対象の近くに置き、入力した内容を消さない。'
          '$componentLead',
      children: [
        SpecGroup(
          title: 'テキスト入力',
          children: [
            SpecCell(
              id: 13,
              label: 'TextField',
              example: DetentTextField(
                controller: name,
                semanticLabel: 'プロジェクト名',
              ),
              states: const [
                Specimen(
                  '空（ヒント）',
                  SizedBox(
                    width: 200,
                    child: DetentTextField(hintText: 'ファイル名'),
                  ),
                ),
                Specimen(
                  'アイコン付き',
                  SizedBox(
                    width: 200,
                    child: DetentTextField(
                      hintText: 'URL',
                      prefix: Icon(FLucideIcons.link),
                    ),
                  ),
                ),
                Specimen(
                  'エラー',
                  SizedBox(
                    width: 200,
                    child: DetentTextField(
                      hintText: '名前',
                      errorText: '名前を入力してください',
                    ),
                  ),
                ),
                Specimen(
                  '読み取り専用',
                  SizedBox(
                    width: 200,
                    child: DetentTextField(readOnly: true, hintText: 'v0.9.0'),
                  ),
                ),
                Specimen(
                  '無効',
                  SizedBox(
                    width: 200,
                    child: DetentTextField(enabled: false, hintText: '編集できません'),
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 14,
              label: 'TextArea',
              example: const DetentTextArea(
                hintText: '日本語の文章を入力できます',
                maxLength: 500,
                minLines: 4,
                maxLines: 6,
              ),
              states: const [
                Specimen(
                  '読み取り専用',
                  SizedBox(
                    width: 240,
                    child: DetentTextArea(
                      hintText: '変更履歴は読み取り専用です',
                      readOnly: true,
                      minLines: 2,
                      maxLines: 2,
                    ),
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 15,
              label: 'SearchField',
              example: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  DetentSearchField(
                    shortcut: 'Ctrl + K',
                    onChanged: (v) => setState(() => search = v),
                  ),
                  Text(
                    search.isEmpty ? '入力すると、ここに検索語が出ます' : '「$search」を検索',
                    style: t.textTheme.caption.copyWith(color: t.muted),
                  ),
                ],
              ),
              note: '検索は対象データを扱う。実行できる操作は CommandPalette（C27）で扱う。',
            ),
          ],
        ),
        SpecGroup(
          title: '選択・ショートカット・フォーム',
          children: [
            SpecCell(
              id: 16,
              label: 'Select',
              example: DetentSelect(
                options: viewOptions,
                value: choice,
                onChanged: (v) => setState(() => choice = v),
              ),
              states: [
                Specimen(
                  '未選択',
                  SizedBox(
                    width: 200,
                    child: DetentSelect<int>(
                      options: viewOptions,
                      hintText: '表示を選択',
                      onChanged: (_) {},
                    ),
                  ),
                ),
                const Specimen(
                  '無効',
                  SizedBox(
                    width: 200,
                    child: DetentSelect<int>(options: viewOptions, value: 1),
                  ),
                ),
              ],
              note: '候補の ✓ は残す。値を選んで閉じる部品なので、表示灯は使わない。',
            ),
            SpecCell(
              id: 17,
              label: 'ComboBox',
              example: DetentComboBox(
                options: viewOptions,
                onSelected: (v) => setState(() => choice = v),
              ),
              states: const [
                Specimen(
                  '読み込み中',
                  SizedBox(
                    width: 200,
                    child: DetentComboBox<int>(
                      options: [],
                      loading: true,
                      initialText: 'grid',
                    ),
                  ),
                ),
              ],
            ),
            SpecCell(
              id: 18,
              label: 'ShortcutRecorder',
              example: DetentShortcutRecorder(
                value: shortcut,
                onChanged: (v) => setState(() => shortcut = v),
              ),
              states: const [
                Specimen(
                  '未設定',
                  SizedBox(width: 220, child: DetentShortcutRecorder()),
                ),
                Specimen(
                  '重複',
                  SizedBox(
                    width: 220,
                    child: DetentShortcutRecorder(
                      value: DetentShortcut(
                        LogicalKeyboardKey.keyS,
                        control: true,
                      ),
                      onChanged: _ignore,
                      conflict: '「保存」と重複しています',
                    ),
                  ),
                ),
              ],
              note: '記録中は表示灯が脈動し、文字でも示す。',
            ),
            SpecCell(
              id: 19,
              label: 'FormField',
              example: const DetentFormField(
                label: '名前',
                required: true,
                description: '書き出すファイルの名前になります。',
                child: DetentTextField(hintText: '例：master_v2'),
              ),
              states: const [
                Specimen(
                  'エラー',
                  SizedBox(
                    width: 260,
                    child: DetentFormField(
                      label: '保存先',
                      required: true,
                      error: '保存先を選んでください',
                      child: DetentTextField(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SpecGroup(
          title: '引き出し線の注記',
          maxColumns: 1,
          children: [
            SpecCell(
              id: 53,
              label: 'Annotations',
              example: AnnotationsDemo(),
              states: [
                Specimen(
                  '幅 480 未満では欄の下に回し、線を消す',
                  SizedBox(
                    width: 300,
                    child: DetentAnnotated(
                      number: 2,
                      note: '空にすると既定の書き出し先を使います',
                      child: DetentTextField(hintText: '保存先'),
                    ),
                  ),
                ),
                Specimen('表示灯・Badge と並べて：丸は輪郭だけで、中に番号', _LampBadgeAndCallout()),
              ],
              note:
                  '出す・隠すはアプリが持つ。注記は「知っていると便利」な補足だけで、必須の説明は FormField の説明に書く（§11）。'
                  '出入りは 160ms で、出している間は全部が同時に読める（§5.18）。',
            ),
          ],
        ),
        const SpecGroup(
          title: '改訂マーク',
          maxColumns: 1,
          children: [
            SpecCell(
              id: 54,
              label: 'RevisionMark',
              example: RevisionMarkDemo(),
              states: [
                Specimen(
                  '警告のアイコン・Badge と並べて：△ は墨の輪郭だけで、中に番号',
                  _WarningAndRevision(),
                ),
                Specimen('Tabs の * と同じ「保存していない」状態を指す', _DirtyTab()),
              ],
              note:
                  '変えた欄の左に、変えた順の番号を出す。手で元の値に戻すと消え、後ろの番号が詰まる。'
                  '△ を押す（Enter / Space）とその欄だけ元に戻る。保存が要る設定だけに付け、即時に反映する設定には付けない（§5.19）。',
            ),
          ],
        ),
      ],
    );
  }
}

/// C53: the notes switched by a lamp button, as a screen would do it.
class AnnotationsDemo extends StatefulWidget {
  const AnnotationsDemo({super.key});

  @override
  State<AnnotationsDemo> createState() => _AnnotationsDemoState();
}

class _AnnotationsDemoState extends State<AnnotationsDemo> {
  bool notes = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      DetentButton(
        label: '注記',
        icon: FLucideIcons.messageSquareText,
        selected: notes,
        onPressed: () => setState(() => notes = !notes),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: DetentAnnotations(
          visible: notes,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              DetentFormField(
                label: '名前',
                required: true,
                description: '書き出すファイルの名前になります。',
                child: DetentAnnotated(
                  number: 1,
                  note: '拡張子は形式から付きます',
                  child: DetentTextField(hintText: '例：master_v2'),
                ),
              ),
              DetentFormField(
                label: 'サンプルレート',
                child: DetentAnnotated(
                  number: 2,
                  note: '元の素材より高くしても音は良くなりません',
                  child: DetentTextField(hintText: '48000'),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _LampBadgeAndCallout extends StatelessWidget {
  const _LampBadgeAndCallout();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      DetentSelectionLamp(lit: true),
      DetentSelectionLamp(lit: false),
      DetentBadge(label: '保存済み', tone: DetentTone.success),
      SizedBox(
        width: 120,
        child: DetentAnnotated(number: 3, note: '注記', child: SizedBox()),
      ),
    ],
  );
}

/// C54: three saved fields, numbered in the order they are changed.
class RevisionMarkDemo extends StatefulWidget {
  const RevisionMarkDemo({super.key});

  @override
  State<RevisionMarkDemo> createState() => _RevisionMarkDemoState();
}

class _RevisionMarkDemoState extends State<RevisionMarkDemo> {
  static const _labels = {'name': '名前', 'rate': 'サンプルレート', 'tag': 'タグ'};
  var saved = const {'name': 'master', 'rate': '48000', 'tag': 'mix'};
  // Opens with two changes, so the marks show without typing.
  late final fields = {
    for (final (key, text) in const [
      ('name', 'master_v2'),
      ('rate', '96000'),
      ('tag', 'mix'),
    ])
      key: TextEditingController(text: text),
  };
  final revisions = DetentRevisions<String>();

  @override
  void initState() {
    super.initState();
    // The rate was changed first, then the name.
    for (final key in ['rate', 'name', 'tag']) {
      revisions.note(key, changed: fields[key]!.text != saved[key]);
    }
    for (final key in fields.keys) {
      fields[key]!.addListener(
        () => setState(
          () => revisions.note(key, changed: fields[key]!.text != saved[key]),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() => setState(() {
    saved = {for (final e in fields.entries) e.key: e.value.text};
    revisions.clear();
  });

  void _revertAll() {
    for (final e in fields.entries) {
      e.value.text = saved[e.key]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          for (final key in fields.keys)
            DetentRevisionMark(
              revision: revisions.numberOf(key),
              label: _labels[key]!,
              onRevert: () => fields[key]!.text = saved[key]!,
              child: DetentFormField(
                label: _labels[key]!,
                child: DetentTextField(
                  controller: fields[key],
                  semanticLabel: _labels[key],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: DetentTokens.revision_gutter,
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    revisions.isEmpty ? '改訂なし' : '改訂 ${revisions.length} 件',
                    style: t.textTheme.caption.copyWith(
                      color: revisions.isEmpty ? t.muted : t.ink,
                    ),
                  ),
                ),
                DetentButton(
                  label: 'すべて元に戻す',
                  onPressed: revisions.isEmpty ? null : _revertAll,
                ),
                DetentButton(
                  label: '保存',
                  variant: DetentButtonVariant.primary,
                  onPressed: revisions.isEmpty ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningAndRevision extends StatelessWidget {
  const _WarningAndRevision();

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Icon(FLucideIcons.triangleAlert, size: 16, color: t.warning),
        const DetentBadge(label: '注意', tone: DetentTone.warning),
        const SizedBox(
          width: 40,
          child: DetentRevisionMark(
            revision: 1,
            label: '名前',
            child: SizedBox(height: 26),
          ),
        ),
        const SizedBox(
          width: 40,
          child: DetentRevisionMark(
            revision: 12,
            label: '形式',
            child: SizedBox(height: 26),
          ),
        ),
      ],
    );
  }
}

class _DirtyTab extends StatelessWidget {
  const _DirtyTab();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 260,
    child: DetentTabs<int>(
      tabs: [DetentTab(0, '書き出し', dirty: true), DetentTab(1, '表示')],
      value: 0,
    ),
  );
}
