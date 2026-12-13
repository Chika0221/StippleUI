import 'package:flutter/widgets.dart';
import 'package:stipple/stipple.dart';

void main() => runApp(const GalleryApp());

/// stipple のコンポーネント確認用ギャラリー。
class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    const theme = StThemeData.light();
    return WidgetsApp(
      color: theme.background,
      debugShowCheckedModeBanner: false,
      builder: (context, _) => const StTheme(data: theme, child: GalleryPage()),
    );
  }
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return ColoredBox(
      color: theme.background,
      child: Center(
        child: Text(
          'stipple gallery',
          style: TextStyle(color: theme.foreground, fontSize: 20),
        ),
      ),
    );
  }
}
