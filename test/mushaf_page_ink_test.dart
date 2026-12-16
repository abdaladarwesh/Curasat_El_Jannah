import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import 'package:curasat_eljana/theme/mushaf_page_palette.dart';

void main() {
  group('mushaf page palette', () {
    test('light theme is a cream page with dark ink', () {
      const palette = MushafPagePalette.light;
      expect(palette.isDark, isFalse);
      expect(
        palette.surface.computeLuminance(),
        greaterThan(palette.ink.computeLuminance()),
      );
    });

    test('dark theme flips the page and the ink together', () {
      const palette = MushafPagePalette.dark;
      expect(palette.isDark, isTrue);
      expect(
        palette.surface.computeLuminance(),
        lessThan(palette.ink.computeLuminance()),
      );
    });

    test('every palette keeps ink readable against its own surface', () {
      for (final palette in [MushafPagePalette.light, MushafPagePalette.dark]) {
        final gap = (palette.surface.computeLuminance() -
                palette.ink.computeLuminance())
            .abs();
        expect(
          gap,
          greaterThan(0.4),
          reason: 'ink ${palette.ink} on surface ${palette.surface}',
        );
      }
    });

    test('the package derives the same dark/light decision from the surface', () {
      // The mushaf painter picks its glyph colour from the surface it is given.
      // If these ever disagree, the page is drawn with the wrong ink.
      for (final palette in [MushafPagePalette.light, MushafPagePalette.dark]) {
        expect(QuranPageView.pageIsDarkFor(palette.surface), palette.isDark);
        // The glyph filter is black or white; the app's ink is the theme's
        // counterpart. They must at least be on the same side: both light on a
        // dark page, both dark on a light page.
        expect(
          QuranPageView.pageInkFor(palette.surface).computeLuminance() > 0.5,
          palette.ink.computeLuminance() > 0.5,
          reason: 'glyph ink and page ink disagree for ${palette.surface}',
        );
      }
    });
  });
}
