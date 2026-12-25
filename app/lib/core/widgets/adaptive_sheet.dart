import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../routing/app_router.dart' show openWordProvider, openSoundProvider, linkForWord;
import '../../features/dict_card/widgets/copy_link_button.dart';
import 'layout_mode.dart';

/// Drop-in for [showModalBottomSheet] used with an [AdaptiveScrollSheet] (the
/// DraggableScrollableSheet pattern used across the app).
///
/// Phones and tablets: exactly [showModalBottomSheet]. Desktop (expanded): a side panel that
/// slides in from the right, full height; click outside or press Esc to close. Sheet content
/// is unchanged and still closes itself with `Navigator.pop(ctx)`.
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  String? routeWord,
  String? routeSound,
}) {
  // Web URL (/w/<word>) while the word's card is open; see core/routing/app_router.dart.
  if (routeWord != null && routeWord.characters.length > 1) {
    final container = ProviderScope.containerOf(context, listen: false);
    container.read(openWordProvider.notifier).set(routeWord);
    return _open<T>(
      context,
      builder,
      isScrollControlled,
      useSafeArea,
      kIsWeb ? linkForWord(routeWord) : null,
    ).whenComplete(() {
      if (container.read(openWordProvider) == routeWord) {
        container.read(openWordProvider.notifier).set(null);
      }
    });
  }
  // /am/<sound> while a Hán-Việt sound list is open (the sheet may switch sound itself).
  if (routeSound != null) {
    final container = ProviderScope.containerOf(context, listen: false);
    container.read(openSoundProvider.notifier).set(routeSound);
    return _open<T>(context, builder, isScrollControlled, useSafeArea, null)
        .whenComplete(() => container.read(openSoundProvider.notifier).set(null));
  }
  return _open<T>(context, builder, isScrollControlled, useSafeArea, null);
}

Future<T?> _open<T>(
  BuildContext context,
  WidgetBuilder builder,
  bool isScrollControlled,
  bool useSafeArea,
  String? link,
) {
  if (!LayoutScope.isExpanded(context)) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      builder: builder,
    );
  }
  final width = (MediaQuery.sizeOf(context).width * 0.4).clamp(440.0, 600.0);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black26,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, _, _) {
      final theme = Theme.of(ctx);
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color:
              theme.bottomSheetTheme.backgroundColor ??
              theme.colorScheme.surface,
          elevation: 12,
          child: SizedBox(
            width: width,
            height: double.infinity,
            child: SafeArea(
              // Esc closes (explicitly: the dialog route's own Esc handling needs focus inside).
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): () =>
                      Navigator.of(ctx).maybePop(),
                },
                child: Focus(
                  autofocus: true,
                  child: Stack(
                    children: [
                      _SidePanelScope(child: Builder(builder: builder)),
                      // Top-left: sheets keep their own actions (edit, bookmark…) at the top right.
                      Positioned(
                        top: 4,
                        left: 4,
                        child: IconButton(
                          tooltip: MaterialLocalizations.of(ctx)
                              .closeButtonTooltip,
                          icon: const Icon(Icons.close, size: 24),
                          onPressed: () => Navigator.of(ctx).maybePop(),
                        ),
                      ),
                      if (link != null)
                        Positioned(
                          top: 4,
                          left: 52,
                          child: CopyLinkButton(link: () => link, size: 20),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
}

class _SidePanelScope extends InheritedWidget {
  const _SidePanelScope({required super.child});
  @override
  bool updateShouldNotify(_SidePanelScope old) => false;
}

/// [DraggableScrollableSheet] in a bottom sheet; a plain full-height scrollable inside the
/// desktop side panel of [showAdaptiveSheet]. Same parameters.
class AdaptiveScrollSheet extends StatefulWidget {
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final bool expand;
  final ScrollableWidgetBuilder builder;
  const AdaptiveScrollSheet({
    super.key,
    this.initialChildSize = 0.5,
    this.minChildSize = 0.25,
    this.maxChildSize = 1.0,
    this.expand = true,
    required this.builder,
  });

  @override
  State<AdaptiveScrollSheet> createState() => _AdaptiveScrollSheetState();
}

class _AdaptiveScrollSheetState extends State<AdaptiveScrollSheet> {
  ScrollController? _ctrl;

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.getInheritedWidgetOfExactType<_SidePanelScope>() != null) {
      return widget.builder(context, _ctrl ??= ScrollController());
    }
    return DraggableScrollableSheet(
      initialChildSize: widget.initialChildSize,
      minChildSize: widget.minChildSize,
      maxChildSize: widget.maxChildSize,
      expand: widget.expand,
      builder: widget.builder,
    );
  }
}
