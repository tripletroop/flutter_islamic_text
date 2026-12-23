import 'package:flutter/widgets.dart';

/// Family name of the bundled ligature font, as declared in pubspec.yaml.
const String kIslamicFontFamily = 'IslamicPhrases';

/// Package that declares [kIslamicFontFamily].
const String kIslamicFontPackage = 'islamic_text';

/// Resolves the effective text styles for normal text and for
/// Islamic ligatures.
class IslamicTextStyleResolver {
  /// How much larger ligatures are than the surrounding text by default.
  static const double defaultLigatureScale = 1.25;

  /// Resolves styles against the [DefaultTextStyle] of [context].
  ///
  /// [islamicStyle] is merged on top of [normalStyle]. Unless it sets them
  /// itself, the ligature gets a font size of the surrounding size times
  /// [ligatureScale], `height: 1` and even leading distribution, so it
  /// does not stretch the line.
  factory IslamicTextStyleResolver({
    required BuildContext context,
    TextStyle? normalStyle,
    TextStyle? islamicStyle,
    double ligatureScale = defaultLigatureScale,
  }) {
    final inherited = DefaultTextStyle.of(context).style;
    final normal = normalStyle ?? inherited;
    final baseFontSize = inherited.merge(normalStyle).fontSize ?? 14.0;

    final islamic = normal.merge(islamicStyle).copyWith(
          fontFamily: kIslamicFontFamily,
          package: kIslamicFontPackage,
          fontSize: islamicStyle?.fontSize ?? baseFontSize * ligatureScale,
          height: islamicStyle?.height ?? 1,
          leadingDistribution:
              islamicStyle?.leadingDistribution ?? TextLeadingDistribution.even,
        );
    return IslamicTextStyleResolver._(normal, islamic);
  }

  IslamicTextStyleResolver._(this.normalStyle, this.islamicStyle);

  /// Style for normal text segments.
  final TextStyle normalStyle;

  /// Style for Islamic ligatures.
  final TextStyle islamicStyle;
}
