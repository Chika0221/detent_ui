# detent_ui — デスクトップUIパッケージ仕様書

> 実装追記（0.9.0）: 文字の役割・状態色（warning / info / onDanger）・角丸の定数をトークンへ揃え、部品の直書きを除きました。判断の理由はDESIGN_SYSTEM.md §5.2を参照してください。
> 実装追記（0.9.0 / 2026-11-27）: 選択の表し方を表示灯に統一しました（DESIGN_SYSTEM.md §5.10）。以下の「選択表示は黄色」「選択面が次の位置へ移る」は設計時の記録で、現在は項目の先頭の墨色の灯と semibold の文字で示します。


> 実装追記（0.5.0）: C01–C48のFlutter Widget、トークン生成、ギャラリーを追加しました。以下はデザイン版0.4策定時の記録です。現在の実装の細部は§6.2・§7.5・§9.1を参照してください。
> 実装追記（0.6.0）: 可変数字、処理表示の画面外／背景停止、reduced motionの静止表示を追加。動きの細部は§7.5、検証範囲は§9.1を参照してください。
> 実装追記（0.7.0）: Material Widget依存を除去しWidgetsAppのみで利用可能にしました。Select / ComboBoxの候補パネルを共通化し、Keycapにunits（1u / 1.5u / 2u等）を追加。寸法と使い方は§6.2を参照してください。
作成日: 2026-10-30 / 版: 0.4（デザインシステムへ拡張）


本書は48部品の詳細仕様です。全体の判断基準・テーマ・トークン・画面パターン・運用は `DESIGN_SYSTEM.md`、値の正本は `design_tokens.json` を参照してください。見た目の正本はFlutter実装とギャラリーです。

## 1. 目的と合意事項

Flutter製アプリケーション ATELIER-STUDIO で利用する、新しい独立したUIパッケージを設計する。デスクトップの長時間作業に適し、精密な道具を操作する手触りと、幾何学的な遊び心を併せ持つ部品群を提供する。

合意済みの要件は、Flutter、デスクトップ専用、新規UIパッケージ、機構の動きの積極的な活用、豪華さを目指さない表現、提示された機器・UI作例・Nothingへの親和性である。それ以外の寸法、色、API名、対応OS、優先順位は、本書による初期提案とする。

本書を実装契約の出発点とする。

## 2. デザインコンセプト

**触覚的なインダストリアルUI — 精密な機器の構造を、軽快なデスクトップ操作へ。**

白・グレー・黒の面、明確な輪郭、細い目盛り、控えめな厚みを組み合わせる。アニメーションを通じて、押し込み・回転・切り替え・進捗に手応えを与える。静止中は整っており、操作すると部品の仕組みが感じられる。

Nothingからは、構造を見せる考え方、モノクロを中心とした構成、ドットによる情報表現、機能に結びついた光を参考にする。ロゴ、固有の書体、Glyphの形状、製品外観は複製せず、本パッケージ独自の形へ翻訳する。

### 2.1 表現の原則

1. **構造が見える。** 操作面・表示面・筐体の役割を、枠や溝、区切りで示す。
2. **触れる部品に厚みを与える。** 立体表現はキー・ノブ・スイッチなどに集中し、文章や表は平面的に保つ。
3. **少ない色を機能に割り当てる。** 黄色は主要操作・選択、赤は危険・エラー。色だけで状態を伝えない。
4. **動きは入力に結びつく。** 押下中に沈む、ドラッグに追従する、実進捗に同期する。待ち時間を演出で増やさない。
5. **文字を読めるままにする。** ドット表現は短い数値や状態に限定し、本文・入力・エラーは通常の文字にする。
6. **機器らしさに意味を持たせる。** 目盛りは値、ランプは状態、区切りは領域を示す。無意味なネジや疑似配線を増やさない。

避ける表現: 多色発光、常時点滅、金属の強い反射、全面のガラスぼかし、全カードへの大きな影、画面全体の3D化、操作ごとの長いバウンド。

### 2.2 参考と抽出する要素

| 参考 | 採用する考え方 |
|---|---|
| AULA NEOS75 | 整列したキー、操作モジュール、白黒の表示面、局所的な差し色 |
| Audio Player（UI作例） | 操作部と表示部の分離、ノブと目盛り、押し込めるボタン |
| Interactive Car UI（UI作例） | 罫線・計器・数値の秩序、実データと表示の連携 |
| Mini Keyboard（UI作例） | 厚みと沈み込みによる押下の理解しやすさ |
| RISKOXIDE（UI作例） | 円と文字の明快な構成、入力に対する大胆だが局所的な変形 |
| Nothing | 構造の可視化、ドット、抑制された色、状態を示す光 |

## 3. 対象環境と責任範囲

- 対象OSの初期案: Windows / macOS / Linux。対応を名乗るOSは実機またはCIで検証する。
- マウス、トラックパッド、キーボードを第一の入力手段とする。
- 表示倍率100–200%、複数DPI、ライト／ダーク、高コントラスト、動きを減らす設定を想定する。
- 1024×720以上を代表的なサンプル画面の基準とする。個々の部品はウィンドウ幅に追従し、狭い領域では明示的な最小幅・スクロールを使う。
- モバイル用画面、ルーティング、DB、認証、業務状態、ファイル操作、ネットワーク処理はパッケージに含めない。
- OSのウィンドウ枠、ドラッグ領域、ネイティブメニュー、システムトレイはホストアプリのアダプターに分離する。
- 他アプリでも利用できるよう、ATELIER固有のモデルや状態管理ライブラリに依存しない。

## 4. 基礎トークン

### 4.1 色

緑（H 160）の一本のスケールから引いた値（DESIGN_SYSTEM.md §5.12）。正本は `design_tokens.json` のOKLCH。

| 意味 | ライト | ダーク |
|---|---|---|
| canvas | #F1F4F3 | #111312 |
| raised / 操作面 | #F7FAF8 | #343635 |
| inset / 凹んだ地 | #E3E6E4 | #242625 |
| hover / 一時的な強調 | #E3E6E4 | #242625 |
| display / 表示窓 | #181A19 | #0A0C0B |
| textPrimary | #242625 | #F1F4F3 |
| textSecondary | #5B5F5C | #B8BCB9 |
| border / 非操作の区切り | #C6CAC8 | #5B5F5C |
| controlBorder / 操作境界 | #787D7A | #898D8B |
| accent | #D1D856 | #D1D856 |
| accentInk | #242625 | #242625 |
| danger | #9C4342 | #F69B96 |
| success | #3A732C | #91C985 |
| focus | #5F6765 | #C4CBC7 |

黄色上の文字は常に濃色。弱い区切り線は操作部の識別に使わない。実装時に本文4.5:1、主要操作境界・フォーカス3:1を検証する。数値は設計目標であり、この時点で適合認証を意味しない。

### 4.2 文字・形・寸法

- UIのラテン文字・数値・ショートカット: Manrope。日本語: IBM Plex Sans JP。通常UIでの等幅フォントの使用を廃止し、英数字と日本語の役割を固定する。配布時に実際のフォントファイルとライセンスを確認・同梱する。
- 本文・操作ラベル14px、補足12px、部品見出し14px/600、ページ見出し32px/600、代表値20–48px。説明文は過度に小さくしない。
- ドット文字は独自の5×7グリッドを短い数字に使用する。通常フォントによる同じ値をSemanticsで提供する。
- 基本の内部paddingと要素間gapは8px。ボタン・入力欄・メニュー項目のレイアウトに共通トークンとして適用する。領域を分ける余白は16 / 24 / 32 / 48pxの8px刻みとする。1pxの境界線、2pxの押下量、円形ノブの目盛りなどは機能・光学上の例外であり、paddingとして扱わない。標準の操作面・入力欄・メニュー項目は高さ40px。厚み付きボタンは本体42px、フォーカス余白込みの配置領域50pxとする。密度compactは32px、comfortableは44pxとする。小さいアイコンも操作領域は最低28×28。
- 角丸: 入力・ボタン6、メニュー8、パネル10、筐体14。ピル形状はノブ、スイッチ、状態表示に用途を絞る。
- 標準ストローク1px。押下部の見かけの厚みは2px。キーボードフォーカスは外周2px＋隙間2px。
- 影は操作部とオーバーレイの階層を示す用途に限定する。

## 5. コンポーネント一覧

接頭辞は暫定で `Detent`。P0は最初の利用に必要、P1はデスクトップ体験の充実、P2は用途に応じて追加する。以下の48項目をデザイン対象とする。

| ID | コンポーネント | 主な用途・バリエーション | 優先 |
|---|---|---|---|
| C01 | DetentButton | primary / secondary / quiet / danger、loading | P0 |
| C02 | DetentIconButton | tooltip付き、丸／角、toggle可能 | P0 |
| C03 | DetentToggleButton | ツールのon/off、選択固定 | P0 |
| C04 | DetentKeycap | ショートカット表示／押下入力の可視化 | P1 |
| C05 | DetentSegmentedControl | 排他的な表示モードの切り替え | P0 |
| C06 | DetentCheckbox | off / on / mixed | P0 |
| C07 | DetentRadioGroup | 単一選択、グループ単位のフォーカス | P0 |
| C08 | DetentSwitch | 即時に適用される設定のon/off | P0 |
| C09 | DetentSlider | 連続／離散値、目盛り／値表示、選べない範囲の斜線（`unavailable`、§5.16） | P0 |
| C10 | DetentRangeSlider | 上下限の指定、2つのつまみ、選べない範囲の斜線（`unavailable`、§5.16） | P2 |
| C11 | DetentRotaryKnob | ズーム・強度などの数値調整 | P1 |
| C12 | DetentNumberStepper | 数値入力、増減、単位、上下限 | P0 |
| C13 | DetentTextField | 一行入力、prefix/suffix、clear | P0 |
| C14 | DetentTextArea | 複数行、伸縮、カウンター | P0 |
| C15 | DetentSearchField | 検索、clear、ショートカット表示 | P0 |
| C16 | DetentSelect | 固定候補から選択、ポップアップ | P0 |
| C17 | DetentComboBox | 入力と候補選択、空／loading | P1 |
| C18 | DetentShortcutRecorder | キー組み合わせの記録と競合表示 | P1 |
| C19 | DetentFormField | ラベル、説明、必須、エラーの関連付け | P0 |
| C20 | DetentTabs | content / document、閉じる、未保存表示 | P0 |
| C21 | DetentNavigationRail | コンパクトな主要画面移動 | P1 |
| C22 | DetentSidebarItem | 階層、選択、件数、補助操作 | P0 |
| C23 | DetentBreadcrumb | 階層移動、長いパスの折り畳み | P1 |
| C24 | DetentMenuBar | File/Edit/View等、OS向け差し替え口 | P1 |
| C25 | DetentDropdownMenu | actions / checkbox / radio / submenu | P0 |
| C26 | DetentContextMenu | 右クリック／Shift+F10、選択に対応 | P1 |
| C27 | DetentCommandPalette | コマンド検索、分類、キー表示 | P1 |
| C28 | DetentAppShell | メニュー、ナビ、本文、補助領域、status | P0 |
| C29 | DetentPanel | header / content / footer。DetentFrame に見出しと足元を付けたもの（§5.11）。`inset` は非推奨 | P0 |
| C30 | DetentToolbar | 操作群、区切り、overflow | P0 |
| C31 | DetentSplitView | リサイズ、最小幅、折り畳み。境界はGrip（§5.8）。幅を変えている間だけ寸法線（`DetentDimensionLine`、§5.17）。`extentLabel` で書式、`showDimension: false` で出さない | P1 |
| C32 | DetentStatusBar | 保存・接続・処理状態、クリック可能項目。右端にChassisMark | P1 |
| C33 | DetentListRow | 選択、補足、末尾操作、密な一覧、Gripでの並べ替え | P0 |
| C34 | DetentTreeView | 展開、複数選択、キーボード探索 | P1 |
| C35 | DetentDataTable | sort、選択、固定ヘッダー、仮想化 | P1 |
| C36 | DetentBadge | 件数／状態、icon＋text | P0 |
| C37 | DetentTooltip | hover／focus、ショートカット補足 | P0 |
| C38 | DetentProgress | linear / circular、確定／不確定 | P0 |
| C39 | DetentDotMatrix | 数字・短い状態、静的／遷移 | P1 |
| C40 | DetentMeter | 信号、稼働、値の範囲、目盛り | P2 |
| C41 | DetentToast | 完了／失敗／取り消し可能操作 | P0 |
| C42 | DetentInlineAlert | エラー・注意・情報と回復操作 | P0 |
| C43 | DetentDialog | 確認／フォーム／危険操作 | P0 |
| C44 | DetentPopover | 補助設定、アンカーに追従 | P0 |
| C45 | DetentEmptyState | 状況、説明、次の操作 | P0 |
| C46 | DetentSkeleton | 読み込み時のレイアウト確保 | P1 |
| C47 | DetentTaskStatus | idle / running / success / error / canceled | P1 |
| C48 | DetentScrollArea | 常時／自動スクロールバー、大量データ | P0 |
| C49 | DetentGrip | 境界・行を掴んで動かせる印（Perforation P1） | P1 |
| C50 | DetentChassisMark | ウィンドウの筐体の刻印、1ウィンドウに1つ（Perforation P3） | P2 |
| C51 | DetentFrame | 基本の入れ物。塗りなし、角丸8、1pxの border.subtle の輪郭。触れられず、入れ子にしない（§5.11） | P0 |
| C52 | DetentJoinedFrames | 並べた Frame を、上下がくびれた橋でつないで一つの体に見せる。足すと隣から芽のように出て、消すと隣へ戻る（§5.14） | P2 |
| C53 | DetentAnnotations | 欄から引き出し線で番号付きの補足を出す。出す・隠すはアプリが持ち、全部が同時に読める。幅480未満では欄の下に回す（`DetentAnnotated`、§5.18） | P2 |
| C54 | DetentRevisionMark | 保存が要る欄を変えると、左の余白に変えた順の番号を入れた輪郭だけの △ を出す。押すとその欄だけ元に戻す。番号は `DetentRevisions` が数える（§5.19） | P2 |
| C55 | DetentGuard | 取り消せない一つの対象の操作を斜線のカバーで覆う。一度目でカバーが上辺の縁へ滑り込みボタンが現れ、二度目で実行して閉じる。Esc・枠の外・フォーカスが外へ出ても閉じる（§5.20） | P2 |

Theme、Typography、Icon、Divider、FocusRing、MotionPolicyは共通基盤とし、上記48部品を支える。業務固有のチャット、エディター、再生エンジン、ファイル管理は追加層で構成する。

### 5.1 見た目の共通契約（v0.3）

- UIアイコンはLucideの16pxへ統一する。文字の記号でアイコンを代用しない。
- 英数字はManrope、日本語はIBM Plex Sans JP。通常400、操作ラベル500、部品・ページ見出し600を基準にする。
- 一般の操作ラベルは14px、補足は12px。行高は操作面1.35、通常1.4–1.5とする。
- ボタンは文字＋アイコンを一つのまとまりとして中央へ配置する。ノブの値は実際の円の中心へ置く。
- 選択表示は黄色、危険操作は赤に役割を統一する。ノブの位置マークは濃色で視認性を確保する。
- 目盛りの最小・中間・最大値は独立した要素で配置し、空白文字による位置合わせを使わない。
- 8pxの基本paddingを維持し、ボタンと入力の高さ、文字サイズ、角丸を用途ごとに統一する。

### Elevationの寸法契約

標準の厚み付きボタンは操作面40px、本体42px、フォーカス余白込みの配置領域50pxとする。通常・押下・フォーカスで配置領域を変えず、親のpadding/gapはこの外側から確保する。詳細と確認例はDESIGN_SYSTEM.mdの5.5節とDS08を参照。

## 6. 共通の状態と操作契約

- 入力状態: idle / hovered / pressed / focused / disabled。
- 値の状態: selected / checked / mixed / expanded。入力状態と独立に保持する。
- 処理状態: idle / loading / success / error。loading中の重複実行を抑止し、レイアウト幅を維持する。
- disabledは操作を受けず、フォーカス順から除外する。readOnlyは選択・コピー・フォーカスを維持する。
- フォーカスはホバーや選択の色で上書きしない。各状態の組み合わせを確認する。
- ボタンのpointer downは描画のみ変更し、操作の確定は有効領域内のpointer up。cancelやドラッグアウトで元に戻す。
- Space / Enterによる操作にも同等の視覚フィードバックを与え、完了アニメーション前に業務アクションを通知する。
- 長いラベル、空ラベル、アイコンのみ、RTL、テキスト倍率200%、日本語IMEを設計時から考慮する。

### 6.1 部品ごとの重要な挙動

| 部品 | 契約 |
|---|---|
| Switch / Checkbox | 値をホストが保持。外部更新でも表示が追従し、アニメーション終了を待たず再操作できる |
| Segmented / Tabs | 左右キーで移動。内容ロードが重いタブはEnterで確定するmanual activationも提供 |
| Slider / Range | 矢印・Home/End・PageUp/Down、値の読み上げ。Rangeのつまみは交差を防ぎフォーカスを区別。選べない範囲（`unavailable`）には入らない：Sliderはドラッグ・クリックで近い端、キー・支援技術の増減で向こうの端へ飛び、Rangeは選んだ範囲に含めずつまみを端で止める。範囲は hint で読み上げる |
| RotaryKnob | 上方向ドラッグで増加、下で減少。矢印と数値入力でも変更できる。円周ドラッグは任意 |
| NumberStepper | 文字入力を許し、確定時に範囲検証。locale対応。マイナス・小数の入力途中を壊さない |
| Text input | Flutterの編集・IME・選択・undo・clipboardを保持。テキストを描画だけの面に置き換えない |
| Menu / Palette | 矢印移動、Enter確定、Escapeで閉じる。閉じたら起点へフォーカスを戻す |
| Dialog | modal時のみフォーカスを閉じ込める。Escape・外側クリックの可否は明示指定。危険操作は初期フォーカスを安全な操作へ |
| Tree | 上下で移動、右で展開／子へ、左で折り畳み／親へ。選択とフォーカスを分ける |
| Table | ヘッダーのsort semantics、行選択、空／loading／error。大規模一覧は可視行を構築 |
| Toast | 重要な失敗は永続的なInlineAlertも併用。hover/focusでタイマー停止。読み上げを過剰に繰り返さない |
| Scroll / Split | ドラッグ以外の操作も提供。Splitはキーボードでサイズ調整、Scrollはページ移動とホイールを受ける |

### 6.2 部品ごとの寸法と使い方（0.9.0）

#### Keycap の幅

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

#### Select / ComboBox

入力枠・候補パネル・行・チェック表示・スクロールを共通実装にしています。
Select はホストが値を管理する選択専用、ComboBox は文字入力で候補を絞り込めます。
上下キー、Home / End、Enter、Escape、無効候補のスキップに対応します。
候補面は角丸6px、行高36px（拡大文字では伸長）、入力枠との間隔8pxです。

![共通の候補面を使うSelect](example/screenshots/select.png)

[ComboBoxの候補面](example/screenshots/combobox.png)も確認できます。

#### Perforation（Grip と ChassisMark）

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

0.9.0 で `DetentPerforationSurface`・`DetentResonanceGrid`・`DetentSpeakerMatrix`・`DetentHole` と `DetentPerforationCoverage`・`DetentPerforationSpeed` を削除した。代わりに使う部品は次のとおり。

| 削除したもの | 移行先 |
|---|---|
| `DetentPerforationSurface` | `DetentPanel` か、罫線と余白（§5.7） |
| `DetentSpeakerMatrix.progress` / `.loading` | `DetentProgress` / `DetentTaskStatus` |
| `DetentSpeakerMatrix.level` / `.signal` | `DetentMeter` |
| `DetentSpeakerMatrix.status` | `DetentBadge` か `DetentInlineAlert` |
| `DetentResonanceGrid` | なし（値と関係のない反応は使わない） |

#### JoinedFrames の形

```dart
DetentJoinedFrames(
  gap: 4,                                    // 既定。橋が渡る間隔
  padding: const EdgeInsets.all(16),         // 各 Frame の内側
  variant: DetentJoinedFramesVariant.outline, // 既定。inset は bg.inset で塗る
  children: [
    Text('入力', key: ValueKey('in')),
    Text('出力', key: ValueKey('out')),
  ],
)
```

- 各 Frame は角丸8・1pxの `border.subtle`。主軸に幅があり `expand: true`（既定）なら等分し、そうでなければ子の大きさに合わせる。交差軸はいちばん大きい子にそろえる。
- 橋は、隣り合う辺の角丸の下から始まる。両側の線は辺から直角に出て間隔の中央へ沈む3次曲線で、満ちた橋は間隔の半分ほど、ただし最低3px くぼむ（既定の間隔4pxでは3px）。
- 子は `Key` で見分け、足す・消す・戻すを追う。消える途中の子をもう一度渡すと、その位置から戻る。
- reduced motion では最後の並びをすぐ出す。

#### 斜線（Hatch）

まだ何も無い空きと、選べない値の範囲だけを示す 45° の斜線（判断の理由は `DESIGN_SYSTEM.md` §5.16）。部品の無効と読み込み中の骨組みには使わない。

```dart
// 空き：JoinedFrames の空いた部屋。部屋いっぱいに引くため padding は 0 にし、
// 斜線は輪郭の 1px 内側から角丸 7 で切る。文字の下だけ地の色で抜く。
DetentJoinedFrames(
  padding: EdgeInsets.zero,
  children: [
    for (final p in proposals)
      Padding(key: ValueKey(p.id), padding: const EdgeInsets.all(16), child: ProposalCell(p)),
    const Padding(
      key: ValueKey('slot'),
      padding: EdgeInsets.all(1),
      child: DetentHatch(
        label: '比べる案をここへ',
        borderRadius: BorderRadius.all(Radius.circular(7)),
      ),
    ),
  ],
);

// 選べない範囲：予約済みの時間帯。端（13.5・15）は選べる。
DetentRangeSlider(
  values: booking,
  min: 9,
  max: 18,
  divisions: 18,
  unavailable: const [DetentRangeValues(13.5, 15)],
  onChanged: (v) => setState(() => booking = v),
);
```

- 線は 1px の `border.subtle`（高コントラストでは `border.control`）、線に直交して 7px おき、右上がり 45°。トークンは `hatch.stroke`・`hatch.spacing`。
- `DetentHatch` は子の背後に線を引く。子が無ければ与えられた広さを埋め、広さが決まらない向きでは `label` の大きさに縮む。`label` は `text.secondary` の caption で、下だけ `ground`（既定 `bg.canvas`）で抜く（左右 6px・上下 2px・角丸 4）。
- Slider / RangeSlider の帯は高さ 28px（つまみ 24px ＋ 上下 2px）・角丸 2 で、輪郭と斜線は同じ色。つまみは帯の上に描き、目盛りとは重ならない。縦の Slider でも斜線は右上がりのまま。
- 値の扱いは §6.1 の Slider / Range の行のとおり。ホストが範囲の中の値を渡したときは直さずに描く。

#### 寸法線（Dimension line）

幅を変えている間だけ、今の幅を数字で示す製図の寸法線（判断の理由は `DESIGN_SYSTEM.md` §5.17）。

```dart
// 既定は丸めた数（単位なし）。px が意味を持たない画面では書式を渡す。
DetentSplitView(
  leading: browser,
  trailing: arrange,
  extentLabel: (w) => '${(w / 8).round()} 列',
);
```

- `DetentSplitView` の境界をドラッグ・キー・支援技術の増減で動かしている間、leading のパネルの幅いっぱいに、縦の中央へ線を引く。指を離して（キーなら最後の操作から）600ms（`dimensionLine.hold`）で消え始め、不透明度だけで 90ms（Hover）で出入りする。reduced motion では即時。
- 線は 1px の `text.primary`、両端に 11px（`dimensionLine.terminal`）の直交線。矢印は使わない。数字は `label` 書体で、下だけ `ground`（既定 `bg.canvas`）で抜く（`dimensionLine.knockout.*` = `hatch.knockout.*`）。
- 最小・最大では数字が `status.warning` になり「最小 160」「最大 488」と書く（`DetentDimensionLimit`）。
- 線はポインタを通し、Semantics から外れる。境界の読み上げの値・増減後の値は `extentLabel` で作った同じ文字列。
- `showDimension: false` で出さない。`DetentDimensionLine` は単独でも使え、`axis: Axis.vertical` で高さを測る垂直線になる。

#### 引き出し線の注記（Annotations）

欄から細い線を引き出し、番号付きの補足を書く（判断の理由は `DESIGN_SYSTEM.md` §5.18）。出している間は全部が同時に読める。

```dart
DetentButton(
  label: '注記',
  selected: notes, // 表示灯付きの切り替え
  onPressed: () => setState(() => notes = !notes),
);
DetentAnnotations(
  visible: notes, // アプリが持つ。初回だけ出すならアプリが覚える
  child: DetentFormField(
    label: '名前',
    description: '書き出すファイルの名前になります。', // 必須の説明はこちら
    child: DetentAnnotated(
      number: 1,
      note: '拡張子は形式から付きます',
      child: DetentTextField(controller: name),
    ),
  ),
);
```

- 欄の右端の縦中央に直径 5px の点、そこから 1px の `text.primary` の線を最小 36px 引き、直径 20px の輪郭だけの番号の丸（`label` 書体、表の数字）、8px 空けて幅 176px の caption の文を置く。欄が枠より狭いと線が伸び、注記の列がそろう。トークンは `annotation.*`。
- 置かれた幅が 480px（欄の最小 240px ＋ 注記の列 240px）未満では、丸と文を欄の 8px 下に回し、線を消す。左右を切り替えても欄の状態は保つ。
- `visible` の切り替えで、不透明度と注記の列の幅（下では高さ）が 160ms（Selection）で伸縮する。reduced motion では即時。消えている間は描かない。
- 出している間、`note` は包んだ欄の Semantics の hint になる。丸・線・見えている文は Semantics から外す。消し始めた時点で hint を外す。
- 番号はアプリが `number` で渡す（自動では振らない）。`DetentAnnotations` の外の `DetentAnnotated` は常に注記を出す。
- 必須の説明は注記に置かない（`DESIGN_SYSTEM.md` §11）。

#### 改訂マーク（RevisionMark）

保存が要る欄を変えたとき、欄の左の余白に変えた順の番号を入れた △ を出し、押すとその欄だけ元に戻す（判断の理由は `DESIGN_SYSTEM.md` §5.19）。

```dart
final revisions = DetentRevisions<String>(); // 変えた順のキーだけを持つ

DetentRevisionMark(
  revision: revisions.numberOf('name'), // null なら印なし
  label: '名前', // 読み上げ「名前 を元に戻す、改訂 1」
  onRevert: () => name.text = saved.name,
  child: DetentFormField(label: '名前', child: DetentTextField(controller: name)),
);
// 値が変わるたび（setState の中で）
revisions.note('name', changed: name.text != saved.name);
// 足元に「改訂 ${revisions.length} 件」。保存したら revisions.clear()
```

- 子の左に 34px（`revision.gutter`）の列を常に取り、印は列の上端（ラベルの行）にそろえる。△ は 24×22px（2桁で幅30px）、1.5px の `text.primary` の輪郭だけ、角丸2。番号は `label` 書体（表の数字）で、文字の拡大には追従しない。トークンは `revision.*`。
- 番号は変えた順。手で元に戻した欄は抜けて後ろが詰まり、保存すると全部消える（`DetentRevisions` の `note`・`clear`）。
- 押す・Enter・Space で `onRevert` を呼び、子の中で最初にフォーカスを受けるものへフォーカスを移す。`onRevert` が null なら印だけを出す。読み上げは「<label> を元に戻す、改訂 n」の button。
- 出入りは 160ms（Selection）で、不透明度と横に 4px 寄る動き。消え始めた時点でポインタ・フォーカス・読み上げから外す。reduced motion では即時。
- 即時に反映される設定（Switch など）には付けない。足元の「改訂 n 件」は Tabs の ` *` と同じ状態を指す。
- `DetentAnnotated`（注記）と同じ欄で使える。改訂マークは FormField 全体を、注記は中の欄を包む。

#### 安全カバー（Guard）

取り消せない一つの対象の操作（行の中の1件の削除・初期化）を斜線の付いたカバーで覆い、一度開けてから押させる（判断の理由は `DESIGN_SYSTEM.md` §5.20）。

```dart
DetentGuard(
  label: 'take_03.wav の削除', // 読み上げ「take_03.wav の削除 を守るカバー」
  coverLabel: 'カバーを開く', // 既定値。カバーの足元の文字
  child: DetentButton(
    label: '削除',
    variant: DetentButtonVariant.danger,
    onPressed: () => moveToTrash('take_03.wav'),
  ),
);
```

- 子の周りに 10px（`guard.inset`）の余白を取り、1px の `border.subtle`・角丸8の枠と、上辺に 3px（`guard.rim`）の `border.control` の縁を描く。枠はカバーの文字より狭くならない。トークンは `guard.*`。
- カバーは `bg.raised` の地・`border.control` の輪郭・斜線（`DetentHatch`）で、足元の文字を地の色で抜く。底面2pxを面から沈めて描き、押すと面が2px沈む。高コントラストでは底面を描かない。黄色は使わない。
- 押す・Enter・Space でカバーが開き、子の中で最初にフォーカスを受けるものへフォーカスを移す。子の `DetentButton` が操作を走らせると閉じる。Esc（フォーカスをカバーへ戻す）・枠の外の押下・フォーカスが枠の外へ出ることでも閉じる。
- 閉じている間、子はフォーカスの巡回・読み上げ・ポインタから外す。カバーは「<label> を守るカバー」の button で、開閉を expanded で渡す。
- 動きは 160ms（Selection）で上辺の縁へ滑り込む。開くときは減速、閉じるときは加速。reduced motion では即時。
- 件数が多い削除や回復できない大きな削除は `DetentDialog` で確かめる（`DESIGN_SYSTEM.md` §10.6）。

## 7. モーションの設計とFlutterの責務

### 7.1 責任の分離

Flutterが値・アクション・入力イベント・Focus・Semantics・テキスト編集・ヒット領域・オーバーレイ配置を管理する。描画は与えられた状態を描き、遷移させるだけにする。操作イベントの経路を二重にせず、一度のクリックで一度だけコールバックを発火する。

機構の動きを積極的に与える対象は、ボタンのキー機構、スイッチ、選択インジケーター、ノブ、スライダー、進捗、ドット表示、タスク状態である。表、本文、メニュー項目、入力文字は標準のWidget構成とし、動的な装飾層だけを差し替えられるようにする。

### 7.2 描画に渡す状態の初期案

各部品の描画は次の状態から決める。描画のための内部の型を公開Widgetへ露出しない。

| プロパティ案 | 型 | 用途 |
|---|---|---|
| hovered / pressed / focused | bool | 入力状態 |
| enabled | bool | 操作可能性 |
| selected | bool | 二値選択 |
| selectionState | enum相当 | unchecked / checked / mixed |
| value / secondaryValue | number 0…1 | 単一／範囲値 |
| taskState | enum相当 | idle / running / success / error / canceled |
| progress | number 0…1 | 実際の進捗値 |
| indeterminate | bool | 進捗不明の明示 |
| themeMode / contrastMode | enum相当 | テーマ・高コントラスト |
| motionScale | number 0…1 | 動きの抑制度 |

共通の状態すべてを全部品に強制せず、各部品が必要な項目だけを受け取る。

文字列や候補数によって横幅が変わる部品はFlutterでレイアウトし、描画を引き伸ばしても角や線幅が破綻しないか検証する。できない描画は規定サイズのアイコン／つまみに限定する。

### 7.3 モーション規則（初期値）

| 変化 | 時間の目安 | 動き |
|---|---|---|
| hover | 70–100ms | 輪郭・面の変化。移動は0–1px |
| press | 50–80ms | 面が約2px沈み、厚みと影が減る |
| release | 100–140ms | 元の高さへ戻る。大きく弾まない |
| checkbox / switch | 160ms | 機構が切り替わり、最終状態が明快 |
| segmented / tab | 160ms | 表示灯が点灯・消灯する（0.9.0、§5.10） |
| knob / slider | 入力へ即時追従 | release後の補間で入力を遅らせない。キー操作・クリックで値が飛ぶときだけ描画が60msで追う（0.9.0） |
| progress | 実データ同期 | 不明な進捗を百分率で捏造しない。実値どうしの間だけ120msでつなぐ（0.9.0） |
| row hover | 90ms | 塗りだけを遷移。フォーカスリングは即時（0.9.0） |
| reveal / collapse | 160ms | TreeViewの子・エラー文・SplitViewのパネルが伸縮し、下の要素を跳ばさない（0.9.0） |
| waiting | 1.6s周期 | 入力待ちの表示灯が脈動。文字でも示し、reduced motion・高コントラストでは点灯のまま（0.9.0） |
| task completion | 180–240ms | 稼働表示がチェック等へ収束する |
| overlay | 140ms | 不透明度と4pxの移動。出るときはeasing.standard、消えるときはeasing.exit。消える途中は入力を受けない（0.9.0） |

反転・連打時は現在位置から新しい状態へ移る。全遷移にキャンセル経路を用意する。アニメーションの状態遷移が業務処理の実行条件になってはいけない。

### 7.4 動きを減らす・障害時の代替

- OS設定＋アプリ設定を共通のMotionPolicyへ統合する。
- reduced motionでは移動・拡大・ループを停止し、最終状態を即時表示する。
- 処理中は静的な「処理中」ラベルと進捗値で伝える。点滅に依存しない。
- 繰り返しのアニメーションは画面外・最小化・バックグラウンドで止め、復帰時に現在の値から再開する。
- 高コントラストでは装飾的な透明や陰影を減らし、境界・文字・フォーカスを明示する。

### 7.5 部品ごとのアニメーション（0.9.0）

| 部品 | アニメーション |
|---|---|
| Button / IconButton / ToggleButton / Keycap | 押下60ms・復帰120ms、hover色の遷移90ms |
| Checkbox / RadioGroup / Switch | 選択160ms、スイッチのつまみ移動と途中反転 |
| SegmentedControl / Tabs / 選択できる行 | 表示灯の点灯・消灯160ms |
| 行・メニュー項目・Sidebar 項目 | hover の塗りは90msで遷移。フォーカスリングは遷移させず即座に出す |
| Slider / RangeSlider / RotaryKnob | ドラッグ中は実値へ即時追従。キー操作・トラックのクリック・外部更新で値が飛ぶときは、描画だけが60msで追いかける。操作中のつまみの反応。段（divisions）を持つときは、新しい段の目盛りが即座に光って伸び90ms留まり160msで戻る。つまみと数値は60msで1px沈み120msで戻る（DESIGN_SYSTEM.md §5.15） |
| SplitView | 折り畳み・展開で、パネルが160msかけて閉じる・開く。中身は幅を保ったまま切り抜かれる。ドラッグ中は即時追従。幅を変えている間の寸法線は90msで出入りし、離して600msで消え始める。reduced motion では即時（DESIGN_SYSTEM.md §5.17） |
| Annotations | 出す・隠すで、不透明度と注記の列の幅（欄の下に回したときは高さ）が160msで伸縮する。reduced motion では即時（DESIGN_SYSTEM.md §5.18） |
| RevisionMark | 印の出入りは160msで、不透明度と横に4px寄る動き。番号が詰まるときは動かさずに書き換える。reduced motion では即時（DESIGN_SYSTEM.md §5.19） |
| Guard | カバーは160msで自分の高さだけ上へ滑り、上辺の縁へ吸い込まれる。開くときは減速、閉じるときは加速。カバーの押下は60ms・復帰120ms、hover 90ms。reduced motion では即時（DESIGN_SYSTEM.md §5.20） |
| TreeView / FormField のエラー / `DetentReveal` | 増える内容は160msで伸びながら現れ、消える内容は縮みながら消えるので、下の要素が跳ばない |
| ShortcutRecorder | 記録中は表示灯が点いて1.6秒周期で脈動する。文字でも「キーを押してください」と示す |
| TreeView / DotMatrix / InlineAlert / EmptyState | 展開矢印の回転、数字・状態の切り替え |
| Progress / Button loading | 実進捗の更新は120msで前の値からつながる（読み上げは常に最新の値）。実進捗の途中は光が2秒周期で脈動。不明時は横長が流れる帯、円形が回転する弧（1.2秒周期） |
| Meter | 実値に同期するバー。境目のバーは途中まで点灯し、`active: true` では光が1.6秒周期で脈動 |
| TaskStatus | 処理中／取り消し中はドットの波（1.6秒周期）。完了・失敗・取り消しの印は縮小状態から現れる |
| Skeleton | 読み込み中の掃引（1.5秒周期） |
| JoinedFrames | 足した Frame は前の Frame（先頭なら次の Frame）から280msで芽のように出る。幅0・高さ半分から育ち、橋は細い糸から太くなる。中身は到着の終わり40%で現れる。消すときは同じ時間で加速しながら隣へ戻り、その間は入力・フォーカス・読み上げから外れる |
| Menu / Select / Popover / Tooltip / Dialog / CommandPalette / Toast | 出るときは140msで不透明度を上げながら4px移動して定位置へ。消えるときは同じ時間で加速しながら戻り、その間は入力・フォーカス・読み上げの対象から外れる。消える途中に開き直すと、その位置から戻る |

Flutterは値・イベント・編集・Focus・Semanticsを管理します。操作の結果はアニメーションの終了を待たず通知されます。
通常ボタンはSpace / Enterを離した時点で確定し、Escapeで中止できます。

処理表示の繰り返しアニメーションは、画面外・TickerMode無効・バックグラウンド・reduced motionでは止まり、フレームを要求しません。
高コントラストでは、光の脈動と掃引のような飾りの動きを止め、メーターの消灯バーを無地のグレーにします。
進捗率とメーターは実データを保ち、演出で架空の値を生成しません。
実進捗のあるTaskStatusは、点いたドットを波の間も明るく保つので、進み具合を読み取れます。
進捗未取得のTaskStatusは率を表示せず、すべてのドットの波で活動を伝えます。待機・完了後は静止します。

時間と緩急の値は `design_tokens.json` の `primitive.duration.*`・`primitive.easing.*` が正本で、`DetentDuration`・`DetentEasing` から使う。

## 8. テーマと公開APIの方針

`DetentThemeData` は色・文字・間隔・密度・形・motionを保持する。`DetentTheme` で配布し、各部品で必要な値だけ上書きできるようにする。

代表API案（実装確定ではない）:

```dart
DetentButton(label: '保存', onPressed: save, variant: DetentButtonVariant.primary)
DetentSwitch(value: autoSave, onChanged: setAutoSave)
DetentRotaryKnob(value: zoom, min: 25, max: 200, onChanged: setZoom)
DetentTaskStatus(state: taskState, progress: progress, label: '書き出し')
```

- 値を持つ部品はcontrolledを基本とし、初期値型APIを提供する場合も同時指定を禁止する。
- `FocusNode`、`autofocus`、`semanticLabel`、tooltip、enabled/readOnlyを適切な部品に公開する。
- 状態管理の差し替えを可能にするが、内部実装を無制限に公開しない。
- 通常の部品は明示的なglobal initなしに使える。

構成案:

```text
lib/detent_ui.dart
lib/src/foundation/  # theme, tokens, focus, semantics, motion
lib/src/controls/
lib/src/inputs/
lib/src/navigation/
lib/src/layout/
lib/src/data/
lib/src/feedback/
example/            # 全状態を切り替えられるデスクトップギャラリー
test/
```

## 9. 性能・品質の受け入れ条件

- 基準は60Hzで1フレーム16.7ms以内を目標とする。検証機のCPU/GPU/OS/DPIを明記し、profileモードのp95 build/rasterをそれぞれ記録する。現時点で性能達成済みとはしない。
- アニメーションでWidgetツリー全体を再構築しない。非表示・最小化・非アクティブな処理のループを停止する。
- 50個の操作部品を配置した画面、10個の同時進捗、大量行一覧を別シナリオで計測する。
- インスタンスの可変状態は共有しない。listenerとcontrollerをdisposeする。
- 文字倍率100/150/200%、DPI100/150/200%、ライト／ダーク／高コントラスト／reduced motionで確認する。
- 日本語IME・長い文字列・スクリーンリーダー・キーボードのみの操作を対象OSごとに確認する。
- 意味のあるテスト: 状態の組み合わせ、cancel、二重発火防止、外部値更新、フォーカス復帰、値制約、reduced motion。goldenテストはアニメーションの時間を固定する。
- 各P0部品に用途・API例・全状態・キーボード操作・Semantics・reduced motion時の挙動を記載する。

### 9.1 自動テストの範囲と性能の確認（0.9.0）

部品のテスト: 押下cancel・二重発火抑制・外部値更新・キーボード・数値制約・通知タイマー・
表の遅延構築・メニュー終了・操作部の移動・途中反転・フォーカス維持、処理表示のループの画面外／背景／reduced motionでの停止と再描画範囲。
ギャラリーは全19ページを4テーマと文字200%で描き、55部品のカードがそろっていることと、幅390 / 1024 / 1920でページを切り替えられることを確認します。画面作例は保存・取り消し・削除などの流れをテストします。
OS実機のIME・スクリーンリーダー・DPI・性能測定は別途必要で、Verified認定ではありません。

ギャラリーのデバッグ実行には開発用の負荷が含まれます。性能の確認は profile ビルドで行います。

```sh
cd example
flutter run --profile -d web-server --web-port 48732 --dart-define=DETENT_PERF=true
```

`DETENT_FRAME` に5秒区間のフレーム数、Flutter build / raster の中央値と95パーセンタイルを出力します。
通常の起動では計測しません。
処理表示のアニメーションは再描画境界で分離し、画面外では止めます。

## 10. 段階的な制作順

1. **基盤と試作**: tokens、Theme、Focus、MotionPolicy。Button / Switch / Knobの3部品で見た目・動き・reduced motionを検証する。
2. **P0**: 一覧のP0部品を揃え、フォーム＋一覧＋ダイアログの代表画面を構成する。
3. **P1**: ナビゲーション、ツリー、コマンド、分割、ドット、タスク状態を追加する。
4. **P2**: RangeSlider / Meterを利用用途に合わせて追加する。
5. **統合**: ATELIER-STUDIOの小さい1画面から導入し、旧UIとの併存・段階移行を行う。全画面の一括置換は前提にしない。

## 11. 未確定事項

DS名はDetent Design System、パッケージ名はdetent_uiに確定。接頭辞の最終名称、Flutterの固定版、正式サポートOS、配布方法、ATELIER-STUDIOで最初に置き換える画面は実装開始時に確定する。黄色は初期案であり、Nothingの嗜好を踏まえた赤アクセントのテーマも後から独立して比較できる。

## 12. 参照

- https://www.aulastar.com/mechanical-keyboard/1012.html
- https://www.aulastar.com/uploads/allimg/20261023/1-261023153922K4.jpg
- https://www.aulastar.com/uploads/allimg/20261023/1-261023153923A0.jpg
- https://www.aulastar.com/uploads/allimg/20261023/1-261023153924364.jpg
- https://rive.app/marketplace/28160-53178-audio-player/
- https://rive.app/marketplace/21638-40721-interactive-car-ui/
- https://rive.app/marketplace/20457-38476-mini-keyboard/
- https://rive.app/marketplace/11636-22271-riskoxide/
- https://nothing.tech/
- https://nothing.tech/products/headphone-1-pro

参考はデザイン分析のために使用する。外部の画像・アニメーション素材・ブランドフォントの再配布権を取得したことは意味しない。今回のデザインは外部画像を埋め込まず、独自のベクター部品で作成する。
