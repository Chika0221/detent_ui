# Detent Design System

Flutter デスクトップ向けの UI パッケージ。51部品（C01–C51）を
`Detent` 接頭辞の Widget として実装しています。デザイン版は0.4、実装版は0.9.0です。描画とアニメーションはすべてFlutterで実装しています。

## ギャラリー

サイドバーから、用途別の部品カタログと操作できる画面作例に移動できます。
選択は項目の先頭の小さな表示灯（点いた墨色の丸）で示し、黄色は保存や確定などの主要操作に使います。
ギャラリーは仕様書のような体裁です。番号付きの節を太い罫線で区切り、各部品は細い罫線の下に部品名とC番号を刻印風に並べます。厚みを持つのは操作できる部品だけです。
以下はFlutterギャラリーのスクリーンショットです（1440×1000px）。

### ライト：基本の操作部品

ボタン、キーキャップ、排他的な選択、チェックボックス、スイッチ、スライダー、ノブ、数値入力。
ボタンとキー、切り替えと選択、値の調整の順に部品を確認できます。

![ライトテーマの操作部品ギャラリー](example/screenshots/light.png)

### ダーク：同じ部品を暗い作業環境へ

背景・操作面・文字の色を役割ごとに切り替え、主要操作の黄色を維持します。
ギャラリー上部からテーマ、高コントラスト、動きの抑制、表示密度を切り替えられます。

![ダークテーマの操作部品ギャラリー](example/screenshots/dark.png)

### 作業領域：情報を整理する部品

アプリのシェル、ヘッダー付きパネル、ツールバー、リサイズできる分割領域、ステータスバー、ツリー、データ表。
これらを組み合わせて、一覧と詳細を並べるデスクトップ画面を構成します。

![シェル・パネル・ツリー・データ表のギャラリー](example/screenshots/workspace.png)

### 素材ワークスペース

左で素材を探し、中央でプレビューを比較し、右で密度を調整します。ノブと数値入力は同じ値に連動します。

![素材ワークスペースの作例](example/screenshots/material.png)

### フィードバック：値と処理状態を伝える部品

ドット数字、メーター、進捗、通知、エラー、空状態、読み込み表示、タスク状態。
状態は色に加えて文字やアイコンでも伝えます。

![進捗・通知・エラー・タスク状態のギャラリー](example/screenshots/feedback.png)

進捗の流れる帯、メーターの光、Skeletonの掃引、TaskStatusのドットの波は、画面に見えている間だけ動きます。

![IconButton・Tabs・TaskStatus の形と配置](example/screenshots/component-detail.png)

## 基本的な使い方

```dart
import 'package:flutter/widgets.dart';
import 'package:detent_ui/detent_ui.dart';

DetentApp(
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
)
```

全コンポーネントは `package:flutter/widgets.dart` の基礎 Widget で構成しています。
`DetentApp` も `WidgetsApp` を使用します。入力・メニュー・通知・ダイアログを含め、
MaterialApp、Scaffold、Material、Theme の祖先は必要ありません。
既存の `WidgetsApp` では、対象領域を `DetentTheme(data: data, child: ...)` で包んでください。
ポップアップやダイアログを使う場合は Navigator / Overlay が必要です（WidgetsApp の home / routes で用意されます）。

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

テーマ切替は `DetentThemeMode`、範囲値は `DetentRangeValues` を使います。
0.6 以前の `materialTheme` は削除しました。`DetentToast.show` の戻り値は `DetentToastHandle` で、
`close()` で通知を閉じられます。値とイベントはアプリ側で管理します。

### Keycap の幅

```dart
Row(children: const [
  DetentKeycap(label: 'K'),                 // 1u（既定）
  SizedBox(width: 8),
  DetentKeycap(label: 'Shift', units: 1.5),
  SizedBox(width: 8),
  DetentKeycap(label: 'Enter', units: 2),
])
```

`units` はキー間隔を含めたピッチの倍率です。標準密度では 1u = 40px、1.5u = 64px、
2u = 88px、6.25u = 292px。幅は `(controlHeight + 8) * units - 8`、高さは `controlHeight + 2` です。
0.5u 以上の有限値を指定でき、押下状態で配置寸法は変わりません。

### Select / ComboBox

入力枠・候補パネル・行・チェック表示・スクロールを共通実装にしています。
Select はホストが値を管理する選択専用、ComboBox は文字入力で候補を絞り込めます。
上下キー、Home / End、Enter、Escape、無効候補のスキップに対応します。
候補面は角丸6px、行高36px（拡大文字では伸長）、入力枠との間隔8pxです。

![共通の候補面を使うSelect](example/screenshots/select.png)

[ComboBoxの候補面](example/screenshots/combobox.png)も確認できます。

## 次の版の変更点

面の扱いを `DESIGN_SYSTEM.md` §5.11 に揃えました。

- 基本の入れ物 `DetentFrame`（C51）を追加しました。塗りなし、角丸8（`DetentRadius.frame`）、1pxの `border.subtle` の輪郭だけです。触れられない部品で、入れ子にはしません。中は `DetentDivider` で区切ります。
- `DetentPanel` は塗りをやめ、`DetentFrame` に見出しと足元を付けたものになりました。`inset` は効果がなくなったため非推奨です。
- 窓の領域を塗らなくなりました。AppShell の navigation・inspector、`DetentToolbar`、`DetentStatusBar`、`DetentNavigationRail` は作業面と同じ `canvas` の上に置き、作業面に向いた一辺だけに罫線を引きます（navigation は右、inspector は左、Toolbar は下、StatusBar は上）。navigation と inspector の罫線は AppShell が引くので、中に置く内容で縁を描かないでください。
- 浮く板（メニュー・Toast・Dialog など）、表示窓（Meter など）、状態の面（InlineAlert など）は今までどおり塗ります。
- 浮く板は影を付けず、`raised` の塗りと `border.control` の輪郭だけで描きます。入力欄の右クリックメニューもこの形にそろえました。`DetentSurface.elevation` は効果がなくなったため非推奨です。
- `DetentMenuBar` は窓の領域として塗りと角丸の枠をやめ、窓の幅に広げて下辺の罫線だけにしました。

色の仕組みを作り直しました（`DESIGN_SYSTEM.md` §5.12）。互換のない変更です。

- グレーは緑（H 160）の一本のスケール `primitive.color.neutral.0`〜`1000` になりました。正本はOKLCHで、`tool/generate_tokens.py` がsRGBに変換します。`python3 tool/validate_tokens.py` でコントラストを確かめられます。
- 背景の役割を `bg.canvas`・`bg.raised`・`bg.inset`・`bg.display` と `state.hover` にしました。`bg.surface` と `bg.chrome` は廃止です。
  - `DetentThemeData.surface` / `.chrome` と `DetentPalette.surface` / `.chrome` はなくなりました。hover や強調には `hover`、凹んだ地には `inset` を使ってください。
  - `DetentPalette.fromRoles` の役割名も `bg.inset`・`state.hover` に変わりました。
- 主要操作の黄色を H 112 の少し緑の見える黄色にしました。状態色は明るさと彩度をそろえ、success を黄緑寄りにずらしました。
- 表示窓の部品 `DetentDisplayWindow` を追加しました。Meter と TaskStatus はこれを使い、角丸6で内側の上辺の影と下辺の縁で凹んで見えます。Tooltip には輪郭が付きました。
- ボタンの底面を、面の色を暗く寄せた色にしました（`detentKeyBase`、§5.13）。黄と赤のボタンは輪郭も同じ色で、灰色の帯がなくなりました。Keycap とつまみの影も同じです。トークンの `depth.key` は廃止しました。
- 読み込み中の輪の溝を薄くしました。
- `detent_ui_omarchy` も新しい役割に合わせました。デスクトップテーマの `lighter_background` を `inset` と `hover` に使い、`dark_background` は使わなくなりました。

```dart
const DetentFrame(child: Text('サンプリング条件'));
const DetentPanel(header: Text('表示設定'), child: Text('即時に反映されます'));
```

## 0.9.0 の変更点

- 文字の役割を `DESIGN_SYSTEM.md` §5.2 に揃えました：`page`・`section`・`componentTitle`・`control`・`body`・`caption`・`label`・`readout`。旧名（`bodyMedium`・`bodySmall`・`labelLarge`・`sectionTitle`・`title`）は非推奨で、0.10 の後に削除します。
- 状態色に `warning`・`info`・`onDanger` を追加しました。警告に主要操作の黄色を使わなくなりました。`DetentPalette` では省略でき、省略時は既定値を使います。
- 角丸と余白の定数 `DetentRadius`（mark 2 / control 6 / menu 8 / panel 10 / chassis 14）と `DetentSpace` を追加しました。
- `DetentSwitch` は既定で縦のスライドスイッチになりました（上がON、横にON / OFFを刻印）。暗い溝に大きなつまみを置いたデフォルメした形で、つまみと目盛りはSliderと同じ描き方です。`axis: Axis.horizontal` で同じスライドスイッチを横に置けます（右がON、両端にOFF / ON）。矢印キーは向きに沿って値を直接設定します。
- `DetentSlider` と `DetentRangeSlider` に `axis: Axis.vertical` と `length` を追加しました。RangeSliderの縦型は上限を上、下限を下に表示します。オーディオミキサーのフェーダーのように下が最小、目盛りは右側です。見た目は横型と同じつまみです。
- `DetentRotaryKnob` の見た目を作り直しました。外周の弧がSliderと同じ太さで値まで濃く埋まり、目盛りと明るい円盤の指針で角度を示します。数値はつまみの下に表示します（つまみの真ん中ではなくなったため、高さが数値の行の分だけ増えます）。
- ボタンと入力欄の左右paddingは12pxです。一覧・表・ツリー・サイドバーの行は行ごとの枠をなくしました。
- 選択の表し方を表示灯（`DetentSelectionLamp`）に統一しました（`DESIGN_SYSTEM.md` §5.10）。選べる項目の先頭に直径6pxの灯を置き、選んだ項目だけ `text.primary` で点け、文字を semibold にします。選択に面（`selection.surface`）を塗らず、移動先に `›` や `✓` を付けません。
  - 対象: SidebarItem・ListRow・TreeView・NavigationRail・Tabs・SegmentedControl・ToggleButton・Select / ComboBox の候補。`DetentTile(lamp: true)` で独自の行にも付けられます。
  - `DetentButton.selected` / `DetentIconButton.selected` は `bool?` になりました。`null`（既定）は通常のボタン、`true` / `false` は灯付きの切り替えです。選択中に面が沈んだままになる表現はやめました。
  - SegmentedControl は溝とスライドキー（§5.9）をやめ、板の上に灯付きの選択肢を並べる形にしました。
  - NavigationRail はアイコンの下にラベルを表示します（幅76px）。
  - Tabs の未保存の印は ` •` から ` *` に変わりました（灯と見分けるため）。
  - TreeView の選択行の `✓`、DataTable の選択行の面をなくしました。DataTable はチェックボックスと文字の太さで選択を示します。
  - CommandPalette の強調中のコマンドは選択ではなく一時的な強調なので、面のままです。
  - Checkbox・RadioGroup・Switch とメニューのチェック項目は値そのものを示す部品なので、灯を付けません。

## 実装内容

- 全48 Widget: controls / inputs / navigation / layout / data / feedback。
- 正本JSONから生成した359トークン（色はOKLCHの正本からsRGBへ変換）。4色テーマ、3密度、OSに追従するreduced motion。
- Manrope、IBM Plex Sans JP（400 / 500 / 600）をライセンスと共に同梱。
- Lucide 16px。`forui_lucide` はアイコン資産だけを供給し、ForuiのUI部品には依存しません。
- ボタンの配置領域は標準50px（操作面40＋底面2＋上下フォーカス余白8）。
- メニュー、検索、ショートカット記録、数値入力、ノブ、ツリー、リサイズ境界の操作。
- 表は固定ヘッダー＋遅延行構築。行の安定ID・選択・ソート通知をホストが管理。
- 通知のhover/focus中のタイマー停止、ダイアログの安全な初期フォーカスを指定するAPI。
- `example/lib/main.dart` に48部品、テーマ・密度・motionの切替、タスク状態の操作プレビュー。

## ギャラリーを実行

開発環境: Flutter 3.50.0-0.3.pre / Dart 3.14.0-294.0.dev。
この環境のSDKと既存のLucide資産に合わせ、Flutter >=3.47.0-0 / Dart >=3.13.0-0です。

```sh
cd example
flutter pub get
flutter run -d linux
```

Linux / macOS / Windows と Android / iOS の生成済みランナーを同梱しています。
対応方針はデスクトップ向けです。各OSでのビルド・実機動作とモバイル向けレイアウトは未検証です。
ATELIER-STUDIO側の既存UIの置き換えは行っていません。

## アニメーション

| 部品 | アニメーション |
|---|---|
| Button / IconButton / ToggleButton / Keycap | 押下60ms・復帰120ms、hover色の遷移90ms |
| Checkbox / RadioGroup / Switch | 選択160ms、スイッチのつまみ移動と途中反転 |
| SegmentedControl / Tabs / 選択できる行 | 表示灯の点灯・消灯160ms |
| 行・メニュー項目・Sidebar 項目 | hover の塗りは90msで遷移。フォーカスリングは遷移させず即座に出す |
| Slider / RangeSlider / RotaryKnob | ドラッグ中は実値へ即時追従。キー操作・トラックのクリック・外部更新で値が飛ぶときは、描画だけが60msで追いかける。操作中のつまみの反応 |
| SplitView | 折り畳み・展開で、パネルが160msかけて閉じる・開く。中身は幅を保ったまま切り抜かれる。ドラッグ中は即時追従 |
| TreeView / FormField のエラー / `DetentReveal` | 増える内容は160msで伸びながら現れ、消える内容は縮みながら消えるので、下の要素が跳ばない |
| ShortcutRecorder | 記録中は表示灯が点いて1.6秒周期で脈動する。文字でも「キーを押してください」と示す |
| TreeView / DotMatrix / InlineAlert / EmptyState | 展開矢印の回転、数字・状態の切り替え |
| Progress / Button loading | 実進捗の更新は120msで前の値からつながる（読み上げは常に最新の値）。実進捗の途中は光が2秒周期で脈動。不明時は横長が流れる帯、円形が回転する弧（1.2秒周期） |
| Meter | 実値に同期するバー。境目のバーは途中まで点灯し、`active: true` では光が1.6秒周期で脈動 |
| TaskStatus | 処理中／取り消し中はドットの波（1.6秒周期）。完了・失敗・取り消しの印は縮小状態から現れる |
| Skeleton | 読み込み中の掃引（1.5秒周期） |
| Menu / Select / Popover / Tooltip / Dialog / CommandPalette / Toast | 出るときは140msで不透明度を上げながら4px移動して定位置へ。消えるときは同じ時間で加速しながら戻り、その間は入力・フォーカス・読み上げの対象から外れる。消える途中に開き直すと、その位置から戻る |

Flutterは値・イベント・編集・Focus・Semanticsを管理します。操作の結果はアニメーションの終了を待たず通知されます。
通常ボタンはSpace / Enterを離した時点で確定し、Escapeで中止できます。

処理表示の繰り返しアニメーションは、画面外・TickerMode無効・バックグラウンド・reduced motionでは止まり、フレームを要求しません。
高コントラストでは、光の脈動と掃引のような飾りの動きを止め、メーターの消灯バーを無地のグレーにします。
進捗率とメーターは実データを保ち、演出で架空の値を生成しません。
実進捗のあるTaskStatusは、点いたドットを波の間も明るく保つので、進み具合を読み取れます。
進捗未取得のTaskStatusは率を表示せず、すべてのドットの波で活動を伝えます。待機・完了後は静止します。

```sh
python3 tool/generate_tokens.py
python3 tool/validate_tokens.py
```

## 検証

パッケージルートから実行します。

```sh
flutter analyze
flutter test
flutter test example/test/gallery_test.dart
```

テスト範囲: 押下cancel・二重発火抑制・外部値更新・キーボード・数値制約・通知タイマー・
表の遅延構築・メニュー終了・操作部の移動・途中反転・フォーカス維持、処理表示のループの画面外／背景／reduced motionでの停止と再描画範囲。
ギャラリーは4テーマと文字200%、幅1024 / 1440 / 1920を確認します。
OS実機のIME・スクリーンリーダー・DPI・性能測定は別途必要で、Verified認定ではありません。

設計の根拠: `DESIGN_SYSTEM.md`、`SPECIFICATION.md`、`design_tokens.json`、`component_registry.json`。

### 動きの負荷を確認する

ギャラリーのデバッグ実行には開発用の負荷が含まれます。性能の確認は profile ビルドで行います。

```sh
cd example
flutter run --profile -d web-server --web-port 48732 --dart-define=DETENT_PERF=true
```

`DETENT_FRAME` に5秒区間のフレーム数、Flutter build / raster の中央値と95パーセンタイルを出力します。
通常の起動では計測しません。
処理表示のアニメーションは再描画境界で分離し、画面外では止めます。


## Perforation（穴）

穴は「物理的な開口」だけを表し、次の二つにしか使いません（判断の理由は `DESIGN_SYSTEM.md` §5.8）。

| 役割 | 部品 | 置く所 |
|---|---|---|
| P1 Grip（掴む所） | `DetentGrip` (C49) | `DetentSplitView` の境界、並べ替えできる `DetentListRow` の行頭 |
| P3 Mark（筐体の刻印） | `DetentChassisMark` (C50) | `DetentStatusBar` の右端。1ウィンドウに1つ |

```dart
// P1: 並べ替えできる行。onMoveUp / onMoveDown を渡すと行頭に Grip が出る。
// Grip を縦にドラッグするか、行にフォーカスして Alt+↑ / Alt+↓ で1行ずつ動く。
DetentListRow(
  label: track.name,
  onMoveUp: i == 0 ? null : () => moveTrack(i, i - 1),
  onMoveDown: i == last ? null : () => moveTrack(i, i + 1),
);

// P1: SplitView の境界は Grip。ホバー・ドラッグ・フォーカス中に穴が文字色で埋まる。
DetentSplitView(leading: browser, trailing: arrange);

// P3: StatusBar は右端に Mark を出す。同じウィンドウの二つ目のバーだけ外す。
const DetentStatusBar(children: [Text('すべて保存済み')]);
const DetentStatusBar(showMark: false, children: [Text('検索結果 12件')]);
```

- Grip は穴 2px・間隔 4px の2列（太さ8px）。普段は地の穴の色、操作中だけ `text.primary` で埋まる。黄色は使わない。`DetentGrip` は描画だけで、入力と Semantics は持ち主の部品が持つ。
- 並べ替えは Grip のドラッグ（1行の高さごとに1つ動く）、Alt+↑↓、支援技術のカスタム操作（「上へ移動」「下へ移動」）の三通りで同じ操作になる。順序はホストが持つ。
- Mark は 52×14px、穴 3px の六角配置。色・動き・Semantics を持たない。幅が足りないとき（狭いバー・大きな文字）は内容を優先して表示しない。
- 進捗・レベル・接続状態・額縁・ポインタの飾りには穴を使わない。値は `DetentProgress` / `DetentMeter` / `DetentTaskStatus` で示す。
- `DetentHoleGrid` / `DetentPerforationPattern` は Grip と Mark の描画用 Primitive。描画は CustomPainter 一枚にまとめ、穴ごとの Widget・Semantics は作らない。

0.9.0 で `DetentPerforationSurface`・`DetentResonanceGrid`・`DetentSpeakerMatrix`・`DetentHole` と `DetentPerforationCoverage`・`DetentPerforationSpeed` を削除した。移行先は次のとおり。

| 削除したもの | 移行先 |
|---|---|
| `DetentPerforationSurface` | `DetentPanel` か、罫線と余白（§5.7） |
| `DetentSpeakerMatrix.progress` / `.loading` | `DetentProgress` / `DetentTaskStatus` |
| `DetentSpeakerMatrix.level` / `.signal` | `DetentMeter` |
| `DetentSpeakerMatrix.status` | `DetentBadge` か `DetentInlineAlert` |
| `DetentResonanceGrid` | なし（値と関係のない反応は使わない） |

ギャラリーの Perforation 節では、Grip の状態、SplitView・ListRow・StatusBar・AppShell への組み込み、使わない場面を確認できます。
Token正本は`design_tokens.json`。`python3 tool/generate_tokens.py`でDartと確認用スナップショットを再生成します。見た目の確認は `tool/update_screenshots.sh` でギャラリーのスクリーンショットを撮り直して行います（変更前の画像は `build/screenshots/before/` に退避されます）。
