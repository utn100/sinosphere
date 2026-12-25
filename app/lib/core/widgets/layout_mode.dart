import 'package:flutter/widgets.dart';

/// How much room the app has. Decided once from the real window size by `WideLayout`
/// (lib/app.dart) and read anywhere below it with [LayoutScope.of].
///
/// - [compact]: phones (shortest side < 600, so a phone in landscape stays compact).
///   Exactly the mobile UI.
/// - [medium]: tablets / narrow browser windows. Mobile screens in a centred column,
///   navigation rail instead of the bottom bar.
/// - [expanded]: desktop browser (width ≥ 1100). Full-width workspace: graph and character
///   card side by side, side panels instead of bottom sheets.
enum LayoutMode { compact, medium, expanded }

LayoutMode layoutModeFor(Size s) {
  if (s.shortestSide < 600) return LayoutMode.compact;
  return s.width >= 1100 ? LayoutMode.expanded : LayoutMode.medium;
}

class LayoutScope extends InheritedWidget {
  final LayoutMode mode;
  const LayoutScope({super.key, required this.mode, required super.child});

  static LayoutMode of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LayoutScope>()?.mode ?? LayoutMode.compact;

  /// Same as [of] without subscribing (for callbacks such as tap handlers).
  static LayoutMode read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LayoutScope>()?.mode ?? LayoutMode.compact;

  static bool isExpanded(BuildContext context) => read(context) == LayoutMode.expanded;

  @override
  bool updateShouldNotify(LayoutScope old) => old.mode != mode;
}
