# Detent UI

Flutter デスクトップ向けの UI パッケージです。Detent Design System の55部品（C01–C55）を、`Detent` 接頭辞の Widget として実装しています。

キーボードのキーや機材のつまみのような、押して確かめられる手触りを目指しています。面は塗らずに罫線で区切り、選択は項目の先頭の小さな表示灯で示します。描画とアニメーションはすべて Flutter で行い、Material には依存しません。

- 版：実装 0.9.0（デザイン 0.4）
- 対象：Flutter >=3.47.0-0 / Dart >=3.13.0-0、デスクトップ（Linux / macOS / Windows）

![操作部品のページ（ライトテーマ）](example/screenshots/light.png)

## 特徴

- **55部品**：ボタン・入力・ナビゲーション・作業領域・一覧・通知まで、デスクトップアプリの画面を組める部品をそろえています。
- **Material 不要**：`package:flutter/widgets.dart` だけで組んでいます。`MaterialApp`・`Scaffold`・`Theme` の祖先は要りません。
- **トークンが正本**：色・文字・余白・動きの値は `design_tokens.json` から生成します。グレーは緑（H 160）にそろえた一本のスケールで、OKLCH で定義しています。
- **4つの色テーマと3つの密度**：ライト・ダーク・それぞれの高コントラスト。密度は compact / standard / comfortable。
- **キーボードとアクセシビリティ**：すべての操作をキーボードでも行え、フォーカスの戻り先、Semantics、文字200%を考えて作っています。
- **動きを抑えられる**：OS の reduced motion に従います。繰り返しの動きは、画面外や背景にいるあいだ止まります。
- **Omarchy 連動**：`detent_ui_omarchy` を使うと、Omarchy のデスクトップテーマにあわせて色が変わります。

## 導入

pub.dev には公開していません。Git か手元のパスで追加します。

```yaml
dependencies:
  detent_ui:
    git:
      url: https://github.com/Chika0221/detent_ui.git
```

Manrope と IBM Plex Sans JP（400 / 500 / 600）のフォント、Lucide のアイコン（`forui_lucide`）はパッケージに含まれています。

## 基本の使い方

`DetentApp` で包むと、テーマ・密度・動きの設定が下の部品に行き渡ります。

```dart
import 'package:flutter/widgets.dart';
import 'package:detent_ui/detent_ui.dart';

void main() => runApp(
  DetentApp(
    themeMode: DetentThemeMode.system,
    density: DetentDensity.standard,
    home: DetentAppShell(
      body: DetentPanel(
        header: const Text('プロジェクト'),
        child: DetentButton(
          label: '保存',
          variant: DetentButtonVariant.primary,
          onPressed: save,
        ),
      ),
    ),
  ),
);
```

値はアプリ側で持ちます。部品は値を受け取って描き、変更は `onChanged` などで知らせます。

```dart
DetentSwitch(value: autoSave, onChanged: (v) => setState(() => autoSave = v));
```

### すでに WidgetsApp を使っている場合

範囲を `DetentTheme` で包みます。メニュー・ダイアログ・通知を使うなら、`Navigator` と `Overlay` が要ります（`WidgetsApp` の `home` / `routes` で用意されます）。

```dart
WidgetsApp(
  color: DetentTokens.primitive_color_yellow_base,
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
  ),
  home: DetentTheme(
    data: const DetentThemeData(),
    child: DetentBox(body: YourScreen()),
  ),
)
```

## テーマ

| 設定 | 値 | 中身 |
|---|---|---|
| `themeMode` | `light` / `dark` / `system` | ライトかダーク。`system` は OS に従います |
| `highContrast` | `true` / `false` / `null` | 高コントラスト。`null` は OS に従います |
| `density` | `compact` / `standard` / `comfortable` | 操作面の高さ 32 / 40 / 44px |
| `motion` | `system` / `full` / `reduced` | 動きの量。`reduced` は移動とループを止め、最後の状態をすぐ出します |
| `palette` | `DetentPalette` | 色を差し替えます。背景・文字・線・状態の役割ごとに指定します |

### Omarchy のテーマに合わせる

`packages/detent_ui_omarchy` は、Omarchy の今のテーマを読んで `DetentPalette` に変え、テーマが切り替わると描き直します。Omarchy のない環境では `palette` が `null` のままで、Detent の色を使います。

```dart
import 'package:detent_ui_omarchy/detent_ui_omarchy.dart';

OmarchyThemeSync(
  builder: (context, palette) => DetentApp(palette: palette, home: const Home()),
)
```

## 部品

| 分類 | 部品 |
|---|---|
| 操作部品 | C01 Button・C02 IconButton・C03 ToggleButton・C04 Keycap・C05 SegmentedControl・C06 Checkbox・C07 RadioGroup・C08 Switch・C09 Slider・C10 RangeSlider・C11 RotaryKnob・C12 NumberStepper・C55 Guard |
| 入力 | C13 TextField・C14 TextArea・C15 SearchField・C16 Select・C17 ComboBox・C18 ShortcutRecorder・C19 FormField・C53 Annotations・C54 RevisionMark |
| ナビゲーション | C20 Tabs・C21 NavigationRail・C22 SidebarItem・C23 Breadcrumb・C24 MenuBar・C25 DropdownMenu・C26 ContextMenu・C27 CommandPalette |
| 作業領域 | C28 AppShell・C29 Panel・C30 Toolbar・C31 SplitView・C32 StatusBar・C48 ScrollArea・C51 Frame・C52 JoinedFrames |
| 一覧とデータ | C33 ListRow・C34 TreeView・C35 DataTable |
| 状態と通知 | C36 Badge・C37 Tooltip・C38 Progress・C39 DotMatrix・C40 Meter・C41 Toast・C42 InlineAlert・C43 Dialog・C44 Popover・C45 EmptyState・C46 Skeleton・C47 TaskStatus |
| Perforation | C49 Grip・C50 ChassisMark |

Widget 名はどれも `Detent` 接頭辞付きです（例：`DetentButton`）。部品ごとの仕様・寸法・キーボード操作・アニメーションは [SPECIFICATION.md](SPECIFICATION.md) にまとめています。


### 並べた Frame をつなぐ

`DetentJoinedFrames`（C52）は、横（または縦）に並べた Frame を上下がくびれた橋でつなぎ、一つの体に見せます。子は `Key` で見分けるので、どの子にも重ならない `Key` を付けます。子を足すと隣の Frame から芽のように出てきて、消すと隣へ戻ります。

```dart
DetentJoinedFrames(
  children: [
    for (final doc in openDocs) DocSummary(doc, key: ValueKey(doc.id)),
  ],
)
```

`direction: Axis.vertical` で縦に、`variant: DetentJoinedFramesVariant.inset` で `bg.inset` の塗りを付けます。

### 空きと選べない範囲（斜線）

`DetentHatch` は、まだ何も無い空きを 45° の斜線で示します。`label` を渡すと、文字の下だけ地の色で抜きます。Slider・RangeSlider の `unavailable` に渡した範囲は斜線の帯になり、値がその中に入りません。部品の無効や読み込み中の骨組みには使いません（`DESIGN_SYSTEM.md` §5.16）。

```dart
const DetentHatch(label: '比べる案をここへ');

DetentRangeSlider(
  values: booking,
  min: 9,
  max: 18,
  unavailable: const [DetentRangeValues(13.5, 15)],
  onChanged: (v) => setState(() => booking = v),
);
```

### 幅を変えている間の寸法線

`DetentSplitView` の境界を動かしている間だけ、パネルの幅いっぱいに製図の寸法線が出て、今の幅を数字で示します（最小・最大では「最小 160」のように注意の色）。離して 600ms で消えます。px が意味を持たない画面では `extentLabel` で書式を変え、要らなければ `showDimension: false` にします（`DESIGN_SYSTEM.md` §5.17）。

```dart
DetentSplitView(
  leading: browser,
  trailing: arrange,
  extentLabel: (w) => '${(w / 8).round()} 列',
);
```

### 引き出し線の注記

`DetentAnnotations`（C53）で、欄から細い線を引き出して番号付きの補足を書きます。Tooltip と違って隠さず、出している間は全部が同時に読めます。出す・隠すはアプリが `visible` で持ち、切り替えには表示灯付きの `DetentButton(selected:)` を使います。「初回だけ出す」ならアプリ側で覚えてください（パッケージは記憶しません）。幅が 480px 未満では注記が欄の下に回ります。必須の説明は注記にせず、`DetentFormField.description` に書きます（`DESIGN_SYSTEM.md` §5.18）。

```dart
DetentAnnotations(
  visible: notes,
  child: DetentFormField(
    label: '名前',
    child: DetentAnnotated(
      number: 1,
      note: '拡張子は形式から付きます',
      child: DetentTextField(controller: name),
    ),
  ),
);
```

### 改訂マーク

`DetentRevisionMark`（C54）で、保存が要る欄を変えたとき、欄の左の余白に変えた順の番号を入れた △ を出します。△ を押すと（Enter / Space でも）その欄だけ元に戻り、フォーカスが欄へ移ります。値と元の値はアプリが持ち、部品には番号（null なら印なし）と `onRevert` だけを渡します。変えた順の番号は `DetentRevisions` が数えます（手で元に戻すと抜けて詰まり、保存したら `clear()`）。足元に「改訂 n 件」と出すと、Tabs の ` *` と同じ未保存の状態を数で示せます。即時に反映される設定には付けません（`DESIGN_SYSTEM.md` §5.19）。

```dart
final revisions = DetentRevisions<String>();

DetentRevisionMark(
  revision: revisions.numberOf('name'),
  label: '名前',
  onRevert: () => name.text = saved.name,
  child: DetentFormField(label: '名前', child: DetentTextField(controller: name)),
);
// 値が変わったら（setState の中で）
revisions.note('name', changed: name.text != saved.name);
```

### 安全カバー

`DetentGuard`（C55）で、行の中の1件の削除のような取り消せない操作を、斜線の付いたカバーで覆います。一度目に押すと（Enter / Space でも）カバーが上辺の縁へ滑り込んでボタンが現れ、フォーカスがボタンへ移ります。二度目でボタンの操作が走り、カバーは閉じます。Esc・枠の外を押す・フォーカスが外へ出ることでも閉じ、開いたままにはしません。件数が多い削除や回復できない大きな削除は、従来どおり Dialog で確かめます（`DESIGN_SYSTEM.md` §5.20）。

```dart
DetentGuard(
  label: 'take_03.wav の削除', // 読み上げ「take_03.wav の削除 を守るカバー」
  child: DetentButton(
    label: '削除',
    variant: DetentButtonVariant.danger,
    semanticLabel: 'take_03.wav を削除',
    onPressed: () => moveToTrash('take_03.wav'),
  ),
);
```

## ギャラリー

`example/` に、全部品と画面の作例を見られるギャラリーがあります。`DESIGN_SYSTEM.md` と同じ順に、**基礎・部品・画面作例**の3部19ページで構成しています。上のツールバーで、ダーク・高コントラスト・動きの抑制・Omarchy 連動・密度を切り替えられます。

```sh
cd example
flutter pub get
flutter run -d linux
```

| 部 | ページ |
|---|---|
| 基礎 | 色 / 文字 / 形と余白 / 面と窓の領域 / 選択とフォーカス / Perforation / 動き |
| 部品 | 操作部品 / 入力 / ナビゲーション / 作業領域 / 一覧とデータ / 状態と通知 |
| 画面作例 | 設定フォーム / 一覧と詳細 / 長い処理 / 検索とコマンド / 削除の確認 / つながった入れ物 |

| | |
|---|---|
| ![色のページ](example/screenshots/colors.png) | ![ダークテーマの操作部品](example/screenshots/dark.png) |
| ![状態と通知のページ](example/screenshots/feedback.png) | ![一覧と詳細の作例](example/screenshots/material.png) |

紹介用のランディングページを `site/` で作っています。ページの中で部品を実際に触れます。

## 開発

### トークン

値の正本は `design_tokens.json` です。`lib/src/foundation/tokens.g.dart` と `design_tokens.resolved.json` は生成物なので、直接は書き換えません。

```sh
python3 tool/generate_tokens.py   # Dart とスナップショットを作り直す
python3 tool/validate_tokens.py   # 色のコントラストを確かめる
```

### テスト

```sh
flutter analyze
flutter test
(cd example && flutter test)
(cd packages/detent_ui_omarchy && flutter test)
```

ギャラリーのテストは、全19ページを4テーマと文字200%で描き、幅390 / 1024 / 1920でページを切り替えられることを確かめます。OS の実機での IME・スクリーンリーダー・DPI・性能は、まだ確かめていません。

### スクリーンショット

見た目を変えたら、ギャラリーのスクリーンショットを撮り直して比べます。変更前の画像は `build/screenshots/before/` に退避されます。

```sh
tool/update_screenshots.sh
```

## 設計文書

| 文書 | 中身 |
|---|---|
| [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) | 全体の方針と、判断の理由 |
| [SPECIFICATION.md](SPECIFICATION.md) | 部品ごとの仕様・寸法・動き・検証の範囲 |
| `design_tokens.json` | 色・文字・余白・動きの値の正本 |
| `component_registry.json` | 部品の一覧と契約 |
