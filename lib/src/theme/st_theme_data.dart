import 'package:flutter/widgets.dart';

/// stipple のテーマ値。
///
/// コンポーネントは色や余白を直書きせず、ここのロール経由で参照する。
/// 角丸はトークンにしない（常に 0）。
@immutable
class StThemeData {
  const StThemeData({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.foreground,
    required this.muted,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.agentAccent,
    required this.onAgentAccent,
    this.hairline = 1,
    this.strong = 2,
    this.unit = 4,
    this.labelStyle = _defaultLabelStyle,
    this.bodyStyle = _defaultBodyStyle,
  });

  /// ライトテーマの既定値。
  const StThemeData.light()
    : brightness = Brightness.light,
      background = const Color(0xFFFFFFFF),
      surface = const Color(0xFFF4F4F4),
      foreground = const Color(0xFF111111),
      muted = const Color(0xFF6B6B6B),
      border = const Color(0xFFD4D4D4),
      accent = const Color(0xFFD71921),
      onAccent = const Color(0xFFFFFFFF),
      agentAccent = const Color(0xFF00717C),
      onAgentAccent = const Color(0xFFFFFFFF),
      hairline = 1,
      strong = 2,
      unit = 4,
      labelStyle = _defaultLabelStyle,
      bodyStyle = _defaultBodyStyle;

  /// ダークテーマの既定値。
  const StThemeData.dark()
    : brightness = Brightness.dark,
      background = const Color(0xFF111111),
      surface = const Color(0xFF1A1A1A),
      foreground = const Color(0xFFF5F5F5),
      muted = const Color(0xFF8A8A8A),
      border = const Color(0xFF333333),
      accent = const Color(0xFFE5252A),
      onAccent = const Color(0xFFFFFFFF),
      agentAccent = const Color(0xFF0DC4D6),
      onAgentAccent = const Color(0xFF000000),
      hairline = 1,
      strong = 2,
      unit = 4,
      labelStyle = _defaultLabelStyle,
      bodyStyle = _defaultBodyStyle;

  static const _monoFallback = [
    'JetBrains Mono',
    'IBM Plex Mono',
    'DejaVu Sans Mono',
    'Menlo',
    'Consolas',
  ];

  static const _defaultLabelStyle = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: _monoFallback,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2,
    height: 1.2,
  );

  static const _defaultBodyStyle = TextStyle(fontSize: 14, height: 1.5);

  final Brightness brightness;

  /// 画面の背景。
  final Color background;

  /// パネルなど一段上の面。
  final Color surface;

  /// 文字と線。
  final Color foreground;

  /// 補助の文字や無効状態。
  final Color muted;

  /// 罫線。
  final Color border;

  /// 普段のアクセント。
  final Color accent;

  /// [accent] の上に乗る文字色。
  final Color onAccent;

  /// AI が操作しているときのアクセント（[accent] の補色）。
  final Color agentAccent;

  /// [agentAccent] の上に乗る文字色。
  final Color onAgentAccent;

  /// 細い線の太さ。
  final double hairline;

  /// 太い線の太さ。フォーカスなどに使う。
  final double strong;

  /// 余白の基本単位。余白は [space] で倍数として取る。
  final double unit;

  /// 等幅のラベル用の文字スタイル（色は含まない）。
  final TextStyle labelStyle;

  /// 本文用の文字スタイル（色は含まない）。
  final TextStyle bodyStyle;

  /// [unit] の [n] 倍の余白。
  double space(num n) => unit * n;

  /// AI が操作している区間用。[accent] を [agentAccent] に差し替える。
  ///
  /// 何度かけても結果は同じ。
  StThemeData asAgent() =>
      copyWith(accent: agentAccent, onAccent: onAgentAccent);

  StThemeData copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? foreground,
    Color? muted,
    Color? border,
    Color? accent,
    Color? onAccent,
    Color? agentAccent,
    Color? onAgentAccent,
    double? hairline,
    double? strong,
    double? unit,
    TextStyle? labelStyle,
    TextStyle? bodyStyle,
  }) {
    return StThemeData(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      foreground: foreground ?? this.foreground,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      agentAccent: agentAccent ?? this.agentAccent,
      onAgentAccent: onAgentAccent ?? this.onAgentAccent,
      hairline: hairline ?? this.hairline,
      strong: strong ?? this.strong,
      unit: unit ?? this.unit,
      labelStyle: labelStyle ?? this.labelStyle,
      bodyStyle: bodyStyle ?? this.bodyStyle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StThemeData &&
      other.brightness == brightness &&
      other.background == background &&
      other.surface == surface &&
      other.foreground == foreground &&
      other.muted == muted &&
      other.border == border &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.agentAccent == agentAccent &&
      other.onAgentAccent == onAgentAccent &&
      other.hairline == hairline &&
      other.strong == strong &&
      other.unit == unit &&
      other.labelStyle == labelStyle &&
      other.bodyStyle == bodyStyle;

  @override
  int get hashCode => Object.hash(
    brightness,
    background,
    surface,
    foreground,
    muted,
    border,
    accent,
    onAccent,
    agentAccent,
    onAgentAccent,
    hairline,
    strong,
    unit,
    labelStyle,
    bodyStyle,
  );
}
