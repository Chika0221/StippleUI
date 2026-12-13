import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/st_theme.dart';

/// 点を横に並べ、値の分だけ点灯させるメーター。
///
/// 値が変わると、点が 1 つずつコマ送りで点灯・消灯する。
/// 動きを減らす設定のときは、すぐに最終の状態になる。
class StSegmentMeter extends StatefulWidget {
  const StSegmentMeter({
    super.key,
    required this.value,
    this.segments = 16,
    this.dotSize = 6,
    this.stepDuration = const Duration(milliseconds: 24),
    this.semanticsLabel,
  }) : assert(segments > 0);

  /// 0 から 1 の値。範囲外は丸める。
  final double value;

  /// 点の数。
  final int segments;

  /// 点の直径。
  final double dotSize;

  /// 点 1 つ分の切り替えにかける時間。
  final Duration stepDuration;

  final String? semanticsLabel;

  @override
  State<StSegmentMeter> createState() => _StSegmentMeterState();
}

class _StSegmentMeterState extends State<StSegmentMeter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late int _from = _target;
  late int _to = _target;

  int get _target => (widget.value.clamp(0.0, 1.0) * widget.segments).round();

  int get _shown => _from + ((_to - _from) * _controller.value).round();

  @override
  void didUpdateWidget(StSegmentMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _target;
    if (target == _to) return;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final start = _controller.isAnimating ? _shown : _to;
    _controller.stop();
    _from = start;
    _to = target;
    if (reduceMotion || start == target) {
      _controller.value = 1;
      return;
    }
    _controller.duration = widget.stepDuration * (target - start).abs();
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    final gap = theme.space(1);
    final width =
        widget.segments * widget.dotSize + (widget.segments - 1) * gap;
    final percent = (widget.value.clamp(0.0, 1.0) * 100).round();
    return Semantics(
      label: widget.semanticsLabel,
      value: '$percent%',
      child: SizedBox(
        width: width,
        height: widget.dotSize,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _MeterPainter(
              lit: _shown,
              segments: widget.segments,
              dotSize: widget.dotSize,
              gap: gap,
              litColor: theme.accent,
              unlitColor: theme.border,
            ),
          ),
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.lit,
    required this.segments,
    required this.dotSize,
    required this.gap,
    required this.litColor,
    required this.unlitColor,
  });

  final int lit;
  final int segments;
  final double dotSize;
  final double gap;
  final Color litColor;
  final Color unlitColor;

  @override
  void paint(Canvas canvas, Size size) {
    final litPoints = <double>[];
    final unlitPoints = <double>[];
    for (var i = 0; i < segments; i++) {
      final x = dotSize / 2 + i * (dotSize + gap);
      (i < lit ? litPoints : unlitPoints).addAll([x, size.height / 2]);
    }
    void draw(List<double> points, Color color) {
      if (points.isEmpty) return;
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(points),
        Paint()
          ..color = color
          ..strokeWidth = dotSize
          ..strokeCap = StrokeCap.round,
      );
    }

    draw(unlitPoints, unlitColor);
    draw(litPoints, litColor);
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.lit != lit ||
      old.segments != segments ||
      old.dotSize != dotSize ||
      old.gap != gap ||
      old.litColor != litColor ||
      old.unlitColor != unlitColor;
}
