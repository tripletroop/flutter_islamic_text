## 2.1.0

### Changed

- Removed the `material_ui` dependency. The package only needs `package:flutter/widgets.dart`, so it now works in any app (Material, Cupertino or plain `WidgetsApp`) and the minimum versions drop to **Flutter 3.19.0 / Dart 3.3.0** (2.0.0 required Flutter 3.47.0 / Dart 3.13.0). No code changes are needed.
- `semanticsIdentifier` is now applied with a `Semantics` wrapper instead of `Text.semanticsIdentifier` (Flutter 3.32+), so it works on all supported versions.
- The font is now declared as a package font, so it is bundled and registered automatically. **No setup code is needed.** `IslamicTextFontLoader` is deprecated, and `load()` is now a no-op that you can delete.
  - **Note:** the font is now registered as `packages/islamic_text/IslamicPhrases`. If your app used `fontFamily: 'IslamicPhrases'` directly in its own `TextStyle` (outside `IslamicText`), add `package: 'islamic_text'` to that style.
- Phrase matching is done in a single pass with one cached regular expression, instead of re-encoding the text on every build.
- Phrases are matched as whole words only. `رضي الله عنهن` is no longer split into `رضي الله عنه` + `ن`.
- A user-supplied `height` or `leadingDistribution` in `islamicTextStyle` is no longer overridden.
- Ligature size is now computed from the inherited `DefaultTextStyle` font size when `normalTextStyle` has no `fontSize` (previously a fixed 14).

### Added

- Matching tolerates tashkeel, tatweel, `ي`/`ى`, `ا`/`ٱ`, extra whitespace and a detached `و` (e.g. `صلّى الله عليه و سلم`).
- Screen readers announce the original phrase: each ligature span sets `semanticsLabel`.
- `ligatureScale` on `IslamicText` and `IslamicTextSpanBuilder` (default `1.25`).
- `LigatureReplacer`, `LigatureMatch` and `LigatureReplacer.findPhrases` are now exported, e.g. for decoding copied text.
- Dartdoc for all public APIs.

### Fixed

- Unit tests updated for the PUA encoding.

---

## 2.0.0

### Breaking Changes

- Now depends on the standalone [`material_ui`](https://pub.dev/packages/material_ui) package instead of `package:flutter/material.dart`.
- **Requires Flutter >= 3.47.0 and Dart >= 3.13.0**, the minimum versions supported by `material_ui`.
- No public API changes: once your app runs on a supported Flutter version, `IslamicText` is used exactly as before.

---

## 1.1.1

### Changed

- Broadened Dart SDK compatibility to `>=2.17.0 <4.0.0` to support more Flutter projects.
- Updated development lint configuration.
- No functional or API changes.

## 1.1.0

### Fixed

- Fixed incorrect rendering order when multiple Islamic ligatures appear on the same line in RTL text.
- Resolved bidirectional layout issues by removing `WidgetSpan` usage and relying on `TextSpan` only.

### Changed

- Migrated ligature encoding from CJK characters to Unicode Private Use Area (PUA) for correct RTL behavior.
- Updated the bundled font file to reflect new PUA mappings and corrected vertical metrics.
- Removed vertical alignment adjustments; ligature alignment is now handled directly in the font.

### Added

- Exposed `IslamicTextSpanBuilder` as a public API to allow consumers to generate `TextSpan` output directly without using widgets.

### Internal

- Refactored span-building logic into `IslamicTextSpanBuilder` for better separation of concerns and reuse.

## 1.0.3

### Added

- Added all the optional Text.rich attributes to the widget for improved customization.

## 1.0.2

### Changed

- The `FontLoader` now runs at the main() function before runApp to avoid using FutureBuilder every time the font is needed

### Added

- Added `FontGuard` class to assert if the `FontLoader` not loaded

## 1.0.1

### Added

- Runtime font loading using `FontLoader` for the `IslamicPhrases` font.
  - The package now automatically loads the font at runtime.
  - No need to declare the font in the consuming app's `pubspec.yaml`.
- Ensures ligatures render correctly on Android, iOS, and simulators.

### Changed

- Internal widget structure updated to use `FutureBuilder` for font loading.
- Improved cross-platform reliability for the `IslamicText` widget.

## 1.0.0

### Added

- Initial release of `islamic_text` package.
- `IslamicText` widget for rendering Islamic phrases with compact ligatures.
- `LigatureReplacer` for reversible phrase-to-symbol encoding/decoding.
- `IslamicTextStyleResolver` for applying custom fonts.
- Support for custom font **IslamicPhrases**.
- Basic example app included in `/example` folder.
