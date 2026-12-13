import 'package:flutter/widgets.dart';

import '../foundation/halftone.dart';
import '../theme/st_theme.dart';

/// 網点の階調で領域を塗る。ON・選択中・完了などの「インクが乗った」状態に使う。
///
/// 点は [direction] の向きに大きくなり、端でほぼベタになる。
/// [printed] を切り替えると、網点が [frames] コマで刷られる（消える）。
/// 動きを減らす設定のときは、すぐに最後のコマを出す。
///
/// 幅のある部品にだけ使う。小さい部品では階調が読めない。
/// 中身（文字・アイコン）は点がまばらな側に置く。
class StHalftoneFill extends StatefulWidget {
  const StHalftoneFill({
    super.key,
    this.printed = true,
    this.animateIn = false,
    this.direction = AxisDirection.right,
    this.start = 0.35,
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

  /// 濃くなる向き。
  final AxisDirection direction;

  /// 階調が始まる位置（0〜1）。これより手前はまばらな点だけ。
  final double start;

  /// 階調の長さ（論理ピクセル、濃い端から測る）。指定すると [start] より
  /// 優先する。中身の幅が変わっても、濃い部分の長さをそろえたいときに使う。
  final double? extent;

  /// 点の色。null ならテーマの `accent`。
  final Color? color;

  /// 点の間隔。null ならテーマの `space(1.5)`。
  final double? pitch;

  /// 点描の尾の並びを決める seed。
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
            pitch: widget.pitch ?? theme.space(1.5),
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
