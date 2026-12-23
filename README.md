# Islamic Text

[![pub package](https://img.shields.io/pub/v/islamic_text.svg)](https://pub.dev/packages/islamic_text)
[![pub points](https://img.shields.io/pub/points/islamic_text)](https://pub.dev/packages/islamic_text/score)
[![CI](https://github.com/tripletroop/flutter_islamic_text/actions/workflows/ci.yml/badge.svg)](https://github.com/tripletroop/flutter_islamic_text/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A Flutter widget to render Islamic phrases with compact ligatures and custom font.  
This package replaces common phrases like "صلى الله عليه وسلم" with symbols such as "ﷺ" and paints them in a dedicated font. It is designed to be **safe, performant, and extensible** for future glyph rendering.

## Features

- Replace Islamic phrases with compact ligatures
- Render ligatures using a custom font
- Support for multi-line text and text styling
- Zero setup: the font ships with the package
- Tolerant matching: diacritics (tashkeel), tatweel, `ي`/`ى` and `و سلم` variants are recognized
- Whole-word matching only (`رضي الله عنهن` is left untouched)
- Accessible: screen readers announce the full phrase, not the ligature
- `LigatureReplacer` to encode/decode text for serialization or copy/paste
- Pure Dart with no platform code: works on Android, iOS, web, macOS, Windows and Linux

## Preview

| Without IslamicText | With IslamicText |
| ------------------- | ---------------- |
| <img src="https://raw.githubusercontent.com/tripletroop/flutter_islamic_text/main/assets/images/islamic_text_before.webp" alt="Arabic text with Islamic phrases written out in full" width="300"> | <img src="https://raw.githubusercontent.com/tripletroop/flutter_islamic_text/main/assets/images/islamic_text_after.webp" alt="The same text with the phrases rendered as compact ligatures" width="300"> |

---

## Getting Started

### Prerequisites

- Flutter >= 3.19.0
- Dart >= 3.3.0

### Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  islamic_text: ^2.0.0
```

Then run:

```bash
flutter pub get
```

That's it: no font declaration or loading code is needed.

> Upgrading from an older version? `IslamicTextFontLoader.load()` is now a
> deprecated no-op. You can delete the call (and make `main` synchronous again).

---

## Usage

### Simple Example

```dart
import 'package:flutter/material.dart';
import 'package:islamic_text/islamic_text.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('IslamicText Example')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: IslamicText(
          text: 'محمد صلى الله عليه وسلم',
        ),
      ),
    );
  }
}
```

### Custom Styles

```dart
IslamicText(
  text: 'محمد صلى الله عليه وسلم',
  normalTextStyle: TextStyle(fontSize: 18, color: Colors.black87),
  islamicTextStyle: TextStyle(fontSize: 20, color: Colors.green),
  textAlign: TextAlign.center,
)
```

Ligatures are drawn 1.25× the size of the surrounding text by default. Change
it with `ligatureScale`, or set an explicit `fontSize` in `islamicTextStyle`:

```dart
IslamicText(text: 'عمر رضي الله عنه', ligatureScale: 1.5)
```

### Supported Phrases

| Phrase                | Phrase            |
| --------------------- | ----------------- |
| صلى الله عليه وسلم    | عليه السلام       |
| جل جلاله              | عز وجل            |
| سبحانه وتعالى         | رضي الله عنه      |
| رضي الله عنها         | رضي الله عنهما    |
| رضي الله عنهم         |                   |

### Using a `TextSpan`

```dart
Text.rich(
  IslamicTextSpanBuilder(text: 'محمد صلى الله عليه وسلم').build(context),
)
```

### Accessibility and Copy/Paste

Ligatures are stored as Unicode Private Use Area characters. Screen readers
announce the original phrase automatically. Text copied from a selection,
however, contains those private characters. Convert it back with
`LigatureReplacer`:

```dart
const replacer = LigatureReplacer();
final readable = replacer.decode(copiedText);  // 'محمد صلى الله عليه وسلم'
final encoded = replacer.encode('محمد صلى الله عليه وسلم');
```

---

## Additional Information

- **GitHub:** [https://github.com/tripletroop/flutter_islamic_text](https://github.com/tripletroop/flutter_islamic_text)
- **Pub.dev:** [https://pub.dev/packages/islamic_text](https://pub.dev/packages/islamic_text)

### Contributing

1. Fork the repository
2. Create a feature branch
3. Submit a pull request
4. Include tests for new features
5. Make sure `flutter analyze`, `dart format --set-exit-if-changed .` and `flutter test` pass

### Issues

- File issues on the [issue tracker](https://github.com/tripletroop/flutter_islamic_text/issues)
- Include your Flutter/Dart version (`flutter --version`), a minimal code sample and the error output

---

## License

MIT License. See [LICENSE](LICENSE) file.
