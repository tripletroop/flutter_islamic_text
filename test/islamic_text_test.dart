import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_text/islamic_text.dart';

void main() {
  const replacer = LigatureReplacer();

  group('LigatureReplacer', () {
    test('encodes known phrases into PUA symbols', () {
      expect(replacer.encode('الله عز وجل'), 'الله \uE002');
      expect(replacer.encode('محمد صلى الله عليه وسلم'), 'محمد \uE009');
    });

    test('decodes symbols back to canonical phrases', () {
      expect(replacer.decode('هذا \uE009'), 'هذا صلى الله عليه وسلم');
    });

    test('round-trips text with several phrases', () {
      const text = 'قال رسول الله صلى الله عليه وسلم عن أبي بكر رضي الله عنه';
      final encoded = replacer.encode(text);
      expect(encoded, 'قال رسول الله \uE009 عن أبي بكر \uE006');
      expect(replacer.decode(encoded), text);
    });

    test('prefers the longest phrase', () {
      expect(replacer.encode('رضي الله عنهما'), '\uE003');
      expect(replacer.encode('رضي الله عنهم'), '\uE004');
      expect(replacer.encode('رضي الله عنها'), '\uE005');
      expect(replacer.encode('رضي الله عنه'), '\uE006');
    });

    test('only matches whole words', () {
      expect(replacer.encode('رضي الله عنهن'), 'رضي الله عنهن');
      expect(replacer.encode('عز وجلال'), 'عز وجلال');
      expect(replacer.encode('(عز وجل)'), '(\uE002)');
    });

    test('matches tashkeel, tatweel and spelling variants', () {
      expect(replacer.encode('صلّى اللهُ عليهِ وسلّم'), '\uE009');
      expect(replacer.encode('صلـى الله عليه وسلم'), '\uE009');
      expect(replacer.encode('صلي الله عليه وسلم'), '\uE009');
      expect(replacer.encode('صلى الله عليه و سلم'), '\uE009');
      expect(replacer.encode('صلى  الله\nعليه وسلم'), '\uE009');
      expect(replacer.encode('سبحانه وتعالي'), '\uE007');
      expect(replacer.encode('عليه ٱلسلام'), '\uE008');
    });

    test('findPhrases reports source text and positions', () {
      const text = 'موسى عليهِ السلام';
      final match = replacer.findPhrases(text).single;
      expect(match.start, 5);
      expect(match.end, text.length);
      expect(match.source, 'عليهِ السلام');
      expect(match.phrase, 'عليه السلام');
      expect(match.symbol, '\uE008');
    });

    test('leaves text without phrases unchanged', () {
      expect(replacer.encode(''), '');
      expect(replacer.encode('hello world'), 'hello world');
    });
  });

  group('IslamicTextSpanBuilder', () {
    Future<TextSpan> buildSpan(
      WidgetTester tester,
      String text, {
      TextStyle? normal,
      TextStyle? islamic,
      double scale = 1.25,
      double defaultFontSize = 20,
    }) async {
      late TextSpan span;
      await tester.pumpWidget(
        DefaultTextStyle(
          style: TextStyle(fontSize: defaultFontSize),
          child: Builder(
            builder: (context) {
              span = IslamicTextSpanBuilder(
                text: text,
                unresolvedNormalStyle: normal,
                unresolvedIslamicStyle: islamic,
                ligatureScale: scale,
              ).build(context);
              return const SizedBox();
            },
          ),
        ),
      );
      return span;
    }

    testWidgets('splits text into normal and ligature spans', (tester) async {
      final span = await buildSpan(tester, 'محمد صلى الله عليه وسلم نبي');
      final children = span.children!.cast<TextSpan>();
      expect(children.map((s) => s.text), ['محمد ', '\uE009', ' نبي']);
    });

    testWidgets('ligature spans carry the original phrase as semantics', (
      tester,
    ) async {
      final span = await buildSpan(tester, 'محمد صلّى الله عليه وسلّم');
      final ligature = span.children![1] as TextSpan;
      expect(ligature.semanticsLabel, 'صلّى الله عليه وسلّم');
      expect(
        span.toPlainText(includeSemanticsLabels: true),
        'محمد صلّى الله عليه وسلّم',
      );
    });

    testWidgets('uses the bundled package font', (tester) async {
      final span = await buildSpan(tester, 'عز وجل');
      final style = (span.children!.single as TextSpan).style!;
      expect(style.fontFamily, 'packages/islamic_text/IslamicPhrases');
    });

    testWidgets('scales the ligature from the inherited font size', (
      tester,
    ) async {
      // normal style without a fontSize: size comes from DefaultTextStyle.
      final span = await buildSpan(
        tester,
        'عز وجل',
        normal: const TextStyle(color: Color(0xFFFF0000)),
        scale: 1.5,
      );
      final style = (span.children!.single as TextSpan).style!;
      expect(style.fontSize, 30);
      expect(style.color, const Color(0xFFFF0000));
      expect(style.height, 1);
    });

    testWidgets('user islamic style overrides size and height', (tester) async {
      final span = await buildSpan(
        tester,
        'عز وجل',
        islamic: const TextStyle(fontSize: 40, height: 1.6),
      );
      final style = (span.children!.single as TextSpan).style!;
      expect(style.fontSize, 40);
      expect(style.height, 1.6);
    });
  });

  testWidgets('IslamicText exposes the full phrase to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: IslamicText(text: 'محمد صلى الله عليه وسلم'),
      ),
    );
    expect(find.bySemanticsLabel('محمد صلى الله عليه وسلم'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('IslamicText applies semanticsIdentifier', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: IslamicText(
          text: 'محمد صلى الله عليه وسلم',
          semanticsIdentifier: 'greeting',
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(IslamicText));
    expect(node.identifier, 'greeting');
    expect(node.label, 'محمد صلى الله عليه وسلم');
    handle.dispose();
  });
}
