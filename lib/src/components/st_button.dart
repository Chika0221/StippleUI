import 'package:flutter/widgets.dart';

import '../foundation/dot_pattern_painter.dart';
import '../foundation/pressable.dart';
import '../theme/st_theme.dart';

/// [StButton] の見た目の種類。
enum StButtonVariant {
  /// アクセント色で塗る。主な操作に使う。
  filled,

  /// 枠線だけ。補助の操作に使う。
  outlined,
}

/// 角が 0 のボタン。
///
/// ホバーで網点が乗り、押している間は塗りが反転する。
/// キーボードでフォーカスしたときは枠線が太くなり色が変わる。
class StButton extends StatelessWidget {
  const StButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = StButtonVariant.filled,
    this.autofocus = false,
    this.focusNode,
  });

  /// null なら無効。
  final VoidCallback? onPressed;
  final Widget child;
  final StButtonVariant variant;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Pressable(
        onActivate: onPressed,
        autofocus: autofocus,
        focusNode: focusNode,
        builder: (context, state) {
          Color fill;
          Color fg;
          Color line;
          switch (variant) {
            case StButtonVariant.filled:
              fill = theme.accent;
              fg = theme.onAccent;
              line = theme.accent;
            case StButtonVariant.outlined:
              fill = theme.background.withValues(alpha: 0);
              fg = theme.foreground;
              line = theme.foreground;
          }
          if (!state.enabled) {
            fill = variant == StButtonVariant.filled ? theme.surface : fill;
            fg = theme.muted;
            line = theme.border;
          } else if (state.pressed) {
            // 塗りと文字を反転する。
            final pressedFill = variant == StButtonVariant.filled
                ? theme.onAccent
                : theme.foreground;
            final pressedFg = variant == StButtonVariant.filled
                ? theme.accent
                : theme.background;
            fill = pressedFill;
            fg = pressedFg;
          }
          // フォーカスは枠線で示す。塗りと同じ色にならないようにする。
          final focusLine = variant == StButtonVariant.filled
              ? theme.foreground
              : theme.accent;
          final lineColor = state.focused ? focusLine : line;
          final lineWidth = state.focused ? theme.strong : theme.hairline;

          return CustomPaint(
            foregroundPainter: state.hovered && !state.pressed
                ? DotPatternPainter(
                    color: fg.withValues(alpha: 0.35),
                    spacing: theme.space(1),
                    dotSize: 1,
                    staggered: true,
                  )
                : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                border: Border.all(color: lineColor, width: lineWidth),
              ),
              child: Padding(
                // DecoratedBox の枠線は内側に重ねて描かれるので、
                // 太さが変わっても大きさは変わらない。
                padding: EdgeInsets.symmetric(
                  horizontal: theme.space(4),
                  vertical: theme.space(2.5),
                ),
                child: DefaultTextStyle(
                  style: theme.labelStyle.copyWith(color: fg),
                  child: IconTheme(
                    data: IconThemeData(color: fg, size: 16),
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
