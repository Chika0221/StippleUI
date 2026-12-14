import 'package:flutter/widgets.dart';

import '../foundation/pressable.dart';
import '../theme/st_theme.dart';
import '../theme/st_theme_data.dart';

/// [StButton] の見た目の種類。
enum StButtonVariant {
  /// アクセント色で塗る。主な操作に使う。
  filled,

  /// 文字の色（`foreground`）で塗る。ライトでは黒、ダークでは白の塗りになる。
  /// 主な操作ではないが、[outlined] より強く見せたい操作に使う。
  secondary,

  /// 枠線だけ。補助の操作に使う。
  outlined,
}

/// [StButton] の大きさ。
enum StButtonSize {
  /// 高さ `space(7)`（28）。
  sm,

  /// 高さ `space(9)`（36）。既定。
  md,

  /// 高さ `space(11)`（44）。タッチ操作向け。
  lg,
}

/// 角が 0 のボタン。
///
/// [label] は大文字にして表示する。読み上げには元の [label] を使う。
/// ホバーで塗りの色が少し変わり、押している間は塗りが反転する。
/// Enter・Space で押したときも、一瞬だけ反転する。
/// キーボードでフォーカスしたときは枠線が太くなり色が変わる。
class StButton extends StatelessWidget {
  const StButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.variant = StButtonVariant.filled,
    this.size = StButtonSize.md,
    this.autofocus = false,
    this.focusNode,
  });

  /// null なら無効。
  final VoidCallback? onPressed;

  /// ボタンの文字。表示するときに大文字にする。
  final String label;

  /// ラベルの左に置くアイコン。読み上げには出さない。
  final Widget? icon;
  final StButtonVariant variant;
  final StButtonSize size;
  final bool autofocus;
  final FocusNode? focusNode;

  /// ホバーで塗りに重ねる色の濃さ（仮）。
  static const hoverOverlay = 0.1;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    final metrics = _Metrics.of(size, theme);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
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
            case StButtonVariant.secondary:
              fill = theme.foreground;
              fg = theme.background;
              line = theme.foreground;
            case StButtonVariant.outlined:
              fill = theme.background.withValues(alpha: 0);
              fg = theme.foreground;
              line = theme.foreground;
          }
          if (!state.enabled) {
            fill = variant == StButtonVariant.outlined ? fill : theme.surface;
            fg = theme.muted;
            line = theme.border;
          } else if (state.hovered && !state.pressed) {
            // 塗りの色を少し変える。網点は乗せない（文字の周りがうるさく見えたため）。
            // filled は foreground を重ねる（ライトで暗く、ダークで明るく）。
            // secondary は塗りが foreground なので、background を重ねる。
            // outlined は透明な面を surface で塗る。
            fill = switch (variant) {
              StButtonVariant.filled => Color.alphaBlend(
                theme.foreground.withValues(alpha: hoverOverlay),
                fill,
              ),
              StButtonVariant.secondary => Color.alphaBlend(
                theme.background.withValues(alpha: hoverOverlay),
                fill,
              ),
              StButtonVariant.outlined => theme.surface,
            };
          } else if (state.pressed) {
            // 塗りと文字を反転する。
            (fill, fg) = switch (variant) {
              StButtonVariant.filled => (theme.onAccent, theme.accent),
              StButtonVariant.secondary => (theme.background, theme.foreground),
              StButtonVariant.outlined => (theme.foreground, theme.background),
            };
          }
          // フォーカスは枠線で示す。塗りと同じ色にならないようにする。
          final focusLine = switch (variant) {
            StButtonVariant.filled => theme.foreground,
            StButtonVariant.secondary ||
            StButtonVariant.outlined => theme.accent,
          };
          final lineColor = state.focused ? focusLine : line;
          final lineWidth = state.focused ? theme.strong : theme.hairline;

          final icon = this.icon;
          return DecoratedBox(
            // DecoratedBox の枠線は内側に重ねて描かれるので、
            // 太さが変わっても大きさは変わらない。
            decoration: BoxDecoration(
              color: fill,
              border: Border.all(color: lineColor, width: lineWidth),
            ),
            child: ConstrainedBox(
              // 高さは最低の高さで決め、文字は縦の中央に置く。
              // 書体や行の高さが変わってもボタンの高さがずれないようにする。
              constraints: BoxConstraints(minHeight: metrics.height),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.padding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      ExcludeSemantics(
                        child: IconTheme(
                          data: IconThemeData(
                            color: fg,
                            size: metrics.iconSize,
                          ),
                          child: icon,
                        ),
                      ),
                      SizedBox(width: theme.space(2)),
                    ],
                    // 大文字のままだと 1 文字ずつ読まれることがあるので、
                    // 読み上げは外側の Semantics の label に任せる。
                    ExcludeSemantics(
                      child: Text(
                        label.toUpperCase(),
                        style: theme.labelStyle.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 大きさごとの寸法。
class _Metrics {
  const _Metrics(this.height, this.padding, this.iconSize);

  factory _Metrics.of(StButtonSize size, StThemeData theme) => switch (size) {
    StButtonSize.sm => _Metrics(theme.space(7), theme.space(3), 14),
    StButtonSize.md => _Metrics(theme.space(9), theme.space(4), 16),
    StButtonSize.lg => _Metrics(theme.space(11), theme.space(5), 18),
  };

  final double height;
  final double padding;

  /// アイコンの大きさ（仮）。
  final double iconSize;
}
