import 'package:flutter/widgets.dart';
import 'package:stipple/stipple.dart';

void main() => runApp(const GalleryApp());

/// stipple のコンポーネント確認用ギャラリー。
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) {
    final theme = _dark ? const StThemeData.dark() : const StThemeData.light();
    return WidgetsApp(
      color: theme.background,
      debugShowCheckedModeBanner: false,
      builder: (context, _) => StTheme(
        data: theme,
        child: StToaster(
          child: GalleryPage(
            dark: _dark,
            onDarkChanged: (v) => setState(() => _dark = v),
          ),
        ),
      ),
    );
  }
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.dark,
    required this.onDarkChanged,
  });

  final bool dark;
  final ValueChanged<bool> onDarkChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  bool _agent = false;
  bool _switch = true;
  double _meter = 0.5;
  int _presses = 0;
  int _toasts = 0;

  static const _messages = [
    'Deploy finished',
    'Build started',
    'Tests passed',
    'Agent edited 3 files',
  ];

  void _showToast() {
    StToaster.of(context).show(_messages[_toasts % _messages.length]);
    _toasts++;
  }

  void _nudge(double delta) =>
      setState(() => _meter = (_meter + delta).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return ColoredBox(
      color: theme.background,
      child: StDotGrid(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(theme.space(8)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Label('STIPPLE GALLERY', color: theme.foreground),
              SizedBox(height: theme.space(6)),
              _Row(
                children: [
                  _LabeledSwitch(
                    label: 'DARK',
                    value: widget.dark,
                    onChanged: widget.onDarkChanged,
                  ),
                  _LabeledSwitch(
                    label: 'AGENT',
                    value: _agent,
                    onChanged: (v) => setState(() => _agent = v),
                  ),
                ],
              ),
              SizedBox(height: theme.space(8)),
              StAgentScope(
                active: _agent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Section('BUTTON'),
                    _Row(
                      children: [
                        StButton(
                          onPressed: () => setState(() => _presses++),
                          label: 'Primary',
                        ),
                        StButton(
                          variant: StButtonVariant.secondary,
                          onPressed: () => setState(() => _presses++),
                          label: 'Secondary',
                        ),
                        StButton(
                          variant: StButtonVariant.outlined,
                          onPressed: () => setState(() => _presses++),
                          label: 'Outlined',
                        ),
                        const StButton(onPressed: null, label: 'Disabled'),
                        _Label('PRESSED $_presses', color: theme.muted),
                      ],
                    ),
                    SizedBox(height: theme.space(3)),
                    _Row(
                      children: [
                        for (final size in StButtonSize.values)
                          StButton(
                            size: size,
                            onPressed: () => setState(() => _presses++),
                            label: size.name,
                          ),
                      ],
                    ),
                    const _Section('SWITCH'),
                    _Row(
                      children: [
                        StSwitch(
                          value: _switch,
                          onChanged: (v) => setState(() => _switch = v),
                        ),
                        const StSwitch(value: false, onChanged: null),
                      ],
                    ),
                    const _Section('SEGMENT METER'),
                    StSegmentMeter(value: _meter, semanticsLabel: 'LEVEL'),
                    SizedBox(height: theme.space(3)),
                    _Row(
                      children: [
                        StButton(
                          variant: StButtonVariant.outlined,
                          onPressed: () => _nudge(-0.25),
                          label: '-25',
                        ),
                        StButton(
                          variant: StButtonVariant.outlined,
                          onPressed: () => _nudge(0.25),
                          label: '+25',
                        ),
                        _Label(
                          '${(_meter * 100).round()}%',
                          color: theme.muted,
                        ),
                      ],
                    ),
                    const _Section('HALFTONE'),
                    const _HalftoneSample(
                      label: 'STIPPLE',
                      screen: StHalftoneScreen.stipple,
                    ),
                    SizedBox(height: theme.space(2)),
                    const _HalftoneSample(
                      label: 'AM',
                      screen: StHalftoneScreen.am,
                    ),
                    const _Section('TOAST'),
                    const StToast(message: 'Deploy finished'),
                    SizedBox(height: theme.space(3)),
                    StButton(
                      variant: StButtonVariant.outlined,
                      onPressed: _showToast,
                      label: 'Show toast',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: theme.space(4), bottom: theme.space(3)),
      child: _Label(text, color: theme.muted),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: StTheme.of(context).labelStyle.copyWith(color: color),
    );
  }
}

class _LabeledSwitch extends StatelessWidget {
  const _LabeledSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StSwitch(value: value, onChanged: onChanged),
        SizedBox(width: theme.space(2)),
        _Label(label, color: theme.foreground),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return Wrap(
      spacing: theme.space(4),
      runSpacing: theme.space(3),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

class _HalftoneSample extends StatelessWidget {
  const _HalftoneSample({required this.label, required this.screen});

  final String label;
  final StHalftoneScreen screen;

  @override
  Widget build(BuildContext context) {
    final theme = StTheme.of(context);
    return SizedBox(
      width: theme.space(80),
      height: theme.space(10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.surface,
          border: Border.all(color: theme.border, width: theme.hairline),
        ),
        child: StHalftoneFill(
          screen: screen,
          animateIn: true,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: theme.space(4)),
              child: _Label(label, color: theme.foreground),
            ),
          ),
        ),
      ),
    );
  }
}
