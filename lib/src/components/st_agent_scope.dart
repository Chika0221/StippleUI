import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/st_theme.dart';

/// AI が操作している区間を示す。
///
/// [active] が true の間は、子孫のテーマを [StThemeData.asAgent] で上書きし、
/// アクセントを補色に切り替える。色以外の合図として、点線の枠が
/// コマ送りで流れ、[label] を枠の上に出す。
///
/// [active] を切り替えてもウィジェットの木の形と大きさは変わらないので、
/// 子の State は保たれる。動きを減らす設定のときは点線を止めて表示する。
class StAgentScope extends StatefulWidget {
  const StAgentScope({
    super.key,
    required this.active,
    required this.child,
    this.label = 'AGENT',
    this.padding,
  });

  final bool active;
  final Widget child;

  /// 枠の上に出す等幅のラベル。
  final String label;

  /// 枠と子のあいだの余白。null ならテーマの `space(3)`。
  /// [active] に関係なく常に取るので、切り替えても配置がずれない。
  final EdgeInsetsGeometry? padding;

  @override
  State<StAgentScope> createState() => _StAgentScopeState();
}

class _StAgentScopeState extends State<StAgentScope>
    with SingleTickerProviderStateMixin {
  /// 点線が 1 コマ進む間隔。3 コマで 1 周する。
  static const _frame = Duration(milliseconds: 120);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _frame * 3,
  );

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _syncTicker() {
    final shouldRun = widget.active && !_reduceMotion;
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldRun && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(StAgentScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = StTheme.of(context);
    final theme = widget.active ? base.asAgent() : base;
    return StTheme(
      data: theme,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            foregroundPainter: widget.active
                ? _MarchingDotsPainter(
                    animation: _controller,
                    color: theme.accent,
                    dotSize: theme.strong,
                    spacing: theme.space(1.5),
                  )
                : null,
            child: Padding(
              padding: widget.padding ?? EdgeInsets.all(theme.space(3)),
              child: widget.child,
            ),
          ),
          if (widget.active)
            Positioned(
              top: 0,
              left: theme.space(3),
              child: FractionalTranslation(
                translation: const Offset(0, -0.5),
                child: ColoredBox(
                  color: theme.accent,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.space(1.5),
                      vertical: theme.hairline,
                    ),
                    child: Text(
                      widget.label,
                      style: theme.labelStyle.copyWith(
                        color: theme.onAccent,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 外周に点線を描き、3 コマで 1 周するように流す。
class _MarchingDotsPainter extends CustomPainter {
  _MarchingDotsPainter({
    required this.animation,
    required this.color,
    required this.dotSize,
    required this.spacing,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color color;
  final double dotSize;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(dotSize / 2);
    final w = rect.width;
    final h = rect.height;
    final length = 2 * (w + h);
    if (length <= 0) return;
    final count = (length / spacing).floor();
    if (count == 0) return;
    final step = length / count;
    // 補間せず、コマ単位で進める。
    final phase = (animation.value * 3).floor() % 3;

    final points = <double>[];
    for (var i = 0; i < count; i++) {
      // 3 つのうち 2 つを描き、1 つ空ける。空きが phase に応じて進む。
      if ((i + 3 - phase) % 3 == 0) continue;
      var t = i * step;
      double x;
      double y;
      if (t < w) {
        x = t;
        y = 0;
      } else if ((t -= w) < h) {
        x = w;
        y = t;
      } else if ((t -= h) < w) {
        x = w - t;
        y = h;
      } else {
        t -= w;
        x = 0;
        y = h - t;
      }
      points.addAll([rect.left + x, rect.top + y]);
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(points),
      Paint()
        ..color = color
        ..strokeWidth = dotSize
        ..strokeCap = StrokeCap.square,
    );
  }

  @override
  bool shouldRepaint(_MarchingDotsPainter old) =>
      old.animation != animation ||
      old.color != color ||
      old.dotSize != dotSize ||
      old.spacing != spacing;
}
