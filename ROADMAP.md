# Roadmap

Planned feature ideas for `islamic_text`. Contributions are welcome. Please open an issue to discuss before starting.

## More phrases

- [ ] `رحمه الله` / `رحمها الله` / `رحمهم الله`
- [ ] `تبارك وتعالى`
- [ ] `عليها السلام` / `عليهم السلام`
- [ ] `صلى الله عليه وآله وسلم`
- [ ] `بسم الله الرحمن الرحيم` (﷽)
- [ ] `قدس سره`

Each new phrase needs a glyph in `lib/fonts/islamic_phrases.ttf` at a new Private Use Area code point (next free: `U+E00A`) and an entry in `LigatureReplacer`'s `_puaMap`.

Unicode already defines several of these as standard characters: ﷽ U+FDFD, ﷺ U+FDFA, ﷻ U+FDFB, and the honorifics U+FD40–U+FD4F added in Unicode 14. Using those code points instead of the PUA would mean copied text stays readable, and system fonts could act as a fallback.

## Choosing which phrases to replace

- [ ] Let users enable or disable specific phrases, e.g.
  `IslamicText(text: ..., phrases: {IslamicPhrase.salawat, IslamicPhrase.azzaWaJal})`.

## Composing with existing rich text

- [ ] Let `IslamicTextSpanBuilder` accept an existing `InlineSpan` tree, so ligatures work inside text that already has links, highlights or mixed styles.

## Non-widget API

- [ ] A pure-Dart `String` extension, e.g. `'...'.toIslamicLigatures()` / `.fromIslamicLigatures()`, wrapping `LigatureReplacer.encode` / `decode`.
