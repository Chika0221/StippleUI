import 'package:flutter/widgets.dart';

import 'st_theme_data.dart';

/// 子孫に [StThemeData] を渡す。
class StTheme extends InheritedWidget {
  const StTheme({super.key, required this.data, required super.child});

  final StThemeData data;

  /// 最も近い [StTheme] の値を返す。無ければライトテーマの既定値。
  static StThemeData of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<StTheme>()?.data ??
        const StThemeData.light();
  }

  @override
  bool updateShouldNotify(StTheme oldWidget) => data != oldWidget.data;
}
