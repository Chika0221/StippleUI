import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// 網点の大きさの段階数。0 は点なし。
const halftoneLevels = 6;

/// 位置 [t]（0〜1、1 が濃い側）での網点の段階（0〜[halftoneLevels]）。
///
/// [start] より手前は 0。そこから端に向かって濃くなる。
/// [progress] は刷られ具合（0〜1）で、濃さ全体に掛ける。
int halftoneLevel(double t, {required double start, double progress = 1}) {
  if (t <= start || progress <= 0) return 0;
  final tone = ((t - start) / (1 - start)).clamp(0.0, 1.0) * progress;
  return (tone * halftoneLevels).ceil().clamp(0, halftoneLevels);
}

/// 網点の階調を描く。点は互い違いの格子に並べ、大きさを段階に丸める。
class HalftonePainter extends CustomPainter {
  const HalftonePainter({
    required this.color,
    required this.pitch,
    required this.direction,
    required this.start,
    this.extent,
    required this.progress,
    required this.seed,
    required this.devicePixelRatio,
  });

  final Color color;
  final double pitch;

  /// 濃くなる向き。
  final AxisDirection direction;
  final double start;

  /// 階調の長さ（論理ピクセル、濃い端から測る）。指定すると [start] より優先する。
  final double? extent;
  final double progress;
  final int seed;
  final double devicePixelRatio;

  /// 点描の尾で点を置く確率の最大値。
  static const _tailDensity = 0.08;

  double _snap(double v) => (v * devicePixelRatio).round() / devicePixelRatio;

  double _t(double x, double y, Size size) => switch (direction) {
    AxisDirection.right => x / size.width,
    AxisDirection.left => 1 - x / size.width,
    AxisDirection.down => y / size.height,
    AxisDirection.up => 1 - y / size.height,
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || pitch <= 0 || progress <= 0) return;
    final axis = switch (direction) {
      AxisDirection.left || AxisDirection.right => size.width,
      AxisDirection.up || AxisDirection.down => size.height,
    };
    final extent = this.extent;
    final start = extent == null
        ? this.start
        : (1 - extent / axis).clamp(0.0, 0.95);
    // 一番大きい点は隣と重なり、ほぼベタになる。
    final maxDiameter = pitch * 1.2;
    final buckets = List.generate(halftoneLevels + 1, (_) => <double>[]);
    final random = math.Random(seed);
    final rows = (size.height / pitch).ceil() + 1;
    final cols = (size.width / pitch).ceil() + 2;
    for (var r = 0; r < rows; r++) {
      final y = _snap(r * pitch);
      final shift = r.isOdd ? pitch / 2 : 0.0;
      for (var c = -1; c < cols; c++) {
        final x = _snap(c * pitch + shift);
        // 乱数は点ごとに必ず 1 回引き、並びを seed だけで決める。
        final roll = random.nextDouble();
        final t = _t(x, y, size).clamp(0.0, 1.0);
        var level = halftoneLevel(t, start: start, progress: progress);
        if (level == 0 && start > 0 && t < start) {
          // 点描の尾。始まりに近いほど少しだけ点を置く。
          if (roll < _tailDensity * (t / start) * progress) level = 1;
        }
        if (level > 0) buckets[level].addAll([x, y]);
      }
    }
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round;
    for (var level = 1; level <= halftoneLevels; level++) {
      final points = buckets[level];
      if (points.isEmpty) continue;
      paint.strokeWidth = maxDiameter * level / halftoneLevels;
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(points),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HalftonePainter old) =>
      old.color != color ||
      old.pitch != pitch ||
      old.direction != direction ||
      old.start != start ||
      old.extent != extent ||
      old.progress != progress ||
      old.seed != seed ||
      old.devicePixelRatio != devicePixelRatio;
}
