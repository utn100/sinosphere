import '../../core/services/tts_service.dart';
import 'sentences.dart';
import 'widgets/read_aloud_bar.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/services/ai_service.dart';
import '../../core/services/ocr_service.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart'
    show TextRecognitionScript;
import '../../core/services/lang_mode_provider.dart';
import '../graph/graph_provider.dart'
    show graphProvider, koreanGraphSearchProvider;
import '../settings/settings_screen.dart';
import '../shell/app_shell.dart';
import 'models/token.dart';
import 'reader_provider.dart';
import 'seeded_texts.dart';
import 'seeded_texts_kr.dart';
import 'widgets/annotated_text.dart';
import 'widgets/token_detail_sheet.dart';
import 'widgets/harvest_panel.dart';
import 'widgets/history_list.dart';
import '../../core/widgets/web_selectable.dart';
import '../../core/widgets/adaptive_sheet.dart';
import '../../core/widgets/layout_mode.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final _textCtrl   = TextEditingController();
  final _titleCtrl  = TextEditingController();
  final _focusNode  = FocusNode();
  final _ocr        = OcrService();
  bool _showHistory = false;
  bool _showTranslation = false;
  late final TtsService _tts;
  final _readingKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsProvider);
    _tts.queueIndex.addListener(_keepReadingVisible);
  }

  /// Scroll so the sentence being read stays on screen (only scrolls when it isn't).
  void _keepReadingVisible() {
    if (_tts.queueIndex.value == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _readingKey.currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 300),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
  }

  @override
  void dispose() {
    _tts.queueIndex.removeListener(_keepReadingVisible);
    if (_tts.queueIndex.value != null) _tts.stop();
    _textCtrl.dispose();
    _titleCtrl.dispose();
    _focusNode.dispose();
    _panelScroll.dispose();
    super.dispose();
  }

  void _annotate() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    final title = _titleCtrl.text.trim().isNotEmpty ? _titleCtrl.text.trim() : null;
    ref.read(readerProvider.notifier).annotate(text, title: title);
  }

  void _loadSeeded(String text, String title) {
    _textCtrl.text = text;
    _titleCtrl.clear();
    ref.read(readerProvider.notifier).annotate(text, title: title);
    FocusScope.of(context).unfocus();
  }

  Future<void> _pickImage() async {
    final fromCamera = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(AppLocalizations.of(ctx).readerPickGallery),
            onTap: () => Navigator.pop(ctx, false),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: Text(AppLocalizations.of(ctx).readerPickCamera),
            onTap: () => Navigator.pop(ctx, true),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (fromCamera == null || !mounted) return;
    final isKorean = ref.read(langModeProvider) == LangMode.korean;
    ref.read(readerProvider.notifier).setExtractingOcr(true);
    try {
      final text = await _ocr.pickAndExtract(
        fromCamera: fromCamera,
        script: isKorean
            ? TextRecognitionScript.korean
            : TextRecognitionScript.chinese,
      );
      if (!mounted) return;
      if (text != null) {
        setState(() => _textCtrl.text = text);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isKorean
              ? AppLocalizations.of(context).readerNoKrText
              : AppLocalizations.of(context).readerNoZhText)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).readerImageError(e.toString()))),
        );
      }
    } finally {
      if (mounted) ref.read(readerProvider.notifier).setExtractingOcr(false);
    }
  }

  // Desktop: the tapped word's details stay in a panel beside the text (no popup per word).
  Token? _panelToken;
  final _panelScroll = ScrollController();

  Widget _withTokenPanel(BuildContext context, Widget content) {
    if (!LayoutScope.isExpanded(context)) return content;
    final c = context.colors;
    final hasTokens = ref.read(readerProvider).tokens.isNotEmpty;
    final token = hasTokens ? _panelToken : null;
    final width = (MediaQuery.sizeOf(context).width * 0.34).clamp(400.0, 560.0);
    return Row(children: [
      Expanded(child: content),
      const VerticalDivider(width: 1),
      Container(
        width: width,
        color: c.cardBg,
        child: token == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(AppLocalizations.of(context).readerTapHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textMuted, fontSize: 13)),
                ),
              )
            : TokenDetailSheet(
                key: ValueKey(token),
                token: token,
                scrollController: _panelScroll,
                onDone: () => setState(() => _panelToken = null),
              ),
      ),
    ]);
  }

  void _showTokenSheet(Token token) {
    if (LayoutScope.isExpanded(context)) {
      setState(() => _panelToken = token);
      if (_panelScroll.hasClients) _panelScroll.jumpTo(0);
      return;
    }
    showAdaptiveSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => AdaptiveScrollSheet(
        initialChildSize: 0.45, minChildSize: 0.3, maxChildSize: 0.9,
        expand: false,
        builder: (_, ctrl) => TokenDetailSheet(token: token, scrollController: ctrl),
      ),
    );
  }

  // Long-press navigates to Graph tab
  void _longPressToken(Token token) {
    final langMode = ref.read(langModeProvider);
    if (langMode == LangMode.korean) {
      // KR mode: use hanja (simplified) for the graph pivot lookup
      final simp = token.simplified;
      if (simp != null && simp.isNotEmpty) {
        ref.read(koreanGraphSearchProvider.notifier).set(
            (simplified: simp, hangul: token.text));
      }
    } else {
      // ZH mode: existing behavior
      final notifier = ref.read(graphProvider.notifier);
      if (token.isCompound) {
        notifier.setFocalWord(token.text, token.text.split(''));
      } else {
        notifier.setFocal(token.text);
      }
    }
    ref.read(tabIndexProvider.notifier).set(1);
  }

  @override
  Widget build(BuildContext context) {
    final c        = context.colors;
    final t        = AppLocalizations.of(context);
    final state    = ref.watch(readerProvider);
    final sentences = splitSentences(state.tokens);
    final langMode = ref.watch(langModeProvider);
    final isKorean = langMode == LangMode.korean;

    // Keep the paste field in sync when rawText is set from OUTSIDE the reader
    // (e.g. the Practice Reading screen seeds a story via annotate()). Guard on
    // inequality so we never clobber what the user is actively typing.
    ref.listen(readerProvider.select((s) => s.rawText), (_, rawText) {
      if (rawText.isNotEmpty && _textCtrl.text != rawText) {
        _textCtrl.text = rawText;
      }
    });

    // When the language mode changes mid-session, tokens segmented under the old
    // language are invalid under the new one (e.g. Chinese tokens rendered by the
    // Korean code path show blank romaja). Clear the reader so the user starts
    // fresh in the new language instead of seeing stale output.
    // Passage reading stops when the passage changes or the user leaves the tab.
    ref.listen(readerProvider.select((s) => s.tokens), (prev, next) {
      if (!identical(prev, next) && _tts.queueIndex.value != null) _tts.stop();
    });
    ref.listen(tabIndexProvider, (prev, next) {
      if (prev != next && _tts.queueIndex.value != null) _tts.stop();
    });

    ref.listen(langModeProvider, (prev, next) {
      if (prev != null && prev != next) {
        ref.read(readerProvider.notifier).clearAnnotation();
        _textCtrl.clear();
      }
    });

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: _withTokenPanel(context, Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Stack(children: [
          Column(children: [
            // ── Header ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 8),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.readerTitle,
                      style: TextStyle(color: c.text, fontSize: 22,
                          fontWeight: FontWeight.w800)),
                  Text(
                    isKorean
                        ? t.readerSubtitleKr
                        : t.readerSubtitleZh,
                    style: TextStyle(color: c.textMuted, fontSize: 11)),
                ])),
                if (isKorean) ...[
                  // Highlight toggle: color-codes Sino-Korean words
                  _ModeChip(
                    label: state.mode == AnnotationMode.romaja ? t.readerHighlightOn : t.readerHighlight,
                    active: state.mode == AnnotationMode.romaja,
                    color: const Color(0xFF818CF8),
                    onTap: () {
                      final next = state.mode == AnnotationMode.romaja
                          ? AnnotationMode.none
                          : AnnotationMode.romaja;
                      ref.read(readerProvider.notifier).setMode(next);
                    },
                  ),
                ] else ...[
                  _ModeChip(label: 'PY',
                      active: state.mode == AnnotationMode.pinyin || state.mode == AnnotationMode.both,
                      color: const Color(0xFF38BDF8),
                      onTap: () {
                        final hasPY = state.mode == AnnotationMode.pinyin || state.mode == AnnotationMode.both;
                        final hasHV = state.mode == AnnotationMode.hanviet || state.mode == AnnotationMode.both;
                        ref.read(readerProvider.notifier).setMode(
                            hasPY ? (hasHV ? AnnotationMode.hanviet : AnnotationMode.none)
                                  : (hasHV ? AnnotationMode.both : AnnotationMode.pinyin));
                      }),
                  const SizedBox(width: 6),
                  _ModeChip(label: 'HV',
                      active: state.mode == AnnotationMode.hanviet || state.mode == AnnotationMode.both,
                      onTap: () {
                        final hasPY = state.mode == AnnotationMode.pinyin || state.mode == AnnotationMode.both;
                        final hasHV = state.mode == AnnotationMode.hanviet || state.mode == AnnotationMode.both;
                        ref.read(readerProvider.notifier).setMode(
                            hasHV ? (hasPY ? AnnotationMode.pinyin : AnnotationMode.none)
                                  : (hasPY ? AnnotationMode.both : AnnotationMode.hanviet));
                      }),
                ],
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.history, color: c.textMuted, size: 20),
                  onPressed: () => setState(() => _showHistory = !_showHistory),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ]),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  Text(t.readerSamples,
                      style: TextStyle(color: c.textMuted, fontSize: 9,
                          fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: isKorean ? kSeededTextsKr.length : kSeededTexts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final s = isKorean ? kSeededTextsKr[i] : kSeededTexts[i];
                        final chipColor = isKorean ? const Color(0xFF818CF8) : AppTheme.hanviet;
                        return GestureDetector(
                          onTap: () => _loadSeeded(s.text, s.title),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: chipColor.withAlpha(26),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: chipColor.withAlpha(64), width: 0.5),
                            ),
                            child: Text(s.title,
                                style: TextStyle(color: chipColor,
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Input action buttons row
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppTheme.semantic.withAlpha(128)),
                          foregroundColor: AppTheme.semantic,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.edit_note, size: 14),
                        label: Text(t.readerPasteText,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        onPressed: () {
                          _textCtrl.clear();
                          _titleCtrl.clear();
                          _focusNode.requestFocus();
                        },
                      ),
                    ),
                    // On-device OCR (ML Kit) is mobile-only — hidden on web.
                    if (!kIsWeb) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppTheme.phonetic.withAlpha(128)),
                          foregroundColor: AppTheme.phonetic,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: state.isExtractingOcr
                            ? const SizedBox(width: 14, height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.image_search, size: 14),
                        label: Text(state.isExtractingOcr ? t.readerExtracting : t.readerFromImage,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        onPressed: state.isExtractingOcr ? null : _pickImage,
                      ),
                    ),
                    ],
                  ]),
                  const SizedBox(height: 12),

                  // ── Input area ────────────────────────────────────────
                  TextField(
                    controller: _textCtrl,
                    focusNode: _focusNode,
                    maxLines: 4,
                    style: TextStyle(color: c.text, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: isKorean
                          ? t.readerHintPasteKr
                          : t.readerHintPasteZh,
                      hintStyle: TextStyle(color: c.textMuted),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  // Title field — shown when text is non-empty
                  if (_textCtrl.text.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    TextField(
                      controller: _titleCtrl,
                      style: TextStyle(color: c.text, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: t.readerTitleHint,
                        hintStyle: TextStyle(color: c.textMuted, fontSize: 12),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.hanviet,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: state.isAnnotating
                          ? const SizedBox(width: 16, height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.black))
                          : const Icon(Icons.auto_awesome, size: 16),
                      label: Text(state.isAnnotating
                          ? (isKorean ? t.readerAnalyzing : t.readerAnnotating)
                          : (isKorean ? t.readerAnalyzeButton : t.readerAnnotateButton),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                      onPressed: state.isAnnotating ? null : _annotate,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(t.readerSavedAuto,
                      style: TextStyle(color: c.textMuted, fontSize: 10),
                      textAlign: TextAlign.center),

                  // ── Annotated text ────────────────────────────────────
                  if (state.tokens.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: c.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border, width: 0.5),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(state.title,
                              style: TextStyle(color: c.textMuted, fontSize: 10,
                                  fontWeight: FontWeight.w700, letterSpacing: 1))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.semantic.withAlpha(26),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(t.readerAnnotatedBadge,
                                style: const TextStyle(color: AppTheme.semantic, fontSize: 9,
                                    fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 8),
                          ReadAloudBar(
                            sentences: sentences,
                            lang: ref.watch(langModeProvider) == LangMode.korean
                                ? SpeakLang.ko : SpeakLang.zh,
                          ),
                        ]),
                        const SizedBox(height: 12),
                        ValueListenableBuilder<int?>(
                          valueListenable: _tts.queueIndex,
                          builder: (context, idx, _) {
                            final span = idx != null && idx < sentences.length
                                ? sentences[idx] : null;
                            return AnnotatedText(
                              tokens: state.tokens, mode: state.mode,
                              onTokenTap: _showTokenSheet,
                              onTokenLongPress: _longPressToken, // Fix 5
                              highlightStart: span?.start,
                              highlightEnd: span?.end,
                              highlightKey: _readingKey,
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(t.readerTapHint,
                            style: TextStyle(color: c.textMuted, fontSize: 10),
                            textAlign: TextAlign.center),
                      ]),
                    ),
                    const SizedBox(height: 12),

                    // Fix 2: filled emerald button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.semantic,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.format_list_bulleted, size: 16),
                        label: Text(t.readerSaveToDecks,
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        onPressed: () =>
                            ref.read(readerProvider.notifier).toggleHarvest(),
                      ),
                    ),

                    // Fix 8: English translation card
                    const SizedBox(height: 8),
                    WebSelectable(child: _TranslationCard(
                      tokens: state.tokens,
                      aiTranslation: state.aiTranslation,
                      isTranslating: state.isTranslating,
                      translateFailed: state.translateFailed,
                      expanded: _showTranslation,
                      onToggle: () => setState(() => _showTranslation = !_showTranslation),
                      onTranslate: () => ref.read(readerProvider.notifier).translateWithAi(),
                    )),
                  ],

                  // ── Harvest panel ─────────────────────────────────────
                  if (state.showHarvest) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 320,
                      child: const HarvestPanel(),
                    ),
                  ],
                ],
              ),
            ),
          ]),

          // ── History overlay ───────────────────────────────────────────
          if (_showHistory)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showHistory = false),
                child: Container(color: Colors.black.withAlpha(128)),
              ),
            ),
          if (_showHistory)
            Positioned(
              bottom: 0, left: 0, right: 0,
              height: MediaQuery.of(context).size.height * 0.6,
              child: HistoryList(
                  onClose: () => setState(() => _showHistory = false)),
            ),
        ]),
          ),
        )),
      ),
    );
  }
}


class _TranslationCard extends ConsumerStatefulWidget {
  final List<Token> tokens;
  final String? aiTranslation;
  final bool isTranslating;
  final bool translateFailed;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onTranslate;

  const _TranslationCard({
    required this.tokens,
    required this.aiTranslation, required this.isTranslating,
    required this.translateFailed,
    required this.expanded, required this.onToggle, required this.onTranslate,
  });

  @override
  ConsumerState<_TranslationCard> createState() => _TranslationCardState();
}

class _TranslationCardState extends ConsumerState<_TranslationCard> {
  bool _showGloss = false;

  String _buildGloss() {
    final parts = <String>[];
    for (final t in widget.tokens) {
      if (!t.isCjk) continue;
      final def = t.englishDef.isNotEmpty ? t.englishDef.split(';').first.trim() : '?';
      parts.add('${t.text}($def)');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = AppLocalizations.of(context);
    if (widget.tokens.isEmpty) return const SizedBox.shrink();

    final settingsAsync = ref.watch(llmSettingsProvider);
    final aiConfigured = settingsAsync.when(
      data: (s) => s.isConfigured, loading: () => false, error: (_, _) => false,
    );

    return Container(
      decoration: BoxDecoration(
        color: c.cardBg, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        InkWell(
          onTap: widget.onToggle,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              const Icon(Icons.translate, size: 14, color: AppTheme.phonetic),
              const SizedBox(width: 8),
              Text(t.readerTranslationEnglish, style: TextStyle(color: c.text, fontSize: 13,
                  fontWeight: FontWeight.w700)),
              const Spacer(),
              Icon(widget.expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: c.textMuted, size: 18),
            ]),
          ),
        ),
        if (widget.expanded) ...[
          Divider(height: 0.5, thickness: 0.5, color: c.border),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Fix 6: AI translation FIRST
              if (widget.isTranslating)
                Shimmer.fromColors(
                  baseColor: AppTheme.phonetic.withAlpha(26),
                  highlightColor: AppTheme.phonetic.withAlpha(64),
                  child: Container(height: 60,
                      decoration: BoxDecoration(color: c.cardBg,
                          borderRadius: BorderRadius.circular(8))),
                )
              else if (widget.translateFailed) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.coral.withAlpha(15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.coral.withAlpha(51)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: AppTheme.coral, size: 14),
                    const SizedBox(width: 8),
                    Expanded(child: Text(t.readerTranslationFailed,
                        style: const TextStyle(color: AppTheme.coral,
                            fontSize: 12, fontWeight: FontWeight.w600))),
                  ]),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.coral),
                      foregroundColor: AppTheme.coral,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.refresh, size: 14),
                    label: Text(t.readerRetryTranslation,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    onPressed: widget.onTranslate,
                  ),
                ),
              ]
              else if (widget.aiTranslation != null) ...[
                Text(t.readerAiTranslation,
                    style: TextStyle(color: c.textMuted, fontSize: 9,
                        fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 6),
                Text(widget.aiTranslation!,
                    style: TextStyle(color: c.text, fontSize: 13, height: 1.6)),
              ] else if (!aiConfigured)
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.phonetic.withAlpha(15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.phonetic.withAlpha(51)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.info_outline, color: AppTheme.phonetic, size: 14),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t.readerConfigureAi,
                          style: const TextStyle(color: AppTheme.phonetic,
                              fontSize: 12, fontWeight: FontWeight.w600))),
                    ]),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.phonetic),
                      foregroundColor: AppTheme.phonetic,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.auto_awesome, size: 14),
                    label: Text(t.readerTranslateWithAi,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    onPressed: widget.onTranslate,
                  ),
                ),

              // Fix 6: word-by-word gloss collapsible BELOW
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => setState(() => _showGloss = !_showGloss),
                child: Row(children: [
                  Text(t.readerWordByWord,
                      style: TextStyle(color: c.textMuted, fontSize: 10,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(width: 4),
                  Icon(_showGloss ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: c.textMuted, size: 14),
                ]),
              ),
              if (_showGloss) ...[
                const SizedBox(height: 6),
                Text(_buildGloss(),
                    style: TextStyle(color: c.textSub, fontSize: 11, height: 1.5)),
              ],
            ]),
          ),
        ],
      ]),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color color;

  const _ModeChip({
    required this.label, required this.active,
    required this.onTap, this.color = AppTheme.hanviet,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color.withAlpha(51) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: active ? color : color.withAlpha(64), width: 1),
        ),
        child: Text(label,
            style: TextStyle(
                color: active ? color : color.withAlpha(128),
                fontSize: 11, fontWeight: FontWeight.w800)),
      ),
    );
  }
}
