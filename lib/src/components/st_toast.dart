import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/st_theme.dart';
import 'st_halftone_fill.dart';

/// 短い知らせを出す帯。
///
/// 左に小さい四角と文字、右側に網点の階調を置く。表示の出し入れは
/// [StToaster] が受け持つ。単体で置くこともできる。
class StToast extends StatelessWidget {
  const StToast({
    super.key,
    required this.message,
    this.printed = true,
    this.animateIn = false,
    this.onTap,
  });

  /// 知らせる内容。
  final String message;

  /// 網点を出すかどうか。消えるときに false にする。
  final bool printed;

  /// 出たときに網点が刷られていく動きを見せるかどうか。
  final bool animateIn;

  /// 押したときの処理。[StToaster] では閉じる。
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    final toast = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: theme.space(70),
        maxWidth: theme.space(120),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.surface,
          border: Border.all(color: theme.border, width: theme.hairline),
        ),
        child: StHalftoneFill(
          printed: printed,
          animateIn: animateIn,
          extent: theme.space(36),
          child: Padding(
            padding: EdgeInsets.only(
              left: theme.space(4),
              // 文字が階調にかからないように、階調の長さより広く空ける。
              right: theme.space(38),
              top: theme.space(3),
              bottom: theme.space(3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: theme.space(1.5),
                  child: ColoredBox(color: theme.accent),
                ),
                SizedBox(width: theme.space(3)),
                Flexible(
                  child: Text(
                    message,
                    style: theme.labelStyle.copyWith(
                      color: theme.foreground,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      button: onTap != null,
      child: onTap == null
          ? toast
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: toast,
              ),
            ),
    );
  }
}

/// [StToaster.show] が返す、出したトーストへの手綱。
class StToastHandle {
  StToastHandle._(this._toaster, this._id);

  final StToasterState _toaster;
  final int _id;

  /// まだ画面に出ているかどうか（消える途中は false）。
  bool get isShowing => _toaster._isShowing(_id);

  /// トーストを閉じる。閉じた後に呼んでも何もしない。
  void dismiss() => _toaster._dismiss(_id);
}

/// トーストを出し入れする。アプリの上の方で [child] を包んで置く。
///
/// トーストは右下に積み、新しいものほど下に出す。[maxVisible] を超えたら
/// 古いものから閉じる。時間が来るか、押すと閉じる。
/// 出るときは網点が刷られ、閉じるときは網点が消えてから取り除く。
class StToaster extends StatefulWidget {
  const StToaster({
    super.key,
    required this.child,
    this.maxVisible = 3,
    this.duration = const Duration(seconds: 4),
  }) : assert(maxVisible > 0);

  final Widget child;

  /// 同時に出せる数。
  final int maxVisible;

  /// 既定の表示時間。
  final Duration duration;

  /// 最も近い [StToaster] の State を返す。無ければエラー。
  static StToasterState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_StToasterScope>();
    assert(scope != null, 'StToaster が祖先にありません。');
    return scope!.state;
  }

  @override
  State<StToaster> createState() => StToasterState();
}

class _ToastEntry {
  _ToastEntry(this.id, this.message);

  final int id;
  final String message;
  bool exiting = false;
  Timer? timer;
}

class StToasterState extends State<StToaster> {
  /// 網点が消えるまで待つ時間。[StHalftoneFill] の既定（4 コマ × 60ms）に合わせる。
  static const _exitDuration = Duration(milliseconds: 240);

  final List<_ToastEntry> _entries = [];
  int _nextId = 0;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [message] のトーストを出す。[duration] が null なら [StToaster.duration]。
  StToastHandle show(String message, {Duration? duration}) {
    final entry = _ToastEntry(_nextId++, message);
    entry.timer = Timer(duration ?? widget.duration, () => _dismiss(entry.id));
    setState(() => _entries.add(entry));
    final showing = _entries.where((e) => !e.exiting).toList();
    for (var i = 0; i < showing.length - widget.maxVisible; i++) {
      _dismiss(showing[i].id);
    }
    return StToastHandle._(this, entry.id);
  }

  bool _isShowing(int id) => _entries.any((e) => e.id == id && !e.exiting);

  void _dismiss(int id) {
    if (!mounted) return;
    final index = _entries.indexWhere((e) => e.id == id);
    if (index < 0 || _entries[index].exiting) return;
    final entry = _entries[index];
    entry.timer?.cancel();
    if (_reduceMotion) {
      setState(() => _entries.removeAt(index));
      return;
    }
    setState(() => entry.exiting = true);
    entry.timer = Timer(_exitDuration, () {
      if (mounted) setState(() => _entries.remove(entry));
    });
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return _StToasterScope(
      state: this,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          PositionedDirectional(
            end: theme.space(6),
            bottom: theme.space(6),
            // 幅をいちばん長いトーストにそろえる。
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in _entries)
                    Padding(
                      key: ValueKey(entry.id),
                      padding: EdgeInsets.only(top: theme.space(2)),
                      child: StToast(
                        message: entry.message,
                        printed: !entry.exiting,
                        animateIn: true,
                        onTap: () => _dismiss(entry.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StToasterScope extends InheritedWidget {
  const _StToasterScope({required this.state, required super.child});

  final StToasterState state;

  @override
  bool updateShouldNotify(_StToasterScope old) => state != old.state;
}
