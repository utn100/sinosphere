import 'models/token.dart';

/// A sentence as a range of Reader tokens: `tokens[start] .. tokens[end]` (inclusive).
class SentenceSpan {
  final int start;
  final int end;
  final String text;
  const SentenceSpan(this.start, this.end, this.text);

  bool contains(int i) => i >= start && i <= end;

  @override
  String toString() => 'SentenceSpan($start..$end "$text")';
}

final _enders = RegExp(r'[。！？!?.…\n]');
// Something worth reading aloud: any letter or digit in any script.
final _speakable = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Split Reader tokens into sentences for reading aloud. Ending punctuation lives in the
/// non-CJK run tokens, so a sentence ends after any token containing 。！？!?.… or a newline.
/// (Closing quotes stay in the same run token, so they remain with their sentence.)
List<SentenceSpan> splitSentences(List<Token> tokens) {
  final out = <SentenceSpan>[];
  var start = 0;
  final buf = StringBuffer();

  void flush(int end) {
    final text = buf.toString().trim();
    if (end >= start && _speakable.hasMatch(text)) {
      out.add(SentenceSpan(start, end, text));
    }
    buf.clear();
    start = end + 1;
  }

  for (var i = 0; i < tokens.length; i++) {
    final t = tokens[i];
    buf.write(t.text);
    if (!t.isCjk && _enders.hasMatch(t.text)) flush(i);
  }
  if (start < tokens.length) flush(tokens.length - 1);
  return out;
}
