import 'dart:async';

import 'package:flutter/widgets.dart';

/// 押せる部品が共通で持つ状態。
@immutable
class PressableState {
  const PressableState({
    required this.enabled,
    required this.hovered,
    required this.pressed,
    required this.focused,
  });

  final bool enabled;
  final bool hovered;
  final bool pressed;

  /// キーボード操作でフォーカスが見えている状態。
  final bool focused;
}

/// ホバー・押下・フォーカスを追い、[builder] に状態を渡す。
///
/// Enter と Space（[ActivateIntent]）でも [onActivate] を呼ぶ。キーで押したときは
/// [keyPressDuration] のあいだ `pressed` にして、押した手応えを見せる。
/// 動きを減らす設定のときは見せない。
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onActivate,
    required this.builder,
    this.autofocus = false,
    this.focusNode,
  });

  /// null なら無効。
  final VoidCallback? onActivate;
  final Widget Function(BuildContext context, PressableState state) builder;
  final bool autofocus;
  final FocusNode? focusNode;

  /// キーで押したときに `pressed` を見せる長さ（60ms のコマを 2 つ）。
  static const keyPressDuration = Duration(milliseconds: 120);

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  /// キーで押した直後だけ true。
  bool _keyPressed = false;
  Timer? _keyTimer;

  bool get _enabled => widget.onActivate != null;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onActivate?.call();
        _flashPressed();
        return null;
      },
    ),
  };

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _flashPressed() {
    if (!mounted || !_enabled) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    _keyTimer?.cancel();
    setState(() => _keyPressed = true);
    _keyTimer = Timer(Pressable.keyPressDuration, () {
      if (mounted) setState(() => _keyPressed = false);
    });
  }

  @override
  void didUpdateWidget(Pressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      _pressed = false;
      _hovered = false;
      _keyPressed = false;
      _keyTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _keyTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PressableState(
      enabled: _enabled,
      hovered: _enabled && _hovered,
      pressed: _enabled && (_pressed || _keyPressed),
      focused: _enabled && _focused,
    );
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor: _enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onActivate,
        child: widget.builder(context, state),
      ),
    );
  }
}
