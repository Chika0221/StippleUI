import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// 網点の網目の種類。
enum StHalftoneScreen {
  /// FM スティップル。ブルーノイズの点群に大きさのほぼ同じ点を置き、
  /// 点ごとのしきい値よりトーンが濃い点だけを描く。既定。
  stipple,

  /// AM 網点。互い違いの格子に点を置き、トーンに応じて点の面積を変える。
  /// 点同士がくっついてベタにならないよう、大きさに上限を設ける。
  am,
}

/// 位置 [t]（0〜1、1 が濃い側）での階調の基本トーン（0〜1）。
///
/// [start] までは 0。そこからゆるやかに立ち上がり、濃い端で 1 になる。
/// 立ち上がりをゆるやかにして、まばらな部分（点描の尾）を広く取る。
double halftoneTone(double t, {required double start}) {
  if (t <= start) return 0;
  final u = ((t - start) / (1 - start)).clamp(0.0, 1.0);
  return math.pow(u, 1.4).toDouble();
}

/// 点群と、トーンにむらを付けるノイズ。大きさと seed ごとに作って使い回す。
class HalftoneCloud {
  HalftoneCloud._(this.points, this.thresholds, this._noise, this._noiseCols);

  /// 点の座標（x, y の順に並べたもの）。
  final Float32List points;

  /// 点ごとのしきい値（0〜1）。stipple で使う。
  final Float32List thresholds;

  final Float32List _noise;
  final int _noiseCols;

  /// ノイズの格子の間隔（論理ピクセル）。トーンのむらの大きさになる。
  static const noiseCell = 24.0;

  int get length => thresholds.length;

  static final _cache = <String, HalftoneCloud>{};
  static const _cacheLimit = 64;

  /// [size] の領域の点群を返す。同じ引数なら同じ点群になる。
  static HalftoneCloud of({
    required Size size,
    required double pitch,
    required int seed,
    required StHalftoneScreen screen,
  }) {
    final key =
        '${size.width.toStringAsFixed(1)}x${size.height.toStringAsFixed(1)}'
        ':$pitch:$seed:${screen.name}';
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit;
    final cloud = _build(size, pitch, seed, screen);
    _cache[key] = cloud;
    if (_cache.length > _cacheLimit) _cache.remove(_cache.keys.first);
    return cloud;
  }

  static HalftoneCloud _build(
    Size size,
    double pitch,
    int seed,
    StHalftoneScreen screen,
  ) {
    final random = math.Random(seed);
    final pts = switch (screen) {
      StHalftoneScreen.stipple => _poisson(size, pitch, random),
      StHalftoneScreen.am => _staggered(size, pitch),
    };
    final thresholds = Float32List(pts.length ~/ 2);
    for (var i = 0; i < thresholds.length; i++) {
      thresholds[i] = random.nextDouble();
    }
    final cols = (size.width / noiseCell).ceil() + 2;
    final rows = (size.height / noiseCell).ceil() + 2;
    final noise = Float32List(cols * rows);
    for (var i = 0; i < noise.length; i++) {
      noise[i] = random.nextDouble() * 2 - 1;
    }
    return HalftoneCloud._(pts, thresholds, noise, cols);
  }

  /// なめらかな値ノイズ（-1〜1）。
  double noiseAt(double x, double y) {
    final gx = x / noiseCell;
    final gy = y / noiseCell;
    final x0 = gx.floor().clamp(0, _noiseCols - 2);
    final y0 = gy.floor().clamp(0, _noise.length ~/ _noiseCols - 2);
    double smooth(double v) => v * v * (3 - 2 * v);
    final fx = smooth((gx - x0).clamp(0.0, 1.0));
    final fy = smooth((gy - y0).clamp(0.0, 1.0));
    double at(int c, int r) => _noise[r * _noiseCols + c];
    final top = at(x0, y0) + (at(x0 + 1, y0) - at(x0, y0)) * fx;
    final bottom = at(x0, y0 + 1) + (at(x0 + 1, y0 + 1) - at(x0, y0 + 1)) * fx;
    return top + (bottom - top) * fy;
  }

  /// Bridson 法のポアソンディスク。点同士の距離が [r] 以上になる。
  static Float32List _poisson(Size size, double r, math.Random random) {
    final w = size.width;
    final h = size.height;
    final cell = r / math.sqrt2;
    final cols = (w / cell).ceil() + 1;
    final rows = (h / cell).ceil() + 1;
    final grid = Int32List(cols * rows)..fillRange(0, cols * rows, -1);
    final xs = <double>[];
    final ys = <double>[];
    final active = <int>[];

    void add(double x, double y) {
      final i = xs.length;
      xs.add(x);
      ys.add(y);
      active.add(i);
      grid[(y / cell).floor() * cols + (x / cell).floor()] = i;
    }

    bool fits(double x, double y) {
      if (x < 0 || y < 0 || x >= w || y >= h) return false;
      final cx = (x / cell).floor();
      final cy = (y / cell).floor();
      for (
        var yy = math.max(0, cy - 2);
        yy <= math.min(rows - 1, cy + 2);
        yy++
      ) {
        for (
          var xx = math.max(0, cx - 2);
          xx <= math.min(cols - 1, cx + 2);
          xx++
        ) {
          final j = grid[yy * cols + xx];
          if (j < 0) continue;
          final dx = xs[j] - x;
          final dy = ys[j] - y;
          if (dx * dx + dy * dy < r * r) return false;
        }
      }
      return true;
    }

    add(random.nextDouble() * w, random.nextDouble() * h);
    const attempts = 20;
    while (active.isNotEmpty) {
      final pick = random.nextInt(active.length);
      final i = active[pick];
      var placed = false;
      for (var k = 0; k < attempts; k++) {
        final angle = random.nextDouble() * math.pi * 2;
        final dist = r * (1 + random.nextDouble());
        final x = xs[i] + math.cos(angle) * dist;
        final y = ys[i] + math.sin(angle) * dist;
        if (fits(x, y)) {
          add(x, y);
          placed = true;
          break;
        }
      }
      if (!placed) {
        active[pick] = active.last;
        active.removeLast();
      }
    }
    final out = Float32List(xs.length * 2);
    for (var i = 0; i < xs.length; i++) {
      out[i * 2] = xs[i];
      out[i * 2 + 1] = ys[i];
    }
    return out;
  }

  /// 行ごとに半ピッチずらした格子。
  static Float32List _staggered(Size size, double pitch) {
    final out = <double>[];
    final rows = (size.height / pitch).ceil() + 1;
    final cols = (size.width / pitch).ceil() + 2;
    for (var r = 0; r < rows; r++) {
      final shift = r.isOdd ? pitch / 2 : 0.0;
      for (var c = -1; c < cols; c++) {
        out
          ..add(c * pitch + shift)
          ..add(r * pitch);
      }
    }
    return Float32List.fromList(out);
  }
}

/// 網点の階調を描く。
class HalftonePainter extends CustomPainter {
  const HalftonePainter({
    required this.color,
    required this.screen,
    required this.pitch,
    required this.direction,
    required this.start,
    this.extent,
    required this.progress,
    required this.seed,
    required this.devicePixelRatio,
  });

  final Color color;
  final StHalftoneScreen screen;

  /// stipple では点同士の最小距離、am では格子の間隔。
  final double pitch;

  /// 濃くなる向き。
  final AxisDirection direction;
  final double start;

  /// 階調の長さ（論理ピクセル、濃い端から測る）。指定すると [start] より優先する。
  final double? extent;

  /// 刷られ具合（0〜1）。トーンに掛けるので、stipple ではしきい値の低い点から
  /// 順に現れる。
  final double progress;
  final int seed;
  final double devicePixelRatio;

  /// トーンのむらの強さ。
  static const _noiseAmount = 0.35;

  /// stipple の点の直径（[pitch] に対する割合）。トーン 0 で [_stippleDotBase]、
  /// トーン 1 で [_stippleDotBase] + [_stippleDotGrow]。既定の間隔 2.0 で
  /// 直径 0.84〜2.54。間隔より太るので、濃い側では点同士が重なる。
  /// halftone-ui の点の大きさの決め方（半径 0.42 + 0.85 × トーン）に合わせた。
  static const _stippleDotBase = 0.42;
  static const _stippleDotGrow = 0.85;

  /// stipple の点の大きさの段階数。段階ごとに一度に描く。
  static const _stippleLevels = 16;

  /// am の点の直径の上限（[pitch] に対する割合）。隣とくっつく手前で止める。
  static const _amMaxDot = 0.95;

  /// am の点の大きさの段階数。細かくして縞を見せない。
  static const _amLevels = 16;

  double _snap(double v) => (v * devicePixelRatio).round() / devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || pitch <= 0 || progress <= 0) return;
    final horizontal =
        direction == AxisDirection.left || direction == AxisDirection.right;
    final axis = horizontal ? size.width : size.height;
    final extent = this.extent;
    final start = extent == null
        ? this.start
        : (1 - extent / axis).clamp(0.0, 0.95);
    final cloud = HalftoneCloud.of(
      size: size,
      pitch: pitch,
      seed: seed,
      screen: screen,
    );

    double toneAt(double x, double y) {
      final t = switch (direction) {
        AxisDirection.right => x / size.width,
        AxisDirection.left => 1 - x / size.width,
        AxisDirection.down => y / size.height,
        AxisDirection.up => 1 - y / size.height,
      };
      final base = halftoneTone(t.clamp(0.0, 1.0), start: start);
      if (base == 0) return 0;
      // むらは掛け算で入れる。トーンが 0 のところには点を出さない。
      final n = cloud.noiseAt(x, y) * _noiseAmount;
      return (base * (1 + n) * progress).clamp(0.0, 1.0);
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round;

    switch (screen) {
      case StHalftoneScreen.stipple:
        // 点はトーンに合わせて太らせる。大きさを段階に丸め、段階ごとに描く。
        final buckets = List.generate(_stippleLevels + 1, (_) => <double>[]);
        for (var i = 0; i < cloud.length; i++) {
          final x = cloud.points[i * 2];
          final y = cloud.points[i * 2 + 1];
          final tone = toneAt(x, y);
          if (tone <= cloud.thresholds[i]) continue;
          buckets[(tone * _stippleLevels).round()]
            ..add(_snap(x))
            ..add(_snap(y));
        }
        for (var level = 0; level <= _stippleLevels; level++) {
          final points = buckets[level];
          if (points.isEmpty) continue;
          paint.strokeWidth =
              pitch *
              (_stippleDotBase + _stippleDotGrow * level / _stippleLevels);
          canvas.drawRawPoints(
            ui.PointMode.points,
            Float32List.fromList(points),
            paint,
          );
        }
      case StHalftoneScreen.am:
        final buckets = List.generate(_amLevels + 1, (_) => <double>[]);
        for (var i = 0; i < cloud.length; i++) {
          final x = cloud.points[i * 2];
          final y = cloud.points[i * 2 + 1];
          final tone = toneAt(x, y);
          if (tone <= 0) continue;
          // 濃さは点の面積で出すので、直径はトーンの平方根に比例させる。
          final level = (math.sqrt(tone) * _amLevels).round();
          if (level == 0) continue;
          buckets[level]
            ..add(_snap(x))
            ..add(_snap(y));
        }
        for (var level = 1; level <= _amLevels; level++) {
          final points = buckets[level];
          if (points.isEmpty) continue;
          paint.strokeWidth = pitch * _amMaxDot * level / _amLevels;
          canvas.drawRawPoints(
            ui.PointMode.points,
            Float32List.fromList(points),
            paint,
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HalftonePainter old) =>
      old.color != color ||
      old.screen != screen ||
      old.pitch != pitch ||
      old.direction != direction ||
      old.start != start ||
      old.extent != extent ||
      old.progress != progress ||
      old.seed != seed ||
      old.devicePixelRatio != devicePixelRatio;
}
