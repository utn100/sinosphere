import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// Copies a shareable link (web). The icon turns into a tick for a moment as confirmation,
/// which also works inside side panels and sheets where a SnackBar would be hidden.
class CopyLinkButton extends StatefulWidget {
  final String Function() link;
  final double size;
  const CopyLinkButton({super.key, required this.link, this.size = 24});

  @override
  State<CopyLinkButton> createState() => _CopyLinkButtonState();
}

class _CopyLinkButtonState extends State<CopyLinkButton> {
  bool _copied = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.link()));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    return Tooltip(
      message: _copied ? t.linkCopied : t.copyLink,
      child: GestureDetector(
        onTap: _copy,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _copied ? AppTheme.semantic.withAlpha(36) : c.surf,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_copied ? Icons.check : Icons.link,
                color: _copied ? AppTheme.semantic : c.textMuted, size: widget.size),
          ),
        ),
      ),
    );
  }
}
