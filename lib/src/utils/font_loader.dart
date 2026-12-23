/// Formerly loaded the ligature font at runtime.
///
/// The font is now declared as a package font in `islamic_text`'s
/// pubspec.yaml, so Flutter bundles and registers it automatically and no
/// setup code is needed. This class is kept so existing apps keep
/// compiling. [load] does nothing and [isLoaded] is always `true`.
@Deprecated(
  'The Islamic font is now bundled as a package font and needs no loading. '
  'Remove calls to IslamicTextFontLoader.load(). '
  'This class will be removed in the next major version.',
)
class IslamicTextFontLoader {
  IslamicTextFontLoader._();

  /// Unused. Kept for backwards compatibility.
  static final IslamicTextFontLoader instance = IslamicTextFontLoader._();

  /// Family name of the bundled font. Use it together with
  /// `package: 'islamic_text'` in a `TextStyle`.
  static const String family = 'IslamicPhrases';

  /// Always `true`: the font is available without loading.
  static bool get isLoaded => true;

  /// Does nothing. The font no longer needs to be loaded.
  static Future<void> load() async {}
}
