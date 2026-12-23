/// Renders Islamic phrases such as "صلى الله عليه وسلم" as compact
/// ligatures (ﷺ) using a bundled font.
///
/// - [IslamicText]: a drop-in replacement for `Text`.
/// - [IslamicTextSpanBuilder]: builds a `TextSpan` for your own rich text.
/// - [LigatureReplacer]: finds phrases and converts text to and from the
///   ligature characters.
library;

export 'src/ligature/ligature_replacer.dart';
export 'src/utils/font_loader.dart';
export 'src/utils/islamic_text_span_builder.dart';
export 'src/widgets/islamic_text_widget.dart';
