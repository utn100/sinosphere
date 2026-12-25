import 'package:flutter_test/flutter_test.dart';
import 'package:sinosphere_rosetta/features/reader/models/token.dart';
import 'package:sinosphere_rosetta/features/reader/sentences.dart';

Token cjk(String s) => Token(text: s, isCjk: true);
Token run(String s) => Token(text: s, isCjk: false);

void main() {
  test('Chinese sentences split on 。 and ？', () {
    final s = splitSentences([cjk('我'), cjk('去'), cjk('学校'), run('。'), cjk('你'), cjk('呢'), run('？')]);
    expect(s.map((e) => e.text), ['我去学校。', '你呢？']);
    expect([s[0].start, s[0].end, s[1].start, s[1].end], [0, 3, 4, 6]);
  });

  test('Korean keeps spaces and splits on . and !', () {
    final s = splitSentences([cjk('학교에'), run(' '), cjk('가요'), run('. '), cjk('좋아요'), run('!')]);
    expect(s.map((e) => e.text), ['학교에 가요.', '좋아요!']);
  });

  test('closing quotes stay with their sentence', () {
    final s = splitSentences([cjk('他说'), run('：“'), cjk('好'), run('。”'), cjk('走'), run('吧')]);
    expect(s.map((e) => e.text), ['他说：“好。”', '走吧']);
  });

  test('newline ends a sentence; trailing text without punctuation kept', () {
    final s = splitSentences([cjk('标题'), run('\n'), cjk('正文')]);
    expect(s.map((e) => e.text), ['标题', '正文']);
  });

  test('punctuation-only spans are skipped', () {
    final s = splitSentences([run('……\n'), cjk('好'), run('。')]);
    expect(s.map((e) => e.text), ['好。']);
    expect(s.single.start, 1);
  });
}
