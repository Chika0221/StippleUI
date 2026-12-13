# stipple

ドットと罫線を基調にした UI コンポーネント集の Flutter パッケージ。

計器と印刷物をイメージした見た目にする。角は 0、色は白黒にアクセントを 1 色だけ足し、奥行きは影ではなく網点と罫線で出す。AI が UI を操作している区間では、アクセントを補色に切り替えて見分けられるようにする。

設計の詳細は [Spec.md](Spec.md) にまとめている。

## 状態

まだ開発の初期段階。今あるのはテーマ（`StTheme` と `StThemeData`）と、`StButton`、`StSwitch`、`StSegmentMeter`、`StDotGrid`、`StAgentScope`、`StHalftoneFill`、`StToast` と `StToaster`。`example/` のギャラリーで、ライトとダーク、AI 操作中の表示を切り替えて試せる。

## 使い方

```dart
import 'package:stipple/stipple.dart';

StTheme(
  data: const StThemeData.light(),
  child: child,
);
```

## 開発

```sh
flutter pub get
flutter analyze
flutter test
cd example && flutter pub get && flutter test
cd example && flutter run
```
