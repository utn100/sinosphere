import 'package:flutter/material.dart';
import 'layout_mode.dart';

/// Desktop (expanded) only: shows a single-column screen (settings, practice, onboarding…)
/// in a centred, readable-width column instead of stretched across the window.
/// Elsewhere returns [child] unchanged.
class ReadableColumn extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ReadableColumn({super.key, required this.child, this.maxWidth = 880});

  @override
  Widget build(BuildContext context) {
    if (LayoutScope.of(context) != LayoutMode.expanded) return child;
    final mq = MediaQuery.of(context);
    if (mq.size.width <= maxWidth + 160) return child; // e.g. a desktop pane: already narrow enough
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.brightness == Brightness.dark
          ? Color.lerp(theme.scaffoldBackgroundColor, Colors.black, 0.25)!
          : Color.lerp(theme.scaffoldBackgroundColor, Colors.black, 0.04)!,
      child: Center(
        child: Container(
          width: maxWidth,
          decoration: BoxDecoration(
            border: Border.symmetric(
                vertical: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4))),
          ),
          child: MediaQuery(data: mq.copyWith(size: Size(maxWidth, mq.size.height)), child: child),
        ),
      ),
    );
  }
}

/// Wraps every pushed page (not the first route, which is the app shell) in a
/// [ReadableColumn], keeping the platform's normal transition.
class ReadablePageTransitions extends PageTransitionsBuilder {
  final PageTransitionsTheme base;
  const ReadablePageTransitions(this.base);

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
      Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    return base.buildTransitions<T>(route, context, animation, secondaryAnimation,
        route.isFirst ? child : ReadableColumn(child: child));
  }
}
