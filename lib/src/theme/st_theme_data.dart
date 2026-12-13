import 'package:flutter/widgets.dart';

/// stipple のテーマ値。
///
/// コンポーネントは色や余白を直書きせず、ここのロール経由で参照する。
@immutable
class StThemeData {
  const StThemeData({
    required this.brightness,
    required this.background,
    required this.foreground,
  });

  /// ライトテーマの既定値。
  const StThemeData.light()
    : brightness = Brightness.light,
      background = const Color(0xFFFFFFFF),
      foreground = const Color(0xFF111111);

  /// ダークテーマの既定値。
  const StThemeData.dark()
    : brightness = Brightness.dark,
      background = const Color(0xFF111111),
      foreground = const Color(0xFFF5F5F5);

  final Brightness brightness;
  final Color background;
  final Color foreground;

  StThemeData copyWith({
    Brightness? brightness,
    Color? background,
    Color? foreground,
  }) {
    return StThemeData(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StThemeData &&
      other.brightness == brightness &&
      other.background == background &&
      other.foreground == foreground;

  @override
  int get hashCode => Object.hash(brightness, background, foreground);
}
