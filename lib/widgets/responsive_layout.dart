import 'package:material_ui/material_ui.dart';

enum ScreenSize { mobile, tablet, desktop }

class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return ScreenSize.desktop;
    if (width >= 600) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == ScreenSize.mobile;
  static bool isTablet(BuildContext context) =>
      of(context) == ScreenSize.tablet;
  static bool isDesktop(BuildContext context) =>
      of(context) == ScreenSize.desktop;
}

/// Centers content on wide viewports with consistent horizontal padding.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1240,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final size = ResponsiveBreakpoints.of(context);
    final horizontal = switch (size) {
      ScreenSize.mobile => 16.0,
      ScreenSize.tablet => 24.0,
      ScreenSize.desktop => 32.0,
    };

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: horizontal),
          child: child,
        ),
      ),
    );
  }
}
