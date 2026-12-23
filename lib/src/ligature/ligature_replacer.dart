/// A single Islamic phrase found in a piece of text.
class LigatureMatch {
  /// Creates a match. Normally produced by [LigatureReplacer.findPhrases].
  const LigatureMatch({
    required this.start,
    required this.end,
    required this.source,
    required this.symbol,
    required this.phrase,
  });

  /// Index of the first code unit of the match in the searched text.
  final int start;

  /// Index just past the last code unit of the match in the searched text.
  final int end;

  /// The text exactly as it appeared in the input, including any
  /// diacritics, tatweel or spelling variant.
  final String source;

  /// The Private Use Area character the bundled font draws as a ligature.
  final String symbol;

  /// The canonical spelling of the phrase (without diacritics).
  final String phrase;
}

/// Finds well-known Islamic phrases in Arabic text and maps them to the
/// Private Use Area (PUA) characters that the bundled `IslamicPhrases`
/// font draws as ligatures.
///
/// Matching is tolerant of common writing variations:
/// - Arabic diacritics (tashkeel) and tatweel, e.g. `صلّى الله عليه وسلّم`
/// - `ي` / `ى` and `ا` / `ٱ` written interchangeably
/// - any run of whitespace between words, and a detached conjunction
///   `و`, e.g. `صلى الله عليه و سلم`
///
/// A phrase only matches as whole words: `رضي الله عنهن` is left untouched
/// instead of being split into `رضي الله عنه` + `ن`.
///
/// [decode] maps PUA characters back to the canonical phrase spelling, so
/// encoding is reversible up to normalisation of the variations above.
/// Note that [decode] cannot tell a PUA character produced by [encode] from
/// the same character already present in the input.
class LigatureReplacer {
  /// Creates a replacer. All state is static, so instances are free.
  const LigatureReplacer();

  /// PUA symbols mapped to the canonical phrase each one stands for.
  /// These code points must match the glyphs in `islamic_phrases.ttf`.
  static const Map<String, String> _puaMap = {
    '\uE001': 'جل جلاله',
    '\uE002': 'عز وجل',
    '\uE003': 'رضي الله عنهما',
    '\uE004': 'رضي الله عنهم',
    '\uE005': 'رضي الله عنها',
    '\uE006': 'رضي الله عنه',
    '\uE007': 'سبحانه وتعالى',
    '\uE008': 'عليه السلام',
    '\uE009': 'صلى الله عليه وسلم',
  };

  /// Symbols ordered longest phrase first, so alternation prefers the
  /// longest candidate. Capture group `i + 1` of [_phrasePattern] belongs
  /// to `_orderedSymbols[i]`.
  static final List<String> _orderedSymbols = _puaMap.keys.toList()
    ..sort((a, b) => _puaMap[b]!.length.compareTo(_puaMap[a]!.length));

  static final RegExp _phrasePattern = RegExp(
    _orderedSymbols.map((s) => '(${_patternFor(_puaMap[s]!)})').join('|'),
    unicode: true,
  );

  static final RegExp _symbolPattern = RegExp(_puaMap.keys.join('|'));

  /// Optional tashkeel marks, superscript alef and tatweel after a letter.
  static const String _marks = '[\u064B-\u065F\u0670\u0640]*';

  /// Letters that are commonly written interchangeably.
  static const Map<String, String> _letterVariants = {
    'ي': '[يى]',
    'ى': '[يى]',
    'ا': '[اٱ]',
  };

  static String _patternFor(String phrase) {
    final buffer = StringBuffer(r'(?<![\p{L}\p{M}])');
    final words = phrase.split(' ');
    for (var w = 0; w < words.length; w++) {
      if (w > 0) buffer.write(r'\s+');
      final word = words[w];
      for (var i = 0; i < word.length; i++) {
        final letter = word[i];
        buffer
          ..write(_letterVariants[letter] ?? letter)
          ..write(_marks);
        // The conjunction و is sometimes written detached: "و سلم".
        if (i == 0 && letter == 'و' && word.length > 1) buffer.write(r'\s?');
      }
    }
    buffer.write(r'(?![\p{L}\p{M}])');
    return buffer.toString();
  }

  /// Returns every phrase in [input], in order, without overlaps.
  Iterable<LigatureMatch> findPhrases(String input) sync* {
    for (final match in _phrasePattern.allMatches(input)) {
      for (var i = 0; i < _orderedSymbols.length; i++) {
        if (match.group(i + 1) != null) {
          final symbol = _orderedSymbols[i];
          yield LigatureMatch(
            start: match.start,
            end: match.end,
            source: match.group(0)!,
            symbol: symbol,
            phrase: _puaMap[symbol]!,
          );
          break;
        }
      }
    }
  }

  /// Replaces every phrase in [input] with its PUA symbol.
  String encode(String input) {
    final buffer = StringBuffer();
    var cursor = 0;
    for (final match in findPhrases(input)) {
      buffer
        ..write(input.substring(cursor, match.start))
        ..write(match.symbol);
      cursor = match.end;
    }
    buffer.write(input.substring(cursor));
    return buffer.toString();
  }

  /// Replaces every PUA symbol in [input] with its canonical phrase.
  ///
  /// Use it to turn text copied from an `IslamicText` back into readable
  /// Arabic, e.g. in a `SelectionArea` copy handler.
  String decode(String input) =>
      input.replaceAllMapped(_symbolPattern, (m) => _puaMap[m.group(0)]!);

  /// The canonical phrase for [symbol], or `null` if it is not a symbol.
  String? phraseFor(String symbol) => _puaMap[symbol];

  /// All PUA symbols this replacer can produce.
  List<String> get symbols => _puaMap.keys.toList(growable: false);
}
