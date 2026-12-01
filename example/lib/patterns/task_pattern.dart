import 'dart:async';

import 'package:detent_ui/detent_ui.dart';
import 'package:flutter/widgets.dart';

import '../spec/sheet.dart';

/// DESIGN_SYSTEM.md §10.4: a real export mapped onto idle / running /
/// canceling / canceled / success / error. Unknown progress is never faked as
/// a percentage, and cancel is told apart from undo.
class TaskPattern extends StatefulWidget {
  const TaskPattern({super.key});

  @override
  State<TaskPattern> createState() => _TaskPatternState();
}

class _TaskPatternState extends State<TaskPattern> {
  static const total = 25;
  DetentTaskState state = DetentTaskState.idle;
  int done = 0;
  bool preparing = false, failAt12 = false;
  Timer? _timer;
  final log = <String>[];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      state = DetentTaskState.running;
      done = 0;
      preparing = true;
      log.insert(0, '書き出しを開始');
    });
    // The first phase has no known length, so progress stays null.
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => preparing = false);
      _timer = Timer.periodic(const Duration(milliseconds: 240), _tick);
    });
  }

  void _tick(Timer timer) {
    if (!mounted) return;
    if (failAt12 && done == 12) {
      timer.cancel();
      setState(() {
        state = DetentTaskState.error;
        log.insert(0, '13 番目のファイルで失敗（12 件は書き出し済み）');
      });
      return;
    }
    setState(() => done++);
    if (done >= total) {
      timer.cancel();
      setState(() {
        state = DetentTaskState.success;
        log.insert(0, '$total 件を書き出しました');
      });
    }
  }

  void _cancel() {
    _timer?.cancel();
    setState(() => state = DetentTaskState.canceling);
    // Cancelling takes time too; finish the current file first.
    _timer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        state = DetentTaskState.canceled;
        log.insert(0, '取り消し（$done 件は書き出し済み）');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = DetentTheme.of(context);
    final running = state == DetentTaskState.running;
    final busy = running || state == DetentTaskState.canceling;
    return SpecPage(
      part: '画面作例',
      number: 16,
      title: '長い処理',
      lead:
          '実際の状態を idle・running・canceling・canceled・success・error に写す。進み具合が分からない間は'
          '百分率で偽装しない。成功してから完了を出し、失敗したら理由・残った結果・再試行を示す。',
      children: [
        SpecWindow(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetentToolbar(
                children: [
                  DetentButton(
                    label: '書き出す',
                    icon: FLucideIcons.download,
                    variant: DetentButtonVariant.primary,
                    onPressed: busy ? null : _start,
                  ),
                  DetentCheckbox(
                    value: failAt12,
                    label: '途中で失敗させる',
                    onChanged: busy
                        ? null
                        : (v) => setState(() => failAt12 = v ?? false),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Text('master_v2 を書き出す', style: t.textTheme.section),
                    Text(
                      '$total 個のトラックを WAV で「書類 / 書き出し」に保存します。',
                      style: t.textTheme.body.copyWith(color: t.muted),
                    ),
                    DetentTaskStatus(
                      state: state,
                      label: preparing && running
                          ? 'master_v2 の書き出し（準備中）'
                          : 'master_v2 の書き出し',
                      progress: running && !preparing ? done / total : null,
                      detail: switch (state) {
                        DetentTaskState.idle => '$total files',
                        DetentTaskState.running when preparing => 'ファイルを数えています',
                        DetentTaskState.error => '保存先に書き込めません（$done 件は保存済み）',
                        _ => '$done / $total files',
                      },
                      onCancel: running ? _cancel : null,
                      onRetry: state == DetentTaskState.error ? _start : null,
                    ),
                    DetentReveal(
                      visible: state == DetentTaskState.error,
                      child: DetentInlineAlert(
                        title: '保存先に書き込めませんでした',
                        message: '空き容量を確認して再試行してください。書き出し済みの $done 件は残っています。',
                        action: DetentPlainButton(
                          onPressed: _start,
                          child: const Text('再試行'),
                        ),
                      ),
                    ),
                    DetentReveal(
                      visible: state == DetentTaskState.success,
                      child: DetentInlineAlert(
                        title: '$total 件を書き出しました',
                        tone: DetentTone.success,
                        action: DetentPlainButton(
                          onPressed: () => showSaved(context, 'フォルダを開きました'),
                          child: const Text('フォルダを開く'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              DetentStatusBar(
                children: [
                  Flexible(
                    child: Text(
                      log.isEmpty ? '履歴なし' : log.first,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SpecGroup(
          title: 'この作例の決まり',
          children: [
            SpecCell(
              label: '不明な進み具合',
              example: Text('最初の「準備中」は件数が分からないので、百分率を出さずに動きだけで活動を伝える。'),
            ),
            SpecCell(
              label: '取り消しと元に戻す',
              example: Text('取り消しは処理を止めるだけで、書き出し済みのファイルは消さない。消すのは別の操作にする。'),
            ),
            SpecCell(
              label: '完了の表示',
              example: Text('最後のファイルを書き終えてから「書き出しました」を出す。アニメーションの終わりを待たない。'),
            ),
          ],
        ),
      ],
    );
  }
}
