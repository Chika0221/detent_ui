# Detent Design System

> 運用変更（2026-11-26）: デザインの正本をコードへ移しました。値は `design_tokens.json`、見た目はFlutterギャラリー（`example/`）とそのスクリーンショットで確認します。旧デザインファイル（`design_system.pen`）と、そこから書き出した画像・検証結果は削除しました。手順は §4 を参照してください。

> 実装追記（0.9.0 / 2026-11-26）: 部品をトークンへ揃え（文字の役割・状態色・角丸・余白）、ギャラリーを仕様書の体裁へ変更。判断の理由は §5.1–5.3 と §5.7。

> 実装追記（0.9.0 / 2026-11-27）: 選択の表し方を表示灯（`DetentSelectionLamp`）に統一した。判断の理由は §5.10。

> 実装追記（0.9.0 / 2026-11-27）: Perforation（穴）を「掴む所（Grip）」と「筐体の刻印（Mark）」の二つに絞り、SplitView・ListRow・StatusBarへ組み込んだ。額縁・反応・情報表示の部品は削除。判断の理由は §5.8。

> 実装追記（0.9.0 / 2026-11-30）: 部品の遷移時間とカーブを `primitive.duration.*` と `primitive.easing.standard` に揃えた（`DetentDuration` / `DetentEasing`）。選択・表示灯・展開・数字の切り替えは Selection 160ms、hover の色は Hover 90ms、完了の印は Complete 220ms。判断の理由は §9。

> 実装追記（0.9.0 / 2026-11-30）: オーバーレイ（Menu・Select・Popover・Tooltip・Dialog・CommandPalette・Toast）に出入りの動きを付けた。判断の理由は §9。

> 実装追記（0.9.0 / 2026-12-02）: 並べた Frame を橋でつなぐ `DetentJoinedFrames`（C52）と、その出入りの時間 `primitive.duration.join`（280ms）を追加した。判断の理由は §5.14。

> 実装追記（0.9.0 / 2026-11-30）: 行のhover、開閉による伸縮（TreeView・エラー文・SplitView、`DetentReveal`）、ShortcutRecorderの記録灯、値が飛ぶときの追従（Slider・Knob・Progress）を追加した。判断の理由は §9。



> 実装追記（0.5.0）: C01–C48のFlutter Widget、トークン生成、ギャラリーを追加しました。以下はデザイン版0.4策定時の記録です。現在のAPIはREADME.md、実装の細部と検証範囲はSPECIFICATION.md §6.2・§7.5・§9.1を参照してください。
> 実装追記（0.6.0）: 可変数字、処理表示の画面外／背景停止、reduced motionの静止表示を追加。動きの細部と検証範囲はSPECIFICATION.md §7.5・§9.1を参照してください。
> 実装追記（0.7.0）: Material Widget依存を除去しWidgetsAppのみで利用可能にしました。Select / ComboBoxの候補パネルを共通化し、Keycapにunits（1u / 1.5u / 2u等）を追加。寸法と使い方はSPECIFICATION.md §6.2を参照してください。
版: 0.4 / 2026-10-30 / 状態: 設計基盤ドラフト

## 1. システムの目的

Flutterのデスクトップアプリで、一貫した画面を継続して設計・実装・改善するための共通基盤とする。既存の「触覚的なインダストリアルUI」、Manrope＋IBM Plex Sans JP、基本padding 8pxを継承する。見た目だけでなく、選び方、組み合わせ方、振る舞い、変更方法を定義する。

DS名は **Detent Design System**、Flutterパッケージ名は **`detent_ui`** に確定した。保存先は既存の `~/dev/flu/packages/new_ui_pack/` とする。

今回の成果物は設計・トークン・パターン・運用仕様。Flutter Widget、実行可能な `.riv`、コード生成パイプライン、OS実機検証は未実装である。「デザインシステムとしての設計基盤」と「利用可能な実装ライブラリ」を区別する。

## 2. システムの5層

| 層 | 定義するもの | 利用者が判断すること |
|---|---|---|
| Foundations | 色、書体、余白、形、アイコン、動き | どの表現がこのシステムらしいか |
| Semantic tokens | 役割とテーマに応じた値 | その色や寸法は何を意味するか |
| Components | 再利用可能な部品と状態・操作契約 | どの部品を選ぶか |
| Patterns | 複数部品で構成する画面・タスク | 部品をどう組み合わせるか |
| Governance | 変更、審査、版、移行、品質 | 一貫性をどう維持するか |

部品を追加する前に、既存の部品・variant・パターンで解けるか確認する。業務データやアプリ独自の状態はホスト側に置く。

## 3. 設計原則と判断基準

1. **構造を見せる。** 操作面、表示面、領域の境界に意味を持たせる。
2. **入力に応える。** 動きは操作や実状態に同期し、待ち時間を作らない。
3. **色を役割に割り当てる。** 黄色は実行・保存などの主要操作、選択はニュートラルな面と文字の強弱、赤は危険・失敗、緑は完了。形・文字を併用する。
4. **読めることを優先する。** 通常の文字をドットや装飾書体に置き換えない。
5. **密度を選べる。** デスクトップの情報量と、読みやすい操作領域を両立する。
6. **仕組みを共有する。** 新しい画面ごとに色・角丸・動きの規則を作らない。

Nothingの構造美、AULAの操作モジュール、提示されたUI作例の反応性を着想源とする。固有のロゴ・書体・製品形状をコピーしない。

## 4. トークンの構造と正本

正本は `design_tokens.json`。`design_tokens.resolved.json` は参照を解決した確認用スナップショット。部品の見た目の正本はFlutter実装とギャラリー（`example/`）とする。

```text
primitive.color.yellow.base
       ↓
semantic.light.color.action.primary
       ↓
component.light.button.primary.background
       ↓
DS/Button/Primary → Settings / Task / Workspace
```

| 名前空間 | 役割 | 例 |
|---|---|---|
| primitive | 素材となる値 | space.s8、font.latin、color.neutral.500、color.yellow.base |
| semantic.light / dark | 標準テーマの用途 | color.text.primary、color.border.control |
| semantic.highLight / highDark | 高コントラストテーマの用途 | color.bg.raised、color.focus.ring |
| component | 部品に適用する役割 | button.primary.background、input.padding |
| density | 密度ごとの寸法 | standard.controlHeight、compact.controlHeight |
| motion | 動きを減らす場合を含む方針 | reduced.duration、full.loopWhenVisible |
| layer | 重なりの相対順序 | popover、menu、dialog、tooltip |

`$type`・`$value`・`{path.to.token}` の参照にはDTCG 2025.10の語彙を用いる。色はsRGBまたはOKLCHのオブジェクト（色の原色はOKLCH、§5.12）、寸法は値とpx、時間は値とmsで保持する。テーマの切り替えは本プロジェクトの明示的な名前空間による。外部ツールのテーマ解決や仕様の全機能を実装したと主張しない。

値の変更は次の順で行う。

1. `design_tokens.json` を編集する。
2. `python3 tool/generate_tokens.py` で `tokens.g.dart` と確認用スナップショットを再生成する。OKLCHの色はここでsRGBに変換する。
3. `python3 tool/validate_tokens.py` で参照の解決と代表的な色の組み合わせのコントラストを確かめ、`token_validation.json` を書き直す。基準を割る組があると失敗する。
4. 部品・ギャラリーを修正し、`flutter analyze` とテストを通す。
5. `tool/update_screenshots.sh` でギャラリーのスクリーンショットを撮り直し、変更前（`build/screenshots/before/`）と比較する。
5. README・仕様・registryの記述を同じ版へ更新する。

自動同期のCIはなく、スクリーンショットとレポートを更新する運用とする。生成物（`tokens.g.dart`）だけを直接変更して正本へ戻さない変更を避ける。

## 5. Foundations

### 5.1 色とコントラスト

- canvas / raised / inset / displayで背景の役割を分け、hoverと一時的な強調には `state.hover` を使う（§5.12）。入れ物と窓の領域は塗らない（§5.11）。
- border.subtleは非操作の区切り。入力枠や選択の識別にはborder.controlを使う。
- text.primary / secondary / inverseを用途で選ぶ。disabled用の低コントラスト文字を補足本文へ流用しない。
- primaryの黄色上には濃色の文字を使う。黄色だけの線をフォーカス表示にしない。
- 状態色をグラフのカテゴリ色へ無条件に流用しない。データ可視化を追加する際は系列用トークンと凡例・線種を別途定義する。
- 本文は4.5:1、操作の識別に必要な境界・状態・フォーカスは3:1以上を基準に確認する。

- 警告は `status.warning`（light #9A5300 / dark #E8A25C）、情報は `status.info` を使う。主要操作の黄色を警告へ流用しない。危険色の面の上の文字は `status.onDanger` とする。（0.9.0）

代表的な前景／背景の組み合わせ（4テーマ×21組）のコントラストを `tool/validate_tokens.py` で計算し、`token_validation.json` に記録する。これは指定した色の組み合わせの確認であり、全画面のWCAG適合やスクリーンリーダー対応の認証ではない。

### 5.2 文字

| 役割 | 英数字 | 日本語 | サイズ / weight |
|---|---|---|---|
| Page | Manrope | IBM Plex Sans JP | 32 / 600 |
| Section | Manrope | IBM Plex Sans JP | 20 / 500 |
| Component title | Manrope | IBM Plex Sans JP | 14 / 600 |
| Body | Manrope | IBM Plex Sans JP | 14 / 400 |
| Control | Manrope | IBM Plex Sans JP | 14 / 500 |
| Caption | Manrope | IBM Plex Sans JP | 12 / 400 |
| Label | Manrope | IBM Plex Sans JP | 12 / 600・字間0.6・等幅数字 |
| Instrument value | Manrope / 独自ドット | 通常は英数字 | 20–48 / 500 |

Flutterでは `DetentTypography` の `page`・`section`・`componentTitle`・`body`・`control`・`caption`・`label`・`readout` が上の行に対応する（0.9.0）。部品で `fontSize` を直書きしない。Labelは部品名・番号・単位など短い刻印に限り、本文へ使わない。

単位、ショートカット、数字にも同じ書体を使う。ドット文字は短い数値や状態に限定する。実装ではテキスト倍率200%でも操作と内容を失わず、フォントのライセンスを配布物へ含める。

### 5.3 余白・形・アイコン

- 基本gapと操作部の上下paddingは8px。ボタン・入力欄の左右paddingは12px（control.paddingInline）。セクション間24px、パネル間16px、ページ内側24pxを標準案とする。
- 標準操作高さ40px、compact32px、comfortable44px。compactはキーボード・マウス中心の密な領域で明示的に選ぶ。
- 入力・ボタンの角丸6、メニュー8、パネル10、筐体14、細い位置マークやメーターの目は2。円やピルは機構・選択に用途を絞る。Flutterでは `DetentRadius` の定数を使い、これ以外の値を部品に書かない（0.9.0）。
- 線幅1、キーの見かけの厚み2、フォーカス幅2＋offset2。これらは8px刻みの対象外。
- Lucide 16pxを基準にする。文字記号の「＋」「歯車」等でアイコンを代用しない。
- アイコンのみの操作にはtooltipとsemantic labelを設ける。

### 5.4 フォーカスの色

フォーカスは青を使わず、ライトでは#5F6765、ダークでは#C4CBC7のニュートラルなグレーを使う。高コントラストでは明るい背景に黒、暗い背景に白を使う。2pxの輪郭と2pxのoffsetを維持し、黄色の選択面と区別する。意味のあるフォーカス表示を消したり、色だけを極端に薄くしたりしない。

### 5.5 Elevationと配置領域

厚みのある部品は、操作面、描画される本体、フォーカスを含む配置領域を分ける。

| 領域 | 標準ボタン | 用途 |
|---|---|---|
| Surface | 高さ40px | 文字・アイコンの中央揃え、押下する面 |
| Physical body | 高さ42px | 操作面40px＋下方向の底面2px |
| Layout bounds | 高さ50px | 本体42px＋上下各4pxのフォーカス領域 |

幅にも左右各4pxを加える。操作面幅144pxのボタンなら配置幅は152px。4pxはfocus stroke 2px＋offset 2pxであり、内容のpadding 8pxとは別の領域である。

通常・hover・押下・フォーカスで配置領域を変えない。押下中は面だけを2px動かし、底面と周囲の部品を動かさない。親のpaddingやgapは50pxの配置領域の外側から測り、フォーカス時だけmarginを追加しない。

横並びでは操作面の中央を揃え、親の行の高さには最大の配置領域を確保する。入力欄の40pxと、厚み付きボタンの配置領域50pxを同じ高さとして扱わない。

`component.*.button.height` は配置高さ50pxを表し、操作面には `button.surfaceHeight`、本体には `button.physicalHeight` を使う。`semantic.*.dimension.control.height` は既存の操作面・入力の40pxとして保持する。

ノブとスライダーは、底面・目盛り・つまみの実外形の和集合を取り、フォーカス領域を加える。浮く板を含めblur shadowは使わない（§5.11）。底面を描く部品でも、操作面だけの寸法でclip・配置を決めない。装飾の影をhit test領域として扱うかは入力契約と分離する。

DS08に、上の部品→厚み付きボタン→下の部品をgap 8pxで縦積みした確認用パターンを追加した。3状態とも子要素のy位置は8 / 56 / 114px、高さは40 / 50 / 40pxを想定する。Flutter実装での検証は別途必要である。

### 5.6 作業面と選択の統一（2026-11-05）

Operateの画面では、筐体（bg.chrome）、作業面（bg.canvas）、操作面（bg.raised）の明度差で領域を分ける。選択はselection.surfaceとselection.foreground、キーの底面はdepth.keyを使い、黄色を装飾へ流用しない。ライト・ダーク・高コントラストの値は正本トークンで定義する。

高コントラストは正本に値を保持し、通常テーマの描画確認とは分けて扱う。

選択面の濃さ（2026-11-26改訂）: 旧値（light `#DDE1DC` / dark `#414A46`）は操作面との比が1.27 / 1.26で、ToggleButtonやSegmentedControlの選択を面だけで見分けにくかった。light `#B5BDB8` / dark `#56615B`（操作面との比1.84 / 1.78、選択文字との比8.15 / 5.83）へ濃くし、選択中のラベルをsemibold（600）にして文字の強弱でも示す。暗いテーマでは明るい文字の4.5:1を保ったまま面だけで3:1を得られないため、面と文字の太さを併用する。下辺に位置マークを置く案は、書式トグルの下線と誤読されるため採用しなかった。SegmentedControlは後に選択面を使わない形へ改めた（§5.9）。0.9.0（2026-11-27）で選択の表示は表示灯へ統一し、選択面は選択に使わなくなった（§5.10）。

選択されたタブには細い位置マークを添える。キーボードフォーカスは選択とは独立した2pxの外周とし、両方を同時に示せる。切り替え操作は既存の押し込みを維持し、選択面を過度に暗くしない。密度調整はノブと直接入力で行い、同じ値のドット表示とスライダーを重ねない。

今回の変更範囲はPenの共通部品・見本・Material instrument画面、正本トークンと生成定数。Flutter Widgetの状態描画や入力動作の移行は別作業であり、静止画の確認で動作検証を代替しない。

### 5.7 見せ方の方向：仕様書の体裁（2026-11-26）

部品をそのまま並べると、どの面も同じ重さの枠付きカードになり、触れる部品と説明の区別が弱かった。同じギャラリー画面で二案を撮って比べた。

- A 計器盤：地より一段明るい板を枠なしで並べる。部品は前に出るが、板の高さが揃わない行が目立った。
- B 製図台：面をやめて罫線で区切る。高さのずれが目立たず、厚みを持つのが操作部品だけになる。

Bを採用し、Teenage Engineeringの製品ページのような洒落た印象へ寄せた。節は2pxの罫線と「01」のような等幅の番号、部品は1pxの罫線の下にLabel書体の部品名と右端のC番号を置く。余白を広く取り、色は主要操作の黄色と状態色に限る。作例のミニチュア（AppShellなど）には細い枠を付け、ページそのものと区別する。

見本の記録：Teenage Engineering（OP–1）、Ableton Live、Bitwig Studio、VitsœのRamsの10原則の原文を読んだ。取得できたのは文字だけで、画面写真は実見できていない。TEについての「番号付きの見出し・小さく字間を開けたラベル・細い罫線・色の制限」は既存の知識による判断であり、実物での確認は未了とする。Ramsの原則からは「構造を分かりやすくする」「控えめにする」を、罫線と刻印ラベルの根拠として採った。

Switchは既定を縦のスライドスイッチとした。暗い凹みの溝に、溝の半分を占める大きなつまみを置き、現実の機材のスイッチを少しデフォルメして読めるようにする。つまみはSliderのつまみと同じ明るい角丸（4）とずれた底面で描き、印は1本だけにする。二つの位置には目盛りの短い線を引き、ON / OFFを刻印する。形はSliderと変え、つまみ・目盛り・色の使い方で雰囲気を揃える。状態はつまみの位置と刻印の強弱（ON / OFFのどちらが濃いか）で示し、色に頼らない。`axis: Axis.horizontal` は同じスイッチを横に置いた形（右がON、両端にOFF / ON）で、旧来のピル型は廃止した。Slider・RangeSliderの縦型はオーディオミキサーのフェーダーを手本とし、横型のつまみをそのまま90度回した形（下が最小、目盛りは右）にした。

RotaryKnobは、ギャラリーで三案（ミキサーのつまみ・計器の弧・デフォルメ）を同じ値に連動させて実際に操作し比べ、計器の弧を採用した。外周の弧はSliderと同じ5pxで値まで濃く埋まり、量が一目で分かる。数値はミキサー案と同じくつまみの下に置き、つまみの面を指針と目盛りに空ける。

この体裁はギャラリーと画面作例の見せ方であり、部品のAPIは変えない。部品の内側では行ごとの枠をやめ、構造の境界だけに線を使う（原則1）。

ギャラリーの構成（2026-12-01）：面（§5.11）と色（§5.12・§5.13）を作り変えたあと、ギャラリーを作り直した。1枚の長いページに部品だけを並べていたため、色・文字・面などの基礎と、§10の画面パターンがどこにも見えなかった。

- 基礎・部品・画面作例の3部18ページとし、この文書と同じ順に読めるようにした。サイドバーで1ページずつ切り替え、1枚の長いページにはしない。
- 部品のカードは、上の段に触れる例、細い罫線の下に状態（種類・選択・無効・エラー・色調など）を止めて並べる。hover・押下・フォーカスは止めて見せられないので、触って確かめる。
- 画面作例は §10.2–10.6 の5つ。素材ワークスペースは §10.3 の一覧と詳細として作り直し、読み込み中・空・検索結果なし・エラーを切り替えられるようにした。

### 5.8 Perforation：掴む所と筐体の刻印（2026-11-27）

旧版のPerforationは、内容の額縁（Surface）、ポインタや通知への反応（Resonance）、進捗・レベル・接続状態の表示（SpeakerMatrix）を同じ点の並びで表していた。どれも同じ見た目のため、穴を見ても意味が一つに決まらなかった。点灯に黄色を使い、主要操作の色（原則3）とも衝突していた。進捗や状態はProgress・Meter・TaskStatusと二重になっていた。

実物の機材で穴が開いているのは、指を掛ける所、スピーカーや通気口のような筐体そのもの、音や光が通る窓の三つである。ギャラリーで三案（Grip・Grille・Mark）を作例にして比べ、GripとMarkの二つだけを採用した。Grille（表示面に信号の量を点灯）は、値の表示をMeterと二重にするため採らなかった。

| 役割 | 部品 | 置く所 | 見た目 |
|---|---|---|---|
| P1 Grip | `DetentGrip`（C49） | SplitViewの境界、並べ替えできるListRowの行頭 | 穴 xs 2px・間隔4px・2列（太さ8px）。普段は地の穴の色、ホバー・ドラッグ・フォーカス中は `text.primary` で埋まる |
| P3 Mark | `DetentChassisMark`（C50） | StatusBarの右端。1ウィンドウに1つ | 52×14px、穴 sm 3px・六角配置。色・動き・Semanticsなし |

- 穴は「動かせる」か「機材の印」かのどちらかだけを表す。値、状態、装飾、ポインタへの反応には使わない。
- Gripが反応するのは、実際に動かせる所だけ。動かせない穴が光ると原則2（入力に応える）の反応と区別できない。
- Gripの点灯は黄色ではなく文字色とする。黄色は主要操作だけに使う（原則3）。
- 並べ替えはドラッグだけに頼らない（§8）。ListRowはGripのドラッグ、Alt+↑↓、支援技術のカスタム操作で同じ結果になる。
- SplitViewの境界は8pxから12px（Grip 8px＋左右2pxのフォーカス縁）に広げた。フォーカス中は縁を2pxのフォーカス色にする。
- Markは筐体（ウィンドウ）の印であり、パネルやカードごとには刻まない。幅が足りないときは内容を優先して表示しない。同じウィンドウに二つ目のStatusBarを置くときは `showMark: false` とする。
- トークンは `perforation.grip.*` と `perforation.mark.*`。点灯色 `perforation.color.*.active` は `text.primary` を参照し、反応用の `perforation.motion.*` は削除した。

削除した部品：`DetentPerforationSurface`（C49旧）、`DetentResonanceGrid`（C50旧）、`DetentSpeakerMatrix`（C51）、`DetentHole`。C49・C50の番号はGrip・ChassisMarkに付け直した。移行先はREADMEに記載する。

### 5.9 SegmentedControl：刻み目付きの溝とスライドキー（2026-11-27）

> 同日に §5.10 の表示灯へ置き換えた。以下は当時の記録。

旧版は外枠・8pxの余白・内側の操作面で枠が二重になり、他の部品より重く見えた。選択面（selection.surface）も灰色のくすんだ面で、浮いているのか凹んでいるのかが曖昧だった。ギャラリーで14案を作例にして比べ、刻み目付きの溝（旧案M）を採用した。

- 外枠は描かない。部品全体が一本の凹んだ溝で、高さは操作の高さ＋4px（standardで44px）。
- 選択肢の境目には、溝の上下に短い刻み目を入れる。名前のとおりの戻り止め（detent）を見た目で示す。
- 選択は浮いたキーで示す。Sliderのつまみと同じ作り（bg.raised・depth相当の2pxの底面・border.control の輪郭）で、左右に2本ずつ滑り止めの線を持つ。220msで刻み目から刻み目へ滑り、押している間は1.5px沈む。
- 選んでいないラベルは text.secondary、選んだラベルは text.primary の semibold。選択の識別はキーの輪郭（溝に対して3.2:1以上）と文字の強弱で行い、selection.surface は使わない。
- 溝の地は、ライトでは bg.surface のまま、ダークでは bg.surface に border.control を25%混ぜる。ライトで同じように混ぜると text.secondary が4.17:1になり本文の4.5:1を割るため、凹みは内側上辺の影で表す（ライト4.64:1、ダーク4.92:1）。
- 採らなかった案：一枚板と仕切り線（立体の語彙から外れる）、表示灯（選択を色の点に頼る）、液晶窓・墨塗り反転（他の部品より強く、画面の主役を奪う）、上辺の位置マーク（§5.6の下辺マークと同じく、他の印と紛らわしい）。

### 5.10 選択の表示灯（2026-11-27）

選択の表し方が部品ごとに違っていた。Sidebar・ListRow・TreeViewは灰色の面とチェック、Select の候補は別の濃さの面とチェック、SegmentedControlは溝の上の浮いたキー、Tabsは浮いたタブと下線、NavigationRail・ToggleButtonは灰色に沈んだキーで、少なくとも4通りあった。

ギャラリーとは別の比較用アプリで、同じ8部品（Sidebar・ListRow・TreeView・Select の候補・SegmentedControl・Tabs・NavigationRail・ToggleButton）に8案を当てて、ライトとダーク、フォーカスとの重なりを比べた。案は、A キーに一本化、B 面の濃さと文字の太さ、C 位置マーク、D 押し込まれたまま、E 墨塗り反転、F 表示灯、G 輪郭で囲う、H 役割で使い分け。F を採用した。

- 選べる項目の先頭に、直径6px（`selection.lamp.size`）の灯を置く。選んだ項目は `text.primary` で塗り、選んでいない項目は `border.control` の1pxの輪郭だけにする。灯と内容の間は8px（`selection.lamp.gap`）。
- 選んだ項目の文字は semibold にする。選択に面を塗らず、浮かせたり沈めたりもしない。
- 灯は黄色にしない。黄色は主要操作だけに使う（原則3）。
- 消灯の輪郭（`border.control`）は、置かれる面に対して3:1以上ある（ライト：canvas 4.04 / surface 3.58 / raised 4.30、ダーク：canvas 5.86 / surface 4.89 / raised 3.75）。
- 灯はどの状態でも同じ大きさなので、選択が変わっても配置がずれない。点灯・消灯は160ms（`primitive.duration.selection`）。
- 移動先（Sidebar・NavigationRail・Tabs）にも `›` や `✓` を付けない。Select / ComboBox の候補は値を選んで閉じる部品なので、`✓` を残す。
- TreeViewの灯は字下げの後ろに置き、階層を崩さない。並べ替えできるListRowは、行頭のGripの後ろに灯を置く。選べない行（`onPressed` なし）には灯を付けない。
- 選択とフォーカスは別の印で示す。フォーカスは従来どおり2pxの外周で、灯と重ならない。
- Tabsの未保存の印は、灯と見分けるため ` •` から ` *` に改めた。NavigationRailはアイコンの下にラベルを出す。
- DataTableはチェックボックスの列が選択を担うので灯を付けず、選んだ行の文字を semibold にする。CommandPaletteで強調中のコマンドは一時的な強調で、選択ではないため面のままにする。
- Checkbox・RadioGroup・Switchと、メニューのチェック項目は、値そのものを形で示す部品なので灯を付けない。`selection.surface` はCheckboxの塗りにだけ残る。
- APIの変更：`DetentTile(lamp: true)` で行に灯を付ける。`DetentButton.selected` と `DetentIconButton.selected` は `bool?` とし、`null` は通常のボタン、`true` / `false` は灯付きの切り替えとした。
- 比較で見えた弱点：灯は小さく、離れると見落としやすい。Badgeの状態ドットとも形が近い。Badgeは状態色で塗り、灯は墨色と輪郭だけにして区別する。見落としは文字の semibold で補う。
- 採らなかった案：A は一覧やツリーで浮いた行が重い。B と D はライトで面が淡く、選択が弱い。C はSegmentedControlやToggleButtonで下線に見える。E は強すぎて主要操作の黄色を食う。G はフォーカスの外周と区別しにくい。H は規則が三つになり、Tabsのような境目の部品で迷う。

### 5.11 面と窓の領域（2026-12-01）

面の扱いが部品ごとにばらばらだった。12か所で生の `Container` が色・角丸・輪郭をその場で組み合わせ、`raised` は操作面（押せるキー）と浮く板（Toast・メニュー・Toolbar）の両方に使われていた（原則1と食い違う）。`DetentPanel` は枠付きのカードのままで、§5.7 が避けた「どの面も同じ重さの枠付きカード」に戻りやすかった。ライトでは `canvas` との差が `surface` で1.13:1、`chrome` で1.05:1しかなく、面の色の差だけでは領域の境目が読めない。

基本の入れ物は `DetentFrame`（C51）とする。

- 塗らない。置かれた地がそのまま見えるので、どの地の上でも同じ部品が使える。
- 角丸は `radius.frame`（8）。中に置く角丸6の操作部品より小さくしない。
- 輪郭は1pxの `border.subtle`。`border.control` にすると入力欄やボタンに見えるため使わない。区切りの線で、操作の識別に要る境界ではないので3:1の対象外（§5.1）。
- 触れられない。hover・押下を持たせず、押せる板が要るときはTileやButtonを使う。アウトラインのボタンと見分けがつかなくなるのを防ぐ。
- 入れ子にしない。中を分けるときは枠を重ねず `DetentDivider` で区切る（§5.9 で消した「枠の二重」を再発させない）。
- `DetentPanel` はFrameに見出しと足元を付けたものとし、塗りをやめた。`inset` は意味がなくなったので非推奨とした。

面を塗るのは、次の4つの例外だけとする。判定は上から順に行う。

| 例外 | 対象 | 塗らない理由が成り立たない訳 | 扱い |
|---|---|---|---|
| A 窓の領域 | AppShellのnavigation・inspector、NavigationRail、Toolbar、MenuBar、StatusBar | 窓の端に接するので、四辺の輪郭は窓の縁と二重になり、角丸も意味を持たない | 塗らずに `canvas` のまま。作業面に向いた一辺だけに1pxの `border.subtle` を引く。角丸なし |
| B 浮く板 | Menu・DropdownMenu・ContextMenu・Popover・Tooltip・Toast・Dialog・CommandPalette | 塗らないと後ろの内容が透ける | `raised` で塗り、輪郭と角丸（Menu系 `menu`、Dialog `panel`）を付ける |
| C 表示窓 | Meter・DotMatrix・TaskStatusの大きい表示 | `display` の色が「値を読む所」という意味を持つ | `display` で塗る |
| D 状態の面 | InlineAlert・Badge | 状態色の輪郭と薄い塗りが伝える内容そのもの | 今の形のまま |

A は、ギャラリーとは別の見比べで11案を並べて決めた。領域の塗り（`surface` / `chrome`）と境目（罫線あり / 色の差だけ）の4通りに加え、塗らずに罫線だけ（E）、キーの底面の色の段差、刻んだ継ぎ目、作業面を明るくする、境目をGripにする、作業面だけ枠で囲む、筐体に板を並べる、を比べた。E を採り、Toolbar・StatusBarにも同じ規則を通した（Toolbarは下辺、StatusBarは上辺）。

- これで窓の中で塗りを持つのは操作部品と例外 B〜D だけになり、厚みを持つのは操作部品の底面だけになる（§5.7 の製図台を窓全体に広げた形）。
- 領域の罫線は AppShell が引く。navigation・inspector に置く内容は自分で縁を描かない。NavigationRail も塗りをやめ、縁は AppShell に任せる。
- 採らなかった案：塗りの色だけで分ける案はライトで境目が読めない（chromeで1.05:1）。surface で塗る案は StatusBar と色がつながって作業面を囲む太い枠に見える。作業面だけ枠で囲む案と板を並べる案は、中の Frame と枠が入れ子になる。境目を Grip にする案は、幅を変えられない境目では誤った手掛かりになる。
- `bg.chrome` はこのとき SplitView の取っ手に残したが、§5.12 で廃止し、取っ手も塗らないことにした。

浮く板の影（2026-12-01）：Menu・Select の候補・Dialog・Toast は影なしで、`raised` の塗りと `border.control` の輪郭だけで描いていた。blur の影（`DetentSurface.elevation`）を使うのは入力欄の右クリックメニューだけで、そこには輪郭がなかった。同じ場面（同じ raised の入力欄とボタンの上に候補を重ねる）で6案を比べ、P0 輪郭だけを採った。

- 浮く板は影を付けない。`raised` の塗り、1pxの `border.control` の輪郭、角丸（Menu系 `menu`、Dialog `panel`）で描く。後ろが同じ raised でも、`border.control` は raised に対して3:1以上ある。
- 右クリックメニューも同じ形にそろえた。`DetentSurface.elevation` は効果をなくして非推奨とした。
- 厚みを持つのは操作部品の底面だけ、という上の規則を浮く板にも通す。Dialog の後ろの幕（黒40%）は重なりの順序を示すものとして残す。
- 採らなかった案：底面の段差（P1）は板が押せるキーに見える。柔らかい影（P2）はダークで沈み、テーマごとに影の濃さのトークンが要る。硬い影（P3）は製図の語彙には合うが、板ごとに右下へ重さが寄る。影だけ（P4）は他の板と作りがそろわない。地色の縁取り（P5）は重なりの縁ははっきりするが、輪郭だけで足りる場面で線が一本増える。
- `DetentMenuBar` は窓の領域（例外 A）なので、塗りと角丸の枠をやめ、窓の幅に広げて下辺の罫線だけにした（§5.11 の当初の変更から漏れていた）。

### 5.12 色の仕組み：緑の一本のスケール（2026-12-01）

面の扱いを変えたあと（§5.11）、背景の5段のうち `bg.surface` は hover・一時的な強調・凹んだ地・穴を薄める先の4役を兼ね、`bg.chrome` は SplitView の取っ手の1か所だけになっていた。原色は物の名前（shell・key・line）と `dark〜`・`high〜` の別名が混ざり、OKLCHで測ると色相が明るい所でH 106〜122、中間でH 152〜179、暗い所でH 229〜248とばらけていた。色を足すたびに場当たりで値を決めるしかなかった。

互換は守らず、`detent_ui` と `detent_ui_omarchy` を一緒に作り直した。値はギャラリーとは別の見比べで決めた。

- 原色のグレーは一本のスケール `primitive.color.neutral.0`〜`1000`（50刻みの21段）とし、ライトもダークもここから段を選ぶ。正本はOKLCHで書き、`tool/generate_tokens.py` がsRGBに変換する。
- 色相はH 160（緑）にそろえた。明るさに沿って色相を流す案（暖→緑→青）と、青（H 240）にそろえる案も比べ、規則の単純さで緑を採った。
- 彩度は低く抑え、中間の段で0.007、両端で0.003に向かって細くする（`C = 0.003 + 0.004·exp(−(L−0.6)²/(2·0.18²))`）。
- 背景の役割は `bg.canvas`・`bg.raised`・`bg.inset`（凹んだ地：SegmentedControlの板）・`bg.display` と、状態の `state.hover`（hoverとキーボードでの一時的な強調）にした。`bg.surface` と `bg.chrome` は廃止し、SplitViewの取っ手も窓の領域と同じく塗らない。inset と hover は今は同じ段（ライト200 / ダーク850）だが、役割が違うので名前を分けた。

| 役割 | ライト | ダーク |
|---|---|---|
| bg.canvas | neutral.100 | neutral.950 |
| bg.raised | neutral.50 | neutral.800 |
| bg.inset / state.hover | neutral.200 | neutral.850 |
| bg.display | neutral.900 | neutral.1000 |
| text.primary / secondary | neutral.850 / 650 | neutral.100 / 350 |
| border.subtle / control | neutral.300 / 550 | neutral.650 / 500 |

- 主要操作の黄色はH 112（L 0.853・C 0.15、少し緑の見える黄色）とした。今のH 98、レモン（H 106）、山吹（H 86）、さらに緑寄りのH 118・125と比べた。H 125まで寄せると success の緑に近づく。最初に挙げた「黄色がライトの地に埋もれる」は見立て違いだった：Primaryボタンの縁は黄色ではなく `border.control` の輪郭（地に3.78:1）が担っている。
- 状態色は赤（H 23）・緑・琥珀（H 59）・青（H 248）の明るさと彩度をそろえ、ライトの文字（L 0.50・C 0.12）・ダークの文字（L 0.78・C 0.11）・高コントラストの3段を持つ（`primitive.color.red.light` など）。success は H 162 でグレーとほぼ同じ色相だったため、H 140（黄緑寄り）にずらした。
- 表示窓（Meter・TaskStatus・ギャラリーのDotMatrix）は `DetentDisplayWindow` にまとめ、角丸6（操作部品と同じ。Frameの中で外の枠より小さく収まる）、内側の上辺に2pxの暗い影、下辺に1pxの `bg.raised` の縁で、地から凹んで見せる。ダークでは display と canvas の差が1.05しかなく、色だけでは縁が読めない。輪郭を回す案、display をさらに暗くする案、ダークの地を明るくする案と比べ、凹みを採った。高コントラストでは影を使わず `border.control` の輪郭にする。
- Tooltip は浮く板なので、P0（§5.11）にそろえて `border.control` の輪郭を付けた。
- 直書きで残っていた古い色も移した：アプリの色（`WidgetsApp.color`）は黄色のトークン、Perforationの穴の色はライト `neutral.650`・ダーク `neutral.1000`、TaskStatus の窓の補足文字は `text.inverse` を `bg.display` へ28%寄せた色（パレットと高コントラストに追従し、窓に対して4.5:1以上）。
- `tool/validate_tokens.py` で4テーマ×21組のコントラストを計算し、`token_validation.json` に記録する。ライトの raised と canvas の差（1.05）は今のままで、操作面は輪郭と底面で浮かせる。

### 5.13 キーの縁：底面は面の影（2026-12-01）

ボタンの底面（下に2pxずれて見える厚み）を、輪郭と同じ `border.control` で塗っていた。ダークでは底面（`#898D8B`）が面（`#343635`）より明るく、下から光が当たって浮いたように見えた。黄と赤のボタンの下には灰色の帯が付き、面と底面が別の物に見えた。トークンには底面用の `depth.key` があったが、テーマにつながっておらず、どこでも使われていなかった。読み込み中の輪の溝（文字色の30%）も輪郭に近い濃さで一周見え、動く弧より目立っていた。

輪郭と底面の組み合わせを4案（今のまま／底面だけ面から作る／色付きは輪郭も面から作る／底面を灰色のトークンにそろえる）で比べ、色付きは輪郭も面から作る案を採った。

- 底面は面の色を黒へ35%寄せた色（`detentKeyBase(face)`）とする。底面はどのテーマでも面より暗く、上から光が当たったキーに見える。
- 黄（Primary）と赤（Danger）のボタンは、輪郭も底面と同じ色にして灰色を消す。地との境目はライトの Primary で3.24:1あり、操作の識別の3:1を満たす。
- Secondary は地との境目に3:1が要るため、輪郭は `border.control` のまま、底面だけ面から作る。
- Keycap、Switch・Slider のつまみの影、RotaryKnob の円盤の土台も同じ規則にする。
- 高コントラストでは底面を描かず、輪郭は `border.control` にする。
- 使われていなかった `depth.key` は廃止した（§5.6 の記述は当時のもの）。
- 読み込み中の輪の溝は、渡された文字色の12%に薄め、動く弧が先に読めるようにした。

### 5.14 つながった入れ物（2026-12-02）

同じ作業の部屋をいくつか横に並べたい場面（入力と出力、比べる二案、開いた書類の要約）で、Frame を間隔を空けて並べると、別々の物が偶然並んでいるように見えた。Frame を一つにして Divider で分けると、今度は部屋ごとの出し入れが見えない。

`DetentJoinedFrames`（C52）を加えた。

- 並べた Frame の間を橋でつなぐ。輪郭は途切れず、前の Frame の辺を下り、間隔の上でくぼみ、次の Frame の辺を上る。一つの体の中の別々の部屋として読める。
- 橋は辺の角丸の下から始まり、両側は辺から直角に出る3次曲線で中央へ沈む。くぼみは間隔の半分ほど（既定で4px）。角丸の終わりと橋の始まりで線の向きがそろうので、角が立たない。
- 描き方は Frame と同じ1pxの `border.subtle` を既定にした（§5.11 の「塗らない」を守る）。地が騒がしい所のために `inset`（`bg.inset` の塗り）を選べる。塗りの上の文字は副文字でもライト5.16:1、ダーク7.93:1。輪郭は区切りの線なので3:1の対象外（§5.1）。
- 足した Frame は隣から芽のように出る。幅0・高さ半分の塊が、細い糸のような橋で隣とつながって現れ、育つにつれて橋が太くなる。間隔の分は到着の最初の4分の1で開くので、塊は早くから橋の距離に置かれる。中身は到着の終わり40%で現れる。消すときは逆に隣へ戻る。
- 時間は新しいトークン `primitive.duration.join`（280ms）とした。塊が育ち、橋が糸から太くなるまでの二段の変化を読ませるため、Complete（220ms）より少し長くした。部屋の数が変わるという大きな変化にだけ使い、ほかの部品の速さは変えない。
- 触れられず、入れ子にしないのは Frame と同じ。中の Frame を別の Frame で囲まない。
- 描き方は outline と inset の二案を、同じ画面（2枚→3枚に足す途中を7コマ、ライトとダーク）で撮って比べ、§5.11 にそろう outline を既定にした。
- 採らなかった案：隣と重なった所から滑り出す動き。間隔が8pxしかないので、計算すると橋が見えるのは到着の最後の4%ほどで、つながりながら出てくる様子にならない。

## 6. テーマ・密度・重なり

| 軸 | 値 | 振る舞い |
|---|---|---|
| Appearance | light / dark / system | 色の役割を維持し、OSへの追従を選べる |
| Contrast | normal / high | 不要な陰影を減らし、境界と文字を明確にする |
| Density | compact / standard / comfortable | 文字を小さくして密度を上げず、領域の寸法を変える |
| Motion | full / reduced / system | reducedは位置変化・ループを止め、状態を即時表示 |

appearanceとcontrastの組み合わせは4つの明示的なトークン群で扱う。density・motionは独立した方針とする。

layerの数値はUI内の相対順序であり、OSウィンドウ順序ではない。base → sticky → popover → menu → dialog → toast → tooltip。modal中のtoastはフォーカスを奪わない。tooltipやmenuが画面外へ出る場合は配置を反転・制限し、内容を欠落させない。

## 7. コンポーネントの契約

既存48部品の用途・優先順位は `SPECIFICATION.md` を参照する。比較・レビューはギャラリーのC番号付きカードで行う。

各部品は、用途、使わない場面、variant、size、state、slot、入力、イベント、Focus、Semantics、motion、fallback、token binding、使用例、変更履歴を持つ。

| 判断 | 選ぶもの |
|---|---|
| 即時の実行 | Button |
| 別の場所へ移動 | Link / Navigation item |
| 即時適用する二値設定 | Switch |
| フォームで送信する複数選択 | Checkbox |
| 少数の排他的な表示モード | Segmented control |
| 内容領域の切り替え | Tabs |
| 選択肢が多い | Select / ComboBox |
| 一時的な補助設定 | Popover |
| 作業を中断して判断が必要 | Dialog |
| 解消するまで残すべき問題 | InlineAlert |
| 完了や取り消し可能な操作 | Toast |

通常・hover・press・focus・disabledは入力状態、selected/checked/mixedは値の状態、loading/success/errorは処理状態として分離する。見た目の組み合わせを確認するだけでなく、実装時には連打・cancel・外部値更新も検証する。

## 8. デスクトップの操作とアクセシビリティ

- Tab / Shift+Tabでグループ間を移動し、矢印キーで複合部品内を移動する。
- Enter / Spaceは部品の意味に応じて確定する。Escapeは一番手前の一時的なレイヤーを閉じる。
- 閉じたmenu・dialog・paletteは起点へフォーカスを戻す。modalだけがフォーカスを閉じ込める。
- 右クリックの操作はShift+F10やmenu buttonからも開けるようにする。
- スライダー・ノブ・分割境界にキーボード操作を用意する。ホイールが値を変えるのはフォーカス時のみを初期方針とする。
- Windows/LinuxのCtrl、macOSのCommandをホストで解決する。表示文字をハードコードして業務ショートカットを固定しない。
- ドラッグだけに依存せず、リストの並べ替え等には代替コマンドを提供する。
- 選択とフォーカスは別の状態であり、片方が片方を隠さない。
- 意味、値、状態、ラベル、エラーの関連付けをFlutter側のSemanticsで提供する。
- 本文の読み上げ・日本語IME・拡大・高コントラストは実装検証項目として残す。

## 9. モーション

Flutterが真の値・イベント・Focus・Semantics・文字編集を所有し、描画は与えられた状態を描いて遷移させるだけにする。アニメーション終了が業務処理の条件になってはいけない。

| 用途 | 初期値 | 原則 |
|---|---|---|
| Press | 60ms | 約2px沈む |
| Hover | 90ms | 面と輪郭を変える |
| Release | 120ms | 現在位置から元へ戻る |
| Selection | 160ms | 選択面・機構を移動 |
| Overlay | 140ms | 読める状態を早く出す |
| Complete | 220ms | 実際の完了を表示へ反映 |
| Reduced | 0ms | 最終状態を表示、ループ停止 |

easing.standardは[0.2, 0, 0.2, 1]。部品は `DetentDuration` と `DetentEasing` を通して値を引き、数値を直接書かない（2026-11-30）。表示灯の点灯や展開の矢印も「選択の状態が切り替わる」動きとしてSelectionを使う。Releaseを流用すると、押し込みの復帰と選択の切り替えが区別できなくなるため。指に追従するノブやスライダーの入力値には遅延補間を加えない。画面外・非表示・最小化時のループを停止し、フレームを要求しない。

オーバーレイ（2026-11-30）: 出るときはOverlay 140msで不透明度0→1、4px離れた所から定位置へ（easing.standard）。下に開くポップアップは上から、上に反転したものは下から、Dialog・Toastは下から寄る。消えるときも同じ140msで、easing.exitを時間方向に反転して加速しながら戻す。消える専用のトークンは作らず、Overlayを共有した。消える途中のポップアップは閉じたものとして扱い（`isOpen`はfalse）、入力・フォーカス・読み上げから外すので、裏の画面をすぐ操作できる。消える途中に開き直すと、現在の不透明度から戻る。Toastは新しい通知に置き換わるときだけ即座に消し、同じ場所で二枚が重なって見えないようにする。

揃え・伸縮・機構（2026-11-30）:
- 行・メニュー項目の hover は Button と同じ Hover 90ms で塗りだけを遷移させる。フォーカスリングはキーボード操作の現在地なので遷移させない。
- 開閉で高さや幅が変わる所（TreeViewの子、FormFieldのエラー、SplitViewのパネル）は Selection 160ms で伸縮し、下や横の要素を跳ばさない。消える内容は縮み切るまで残すが、入力・フォーカス・読み上げからはすぐ外す。アプリ側で出し入れする InlineAlert などには `DetentReveal` を公開した。SplitViewの中身は幅を保ったまま切り抜き、途中で文字を折り返させない。ドラッグ中は従来どおり即時。
- Slider・RangeSlider・Knob は、指で動かしている間は遅延なしで追従する。キー操作・トラックのクリック・ホストからの更新で値が飛ぶときだけ、描画が Press 60ms で追う。読み上げと数値表示は常に実値。
- Progress は実値どうしの間だけ Release 120ms でつなぐ。不明（null）との切り替えは補間しない。架空の値を作らないという原則は、表示の途中が二つの実値の間にあることで守る。
- ShortcutRecorder の記録中は、表示灯（§5.10）を点けて 1.6 秒周期で脈動させる（REC灯）。点滅だけに頼らないよう文字でも示し、reduced motion と高コントラストでは点灯のまま止める。脈動するのは点いている灯だけで、一覧の灯はループを持たない。
- 採らなかったもの：画面遷移（デスクトップの道具では即時の方が速く感じる）、Tabsの中身のクロスフェード（遅く見えるだけ）、フォーカスリングのフェード（現在地は即座に見える必要がある）、スイッチの弾み（§7.3「大きく弾まない」）。

処理表示の繰り返しは、実値を保ったまま光・ドット波・掃引で活動を伝える。高コントラストでは飾りの脈動と掃引を止める。

## 10. 画面パターンとテンプレート

### 10.1 デスクトップの領域

ページ内側24、パネル間16。領域は塗らず、作業面に向いた一辺の罫線で区切る（§5.11）。navigationは幅240を基本に200–320、inspectorは288を基本に240–400、作業領域は最低480を目安にする。3領域を保てない幅ではinspectorを明示的に開く補助面へ切り替える。隠した内容や選択を失わない。

代表画面幅1024 / 1440 / 1920で確認する。固定幅のWebページに縮小して当てはめず、パネルの最小幅とスクロールを設計する。

### 10.2 Settings form

説明→関連する項目→操作の順序とし、保存が必要な設定と即時反映の設定を混ぜる場合は明示する。エラーは対象フィールドの近くに置き、内容を維持して最初のエラーへ案内する。「保存」と「キャンセル」の位置・順序を維持する。未保存の変更があるときだけ離脱を確認する。

### 10.3 Master–detail

一覧・選択した内容・補助設定を並べる。選択は安定IDで保持し、sortや読み込みで別項目へ飛ばさない。loading / empty / filtered-empty / error / readyを区別する。フィルターなしの空状態と検索結果なしでは次の操作が異なる。

### 10.4 Long-running task

実状態をidle / running / canceling / canceled / success / errorへ写像する。進捗不明を百分率で偽装しない。処理の取り消しと元に戻す操作を区別する。成功してから完了表示を出す。失敗時には理由、維持された入力、再試行を示す。

### 10.5 Search and command

検索は対象データ、paletteは実行可能な操作を扱う。最近使ったもの・候補なし・権限不足を区別する。画面のボタンと同じ操作名を使い、キーボードだけで選択・確定・終了できるようにする。

### 10.6 Destructive confirmation

対象名・件数・回復可能性を短く示す。「はい」ではなく「削除」のような操作名を使う。初期フォーカスは安全な選択肢へ置く。通常の保存を何度も確認させない。

## 11. コンテンツと状態の伝え方

| 状態 | 文言の型 | 例 |
|---|---|---|
| 成功 | 完了した内容 | 変更を保存しました |
| 失敗 | できなかったこと＋回復操作 | 保存できませんでした。保存先を確認して再試行してください。 |
| 空 | 現状＋最初の操作 | まだ項目がありません。最初の項目を作成します。 |
| 検索なし | 条件＋変更方法 | 一致する項目がありません。検索条件を変更してください。 |
| 処理中 | 実際の作業＋進捗 | 書き出し中 / 17 / 25 files |

操作名を画面・menu・paletteで統一する。理由のない感嘆符、曖昧な「エラーが発生しました」、色だけの通知を避ける。tooltipだけに必須説明を隠さない。

## 12. 品質・成熟度・運用

### 12.1 成熟度

Draft → Design reviewed → Implemented → Verified → Deprecated。

今回追加したDS部品とパターンはDraft。既存48部品も実装済みとは扱わず、設計見本として保持する。`component_registry.json` に設計と実装の状態を別々に記録する。

### 12.2 変更手順

1. 問題・使用場面・既存部品で解けない理由を記録する。
2. token / variant / component / patternのどの変更か選ぶ。
3. 全状態、light/dark/high contrast、keyboard/reduced motionを設計する。
4. スクリーンショットと互換性・移行案を確認する。
5. 正本・実装・ギャラリーのスクリーンショット・仕様・registryを同じ版へ更新する。
6. 実装とOS検証が完了してからVerifiedへ進める。

責任者はプロジェクトのmaintainerが担当し、特定の個人をこの時点で指名しない。

### 12.3 版と互換性

0.xは設計の反復期間。token名・API名・挙動の変更には、変更理由と移行方法を添える。公開後は削除より非推奨と代替を先に示し、原則2回のminor版を経て削除を検討する。これは初期運用案であり、正式配布前に確定する。

### 12.4 リリースの確認条件

- aliasの欠落・循環・型不一致がない。
- 代表色の組み合わせのコントラストを確認し、画面では画像・透明・hover/focusを含めて別途確認する。
- 部品の文字・アイコン・選択面の配置と長い日本語を確認する。
- interaction / semantics / fallback / motion / IMEの実装検証を行う。
- profileモードのフレーム時間とメモリ、controllerの破棄を検証する。
- token・registry・docs・実装・スクリーンショットの版に食い違いがない。

## 13. 成果物と次の実装単位

| ファイル | 用途 |
|---|---|
| DESIGN_SYSTEM.md | 全体の方針、選択基準、パターン、運用 |
| SPECIFICATION.md | 既存48部品の詳細な初期仕様 |
| design_tokens.json | primitive / semantic / componentの正本 |
| design_tokens.resolved.json | 参照を解決した確認用の値 |
| token_validation.json | aliasと代表色の計算結果（`tool/validate_tokens.py` が書く） |
| component_registry.json | 部品・patternの対応と成熟度 |
| example/ / example/screenshots | 見た目の確認用ギャラリーとスクリーンショット |
| tool/update_screenshots.sh | ギャラリーのスクリーンショット更新 |

次は、Theme・Focus・MotionPolicyの基盤とButton / TextField / Switchの実装を最小単位として検証する。その後、Settings formとMaster–detailへ広げる。大量の部品を先に実装し、最後にトークンへ寄せる順序を避ける。

## 14. 参照

- DTCG 2025.10: https://www.designtokens.org/TR/2025.10/format/
- W3C Contrast Minimum: https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
- W3C Non-text Contrast: https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html
- 既存のAULA / UI作例 / Nothing参照はSPECIFICATION.mdに記載。
