import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// 領域いっぱいにドットを等間隔で並べて描く。
///
/// [staggered] が true なら行ごとに半間隔ずらし、網点のような並びにする。
class DotPatternPainter extends CustomPainter {
  const DotPatternPainter({
    required this.color,
    required this.spacing,
    required this.dotSize,
    this.staggered = false,
  });

  final Color color;
  final double spacing;
  final double dotSize;
  final bool staggered;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || spacing <= 0) return;
    final cols = (size.width / spacing).floor() + 1;
    final rows = (size.height / spacing).floor() + 1;
    // 余りを左右・上下に均等に振って、端の余白をそろえる。
    final ox = (size.width - (cols - 1) * spacing) / 2;
    final oy = (size.height - (rows - 1) * spacing) / 2;
    final points = Float32List(cols * rows * 2);
    var i = 0;
    for (var r = 0; r < rows; r++) {
      final shift = staggered && r.isOdd ? spacing / 2 : 0.0;
      for (var c = 0; c < cols; c++) {
        final x = ox + c * spacing + shift;
        if (x > size.width) continue;
        points[i++] = x;
        points[i++] = oy + r * spacing;
      }
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = dotSize
      ..strokeCap = StrokeCap.round;
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(points, 0, i),
      paint,
    );
  }

  @override
  bool shouldRepaint(DotPatternPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.spacing != spacing ||
      oldDelegate.dotSize != dotSize ||
      oldDelegate.staggered != staggered;
}
