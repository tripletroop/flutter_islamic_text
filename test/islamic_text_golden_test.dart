import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_text/islamic_text.dart';

void main() {
  Future<void> loadTestFonts() async {
    // flutter test does not register package fonts automatically, so load
    // the font under the name Flutter gives it: packages/<package>/<family>.
    final fontData = File('lib/fonts/islamic_phrases.ttf').readAsBytesSync();

    final loader = FontLoader('packages/islamic_text/IslamicPhrases')
      ..addFont(Future.value(ByteData.view(fontData.buffer)));

    await loader.load();
  }

  // Goldens are platform-dependent (font rasterization differs between
  // macOS, Linux and Windows), so CI skips them with --exclude-tags golden.
  testWidgets('Islamic ligature renders correctly', tags: ['golden'], (
    tester,
  ) async {
    await loadTestFonts();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                IslamicText(
                  text: 'صلى الله عليه وسلم',
                  normalTextStyle: TextStyle(fontSize: 60),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(IslamicText),
      matchesGoldenFile('goldens/islamic_text_ligature.png'),
    );
  });
}
