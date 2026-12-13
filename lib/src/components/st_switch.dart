import 'package:flutter/widgets.dart';

import '../foundation/dot_pattern_painter.dart';
import '../foundation/pressable.dart';
import '../theme/st_theme.dart';

/// 四角いスイッチ。
///
/// 切り替えは補間せず、その場で切り替わる。
class StSwitch extends StatelessWidget {
  const StSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
    this.focusNode,
  });

  final bool value;

  /// null なら無効。
  final ValueChanged<bool>? onChanged;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    final onChanged = this.onChanged;
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      child: Pressable(
        onActivate: onChanged == null ? null : () => onChanged(!value),
        autofocus: autofocus,
        focusNode: focusNode,
        builder: (context, state) {
          final Color track;
          final Color thumb;
          final Color line;
          if (!state.enabled) {
            track = theme.surface;
            thumb = theme.border;
            line = theme.border;
          } else if (value) {
            track = theme.accent;
            thumb = theme.onAccent;
            line = theme.accent;
          } else {
            track = theme.background;
            thumb = theme.foreground;
            line = theme.foreground;
          }
          final focusLine = value ? theme.foreground : theme.accent;
          final lineWidth = state.focused ? theme.strong : theme.hairline;
          final thumbSize = theme.space(3);
          final inset = theme.space(1);

          return SizedBox(
            width: theme.space(10),
            height: theme.space(5),
            child: CustomPaint(
              foregroundPainter: state.hovered
                  ? DotPatternPainter(
                      color: thumb.withValues(alpha: 0.35),
                      spacing: theme.space(1),
                      dotSize: 1,
                      staggered: true,
                    )
                  : null,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: track,
                  border: Border.all(
                    color: state.focused ? focusLine : line,
                    width: lineWidth,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(inset),
                  child: Align(
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: SizedBox.square(
                      dimension: thumbSize,
                      child: ColoredBox(color: thumb),
                    ),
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
