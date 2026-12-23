import 'package:flutter/widgets.dart';
import 'package:islamic_text/src/ligature/ligature_replacer.dart';
import 'package:islamic_text/src/style/islamic_text_style_resolver.dart';

/// Builds a [TextSpan] in which Islamic phrases are replaced by ligatures.
///
/// Use it directly when you need a span rather than a widget, e.g. inside
/// your own `Text.rich` or `RichText`:
///
/// ```dart
/// Text.rich(
///   IslamicTextSpanBuilder(text: 'محمد صلى الله عليه وسلم').build(context),
/// )
/// ```
///
/// Each ligature span carries the original phrase as its `semanticsLabel`,
/// so screen readers read the phrase, not the ligature character.
class IslamicTextSpanBuilder {
  /// Creates a span builder for [text].
  const IslamicTextSpanBuilder({
    required this.text,
    this.unresolvedNormalStyle,
    this.unresolvedIslamicStyle,
    this.ligatureScale = IslamicTextStyleResolver.defaultLigatureScale,
  });

  /// The original text, which may contain Islamic phrases.
  final String text;

  /// Style for normal text. Defaults to the ambient [DefaultTextStyle].
  final TextStyle? unresolvedNormalStyle;

  /// Overrides for the ligature style, merged on top of the normal style.
  final TextStyle? unresolvedIslamicStyle;

  /// Ligature font size relative to the normal font size. Ignored when
  /// [unresolvedIslamicStyle] sets a `fontSize`.
  final double ligatureScale;

  static const LigatureReplacer _replacer = LigatureReplacer();

  /// Builds the span, resolving styles against [context].
  TextSpan build(BuildContext context) {
    final styles = IslamicTextStyleResolver(
      context: context,
      normalStyle: unresolvedNormalStyle,
      islamicStyle: unresolvedIslamicStyle,
      ligatureScale: ligatureScale,
    );

    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in _replacer.findPhrases(text)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, match.start),
            style: styles.normalStyle,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: match.symbol,
          style: styles.islamicStyle,
          semanticsLabel: match.source,
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(
        TextSpan(text: text.substring(cursor), style: styles.normalStyle),
      );
    }
    return TextSpan(children: spans);
  }
}
