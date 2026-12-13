import 'package:flutter/widgets.dart';

import '../foundation/dot_pattern_painter.dart';
import '../theme/st_theme.dart';

/// ドットを等間隔に並べた背景。
///
/// [child] はドットの上に重ねて描く。
class StDotGrid extends StatelessWidget {
  const StDotGrid({
    super.key,
    this.spacing,
    this.dotSize = 1.5,
    this.color,
    this.child,
  });

  /// ドットの間隔。null ならテーマの `space(4)`。
  final double? spacing;

  /// ドットの直径。
  final double dotSize;

  /// ドットの色。null ならテーマの `border`。
  final Color? color;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return CustomPaint(
      painter: DotPatternPainter(
        color: color ?? theme.border,
        spacing: spacing ?? theme.space(4),
        dotSize: dotSize,
      ),
      child: child ?? const SizedBox.expand(),
    );
  }
}
