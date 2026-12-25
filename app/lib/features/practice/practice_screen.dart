import '../../core/services/compound_text.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'stroke_painter.dart';

class PracticeScreen extends StatefulWidget {
  final String symbol;
  final String pinyin;
  final String hanViet;
  final String englishDef;
  /// Compound word id, to show the audited Vietnamese definition in Vietnamese mode.
  final String? wordId;

  const PracticeScreen({
    super.key,
    required this.symbol,
    required this.pinyin,
    required this.hanViet,
    required this.englishDef,
    this.wordId,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final List<List<Offset>> _strokes = [];
  List<Offset>? _currentStroke;
  double _strokeWidth = 7.0; // 50% of the slider range (2–12)
  int _attempts = 0;
  bool _revealed = false;

  void _onPanStart(DragStartDetails d) {
    setState(() {
      _currentStroke = [d.localPosition];
      _strokes.add(_currentStroke!);
    });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() => _currentStroke?.add(d.localPosition));
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() {
      // A tap or a tiny jitter isn't a stroke: drop it so it doesn't leave a dot.
      final st = _currentStroke;
      if (st != null) {
        var len = 0.0;
        for (var i = 1; i < st.length; i++) {
          len += (st[i] - st[i - 1]).distance;
        }
        if (st.length < 2 || len < 4) _strokes.remove(st);
      }
      _currentStroke = null;
    });
  }

  void _clear() => setState(() { _strokes.clear(); _attempts++; });

  void _toggleReveal() => setState(() => _revealed = !_revealed);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strokeColor = isDark ? Colors.white : Colors.black87;
    final guideColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: c.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.hanViet,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.hanviet,
                  fontSize: 16, fontWeight: FontWeight.w800)),
          Text(widget.pinyin,
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12)),
        ]),
      ),
      body: Column(children: [
        // Meaning — full width under the title so a long definition wraps instead of
        // squeezing the app-bar title.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: DefText(widget.wordId, widget.englishDef, symbol: widget.symbol,
              maxLines: 3, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.textSub, fontSize: 14, height: 1.35)),
        ),
        // Canvas
        Expanded(
          child: LayoutBuilder(builder: (context, constraints) {
            final size = min(constraints.maxWidth - 32,
                            constraints.maxHeight - 80).clamp(100.0, 600.0);
            return Center(
              child: SizedBox(
                width: size, height: size,
                child: Container(
                  decoration: BoxDecoration(
                    color: c.surf,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: c.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: CustomPaint(
                        painter: StrokePainter(
                          strokes: _strokes,
                          guideChar: _revealed ? widget.symbol : '',
                          guideColor: guideColor,
                          strokeColor: strokeColor,
                          strokeWidth: _strokeWidth,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),

        // Toolbar
        SafeArea(
          top: false,
          child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          color: c.bg,
          child: Row(children: [
            Icon(Icons.edit, color: c.textMuted, size: 16),
            Expanded(
              child: Slider(
                value: _strokeWidth,
                min: 2, max: 12,
                activeColor: AppTheme.hanviet,
                inactiveColor: c.border,
                onChanged: (v) => setState(() => _strokeWidth = v),
              ),
            ),
            const SizedBox(width: 8),
            if (_attempts > 0)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text('$_attempts×',
                    style: TextStyle(color: c.textMuted, fontSize: 13)),
              ),
            GestureDetector(
              onTap: _clear,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surf,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.border),
                ),
                child: Text(t.practiceClear,
                    style: TextStyle(color: c.text,
                        fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _toggleReveal,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.hanviet,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_revealed ? t.practiceHide : t.practiceReveal,
                    style: const TextStyle(color: Colors.white,
                        fontWeight: FontWeight.w700, fontSize: 14)),
              ),
            ),
          ]),
        ),  // Container
        ),  // SafeArea
      ]),
    );
  }
}
