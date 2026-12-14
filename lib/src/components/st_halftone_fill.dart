import 'package:flutter/widgets.dart';

import '../foundation/halftone.dart';
import '../theme/st_theme.dart';

export '../foundation/halftone.dart' show StHalftoneScreen;

/// 網点の階調で領域を塗る。ON・選択中・完了などの「インクが乗った」状態に使う。
///
/// [direction] の向きに濃くなる。既定の網目は FM スティップル
/// （[StHalftoneScreen.stipple]）で、ブルーノイズの点群のうちトーンが
/// しきい値を超えた点だけを描く。濃い端でもベタにはしない。
/// [printed] を切り替えると、網点が [frames] コマで刷られる（消える）。
/// 刷られるときは、しきい値の低い点から順に現れる。
/// 動きを減らす設定のときは、すぐに最後のコマを出す。
///
/// 幅のある部品にだけ使う。小さい部品では階調が読めない。
/// 中身（文字・アイコン）は点がまばらな側に置く。
class StHalftoneFill extends StatefulWidget {
  const StHalftoneFill({
    super.key,
    this.printed = true,
    this.animateIn = false,
    this.screen = StHalftoneScreen.stipple,
    this.direction = AxisDirection.right,
    this.start = 0.2,
    this.extent,
    this.color,
    this.pitch,
    this.seed = 1,
    this.frames = 4,
    this.frameDuration = const Duration(milliseconds: 60),
    this.child,
  }) : assert(start >= 0 && start < 1),
       assert(frames > 0);

  /// 網点を出すかどうか。
  final bool printed;

  /// 最初から [printed] が true のとき、刷られていく動きを見せるかどうか。
  final bool animateIn;

  /// 網目の種類。
  final StHalftoneScreen screen;

  /// 濃くなる向き。
  final AxisDirection direction;

  /// 最初の点が出る位置（0〜1）。そこからまばらに始まり、濃い端に向かって濃くなる。
  final double start;

  /// 階調の長さ（論理ピクセル、濃い端から測る）。この範囲の外には点を出さない。
  /// 指定すると [start] より優先する。中身の幅が変わっても、濃い部分の長さをそろえたいときに使う。
  final double? extent;

  /// 点の色。null ならテーマの `accent`。
  final Color? color;

  /// 点の間隔（論理ピクセル）。stipple では点同士の最小距離、am では格子の
  /// 間隔。null なら stipple は [defaultStipplePitch]、am は [defaultAmPitch]。
  final double? pitch;

  /// stipple の既定の点の間隔。点はトーンに合わせて直径 0.84〜2.54 に太る。
  static const defaultStipplePitch = 2.0;

  /// am の既定の格子の間隔。
  static const defaultAmPitch = 4.0;

  /// 点の並びとトーンのむらを決める seed。
  final int seed;

  /// 刷られるまでのコマ数。
  final int frames;

  /// 1 コマの長さ。
  final Duration frameDuration;

  /// 網点の上に重ねる子。
  final Widget? child;

  @override
  State<StHalftoneFill> createState() => _StHalftoneFillState();
}

class _StHalftoneFillState extends State<StHalftoneFill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.frameDuration * widget.frames,
    value: widget.printed && !widget.animateIn ? 1 : 0,
  );

  bool _started = false;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _runTo(bool printed) {
    final target = printed ? 1.0 : 0.0;
    if (_reduceMotion) {
      _controller.value = target;
    } else if (printed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (widget.printed && widget.animateIn) _runTo(true);
    }
  }

  @override
  void didUpdateWidget(StHalftoneFill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.frameDuration * widget.frames;
    if (oldWidget.printed != widget.printed) _runTo(widget.printed);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // 補間せず、コマ単位で進める。
        final frame = (_controller.value * widget.frames).ceil();
        return CustomPaint(
          painter: HalftonePainter(
            color: widget.color ?? theme.accent,
            screen: widget.screen,
            pitch:
                widget.pitch ??
                switch (widget.screen) {
                  StHalftoneScreen.stipple =>
                    StHalftoneFill.defaultStipplePitch,
                  StHalftoneScreen.am => StHalftoneFill.defaultAmPitch,
                },
            direction: widget.direction,
            start: widget.start,
            extent: widget.extent,
            progress: frame / widget.frames,
            seed: widget.seed,
            devicePixelRatio: dpr,
          ),
          child: child,
        );
      },
      child: widget.child ?? const SizedBox.expand(),
    );
  }
}
