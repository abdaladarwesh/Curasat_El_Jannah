import 'package:flutter/material.dart';

import 'app_theme.dart';

/// The mushaf page's surface and ink, decided in one place.
///
/// The page is painted by the qcf package, which derives the glyph colour from
/// the page surface it is given (see `QuranPageView.pageIsDarkFor`). The app
/// must therefore hand it a surface, and paint everything else on that page
/// (basmala, dock, footer) with the matching ink. Keeping the pair together in
/// one class is what stops a cream page from ever being drawn with dark-theme
/// ink, or a dark page with dark ink.
@immutable
class MushafPagePalette {
  /// The page background.
  final Color surface;

  /// The colour of anything drawn on [surface].
  final Color ink;

  /// Whether [surface] is dark, i.e. whether the page uses light ink.
  final bool isDark;

  const MushafPagePalette({
    required this.surface,
    required this.ink,
    required this.isDark,
  });

  /// Cream page with dark ink, as the mushaf has always looked.
  static const MushafPagePalette light = MushafPagePalette(
    surface: Color(0xFFFFFCE7),
    ink: Color(0xFF1B1C1A),
    isDark: false,
  );

  /// Dark page with light ink, so dark mode flips background and text together.
  static const MushafPagePalette dark = MushafPagePalette(
    surface: AppDarkColors.background,
    ink: AppDarkColors.onSurface,
    isDark: true,
  );

  /// The single decision: light theme gets the cream page, dark theme the dark
  /// page. Nothing else in the mushaf may pick a page colour or an ink itself.
  factory MushafPagePalette.of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
