import 'package:flutter/widgets.dart';
import 'package:islamic_text/src/style/islamic_text_style_resolver.dart';
import 'package:islamic_text/src/utils/islamic_text_span_builder.dart';

/// A text widget that replaces Islamic phrases
/// (e.g. "صلى الله عليه وسلم") with compact ligatures (e.g. ﷺ)
/// and renders them using a bundled font.
///
/// No setup is required: the font ships with the package.
///
/// ```dart
/// IslamicText(text: 'محمد صلى الله عليه وسلم')
/// ```
///
/// Screen readers announce the original phrase. Text copied from a
/// selection contains the ligature characters; convert it back with
/// `LigatureReplacer().decode(copiedText)`.
class IslamicText extends StatelessWidget {
  /// Creates an [IslamicText] widget.
  const IslamicText({
    super.key,
    required this.text,
    this.normalTextStyle,
    this.islamicTextStyle,
    this.ligatureScale = IslamicTextStyleResolver.defaultLigatureScale,
    this.textAlign,
    this.textDirection,
    this.strutStyle,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
    this.locale,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.semanticsLabel,
    this.semanticsIdentifier,
  });

  /// Original text containing Islamic phrases.
  final String text;

  /// Text style used for normal (non-ligature) text.
  /// Defaults to the ambient [DefaultTextStyle].
  final TextStyle? normalTextStyle;

  /// Optional overrides for Islamic ligature text, merged on top of
  /// [normalTextStyle]. A `fontSize` here takes precedence over
  /// [ligatureScale]; a `height` here replaces the default of `1`.
  final TextStyle? islamicTextStyle;

  /// Ligature font size relative to the normal font size. Defaults to
  /// `1.25`. Ignored when [islamicTextStyle] sets a `fontSize`.
  final double ligatureScale;

  /// How the text is aligned horizontally. See [Text.textAlign].
  final TextAlign? textAlign;

  /// Directionality of the text. Defaults to the ambient [Directionality].
  final TextDirection? textDirection;

  /// Strut style for the paragraph. See [Text.strutStyle].
  final StrutStyle? strutStyle;

  /// Maximum number of lines. See [Text.maxLines].
  final int? maxLines;

  /// How visual overflow is handled. See [Text.overflow].
  final TextOverflow? overflow;

  /// Whether the text breaks at soft line breaks. See [Text.softWrap].
  final bool? softWrap;

  /// Font scaling strategy. See [Text.textScaler].
  final TextScaler? textScaler;

  /// Locale used to select region-specific glyphs. See [Text.locale].
  final Locale? locale;

  /// How text width is measured. See [Text.textWidthBasis].
  final TextWidthBasis? textWidthBasis;

  /// How the first and last line's height is applied.
  /// See [Text.textHeightBehavior].
  final TextHeightBehavior? textHeightBehavior;

  /// Selection highlight color. See [Text.selectionColor].
  final Color? selectionColor;

  /// Replaces the whole text for accessibility. When `null`, screen
  /// readers read the original text, including the full phrases.
  final String? semanticsLabel;

  /// Identifier for the semantics node, e.g. for UI tests. Unlike
  /// `Text.semanticsIdentifier` (Flutter 3.32+), this is applied with a
  /// [Semantics] wrapper, so it works on every supported Flutter version.
  final String? semanticsIdentifier;

  @override
  Widget build(BuildContext context) {
    final Widget result = Text.rich(
      IslamicTextSpanBuilder(
        text: text,
        unresolvedNormalStyle: normalTextStyle,
        unresolvedIslamicStyle: islamicTextStyle,
        ligatureScale: ligatureScale,
      ).build(context),
      textAlign: textAlign,
      textDirection: textDirection ?? Directionality.of(context),
      strutStyle: strutStyle,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textScaler: textScaler,
      locale: locale,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      semanticsLabel: semanticsLabel,
    );
    // Text.semanticsIdentifier needs Flutter 3.32; Semantics.identifier
    // exists since 3.19. Text itself wraps its child the same way.
    if (semanticsIdentifier == null) return result;
    return Semantics(identifier: semanticsIdentifier, child: result);
  }
}
