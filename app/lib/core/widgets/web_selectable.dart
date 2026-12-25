import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Web only: lets the user select and copy text in read-only content (drag / double-click /
/// long-press, then Ctrl/Cmd+C or the context menu). Flutter draws text on a canvas, so the
/// browser's own selection does nothing there. On Android it is a no-op.
///
/// Use it around read-only areas only - never around a TextField. A SelectionArea takes
/// keyboard focus on every press inside it, which on the web stops a TextField inside it from
/// attaching its browser input on the first tap (typing goes nowhere). That is why this is
/// applied per screen/sheet instead of once around the whole app.
class WebSelectable extends StatelessWidget {
  final Widget child;
  const WebSelectable({super.key, required this.child});

  @override
  Widget build(BuildContext context) => kIsWeb ? SelectionArea(child: child) : child;
}
