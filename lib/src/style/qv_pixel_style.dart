import 'package:flutter/material.dart';
import '../constants.dart';

/// The three tones a code-drawn pixel element is painted from — the same
/// Main / Light Accent / Dark Accent triple every 9-slice PNG family is
/// built on, just passed as colors instead of baked into an image.
class QvPixelColors {
  final Color main;
  final Color light;
  final Color dark;

  const QvPixelColors({
    required this.main,
    required this.light,
    required this.dark,
  });

  /// Same idea as QvButton's `darkened` 50%-black overlay on a texture.
  QvPixelColors darkened([double amount = 0.5]) => QvPixelColors(
        main: Color.lerp(main, Colors.black, amount)!,
        light: Color.lerp(light, Colors.black, amount)!,
        dark: Color.lerp(dark, Colors.black, amount)!,
      );

  static const silver = QvPixelColors(
      main: Color(0xffcbcbcb),
      light: Color(0xffffffff),
      dark: Color(0xffaaaaaa));
  static const fireRed = QvPixelColors(
      main: Color(0xffc22f27),
      light: Color(0xffe2756f),
      dark: Color(0xff8b221c));
  static const iceBlue = QvPixelColors(
      main: Color(0xff367ae0),
      light: Color(0xff90b6ee),
      dark: Color(0xff1c5ab8));
  static const arcanePurple = QvPixelColors(
      main: Color(0xff6a2baa),
      light: Color(0xff9e65d8),
      dark: Color(0xff491e75));
  static const rarityCommon = QvPixelColors(
      main: Color(0xffb57b39),
      light: Color(0xffffd59a),
      dark: Color(0xff603a15));
  static const rarityUncommon = QvPixelColors(
      main: Color(0xffafb8c1),
      light: Color(0xfff2f6fa),
      dark: Color(0xff5c6a78));
  static const rarityRare = QvPixelColors(
      main: Color(0xffe8b634),
      light: Color(0xffffeca3),
      dark: Color(0xff8b5c0f));
  static const rarityEpic = QvPixelColors(
      main: Color(0xff3fa3f0),
      light: Color(0xffa3e3ff),
      dark: Color(0xff114e89));
  static const rarityLegendary = QvPixelColors(
      main: Color(0xffa550e8),
      light: Color(0xffe7b8ff),
      dark: Color(0xff4c188c));
}

extension AppThemePixelColors on AppTheme {
  QvPixelColors get primaryColors =>
      QvPixelColors(main: primaryMain, light: primaryLight, dark: primaryDark);
  QvPixelColors get secondaryColors => QvPixelColors(
      main: secondaryMain, light: secondaryLight, dark: secondaryDark);
  QvPixelColors get surfaceColors =>
      QvPixelColors(main: surfaceMain, light: surfaceLight, dark: surfaceDark);

  /// Recessed fields and wells sitting on a container-coloured card. The
  /// page colour — except on light themes, where page and card are nearly
  /// the same tone, so it is pulled toward Surface's Dark Accent to stay
  /// visible without an outline.
  QvPixelColors get wellColors {
    if (!isLight) return surfaceColors;
    final main = Color.lerp(surfaceMain, surfaceDark, 0.3)!;
    return QvPixelColors(
      main: main,
      light: surfaceLight,
      dark: Color.lerp(main, surfaceDark, 0.6)!,
    );
  }

  QvPixelColors get surfaceContainerColors => QvPixelColors(
      main: surfaceContainerMain,
      light: surfaceContainerLight,
      dark: surfaceContainerDark);
}

enum QvPixelOutline {
  /// No outline ring at all.
  none,

  /// A darker shade of the element's own color.
  tint,

  /// The classic fixed black ring.
  black,
}

enum QvPixelHighlight {
  none,

  /// One light row along the top edge.
  topLine,

  /// Light top + left edges, dark bottom + right edges.
  bevel,
}

/// A code-drawn look for the pixel UI kit: a parameter set for
/// QvPixelBoxPainter. All lengths are in art pixels except [px], the size
/// of one art pixel in logical pixels.
class QvPixelStyle {
  final String id;
  final String displayName;
  final double px;

  /// Corner radius in art pixels; corners are stepped, not smooth.
  final int radius;
  final QvPixelOutline outline;
  final QvPixelHighlight highlight;

  /// Height of the dark band along the bottom of raised elements.
  final int lip;

  /// Height of the drop shadow under raised elements.
  final int shadow;

  /// Ring thickness of card frames (QvCardBorder).
  final int frame;

  /// Whether the rest of a screen should soften to match: filled
  /// checkboxes here, and in the consuming app things like pill chips for
  /// metadata and a rounder font.
  final bool bubbleLayout;

  const QvPixelStyle({
    required this.id,
    required this.displayName,
    this.px = 2,
    this.radius = 5,
    this.outline = QvPixelOutline.tint,
    this.highlight = QvPixelHighlight.topLine,
    this.lip = 0,
    this.shadow = 0,
    this.frame = 2,
    this.bubbleLayout = false,
  });

  /// The same look with a different corner radius — for small elements
  /// (chips, checkboxes) that want tighter or fully pill-shaped corners.
  QvPixelStyle withRadius(int radius) => QvPixelStyle(
        id: id,
        displayName: displayName,
        px: px,
        radius: radius,
        outline: outline,
        highlight: highlight,
        lip: lip,
        shadow: shadow,
        frame: frame,
        bubbleLayout: bubbleLayout,
      );

  /// The same look with no lip or drop shadow — for large backing panels
  /// (a bottom sheet) that shouldn't read as a pressable button.
  QvPixelStyle get flattened => QvPixelStyle(
        id: id,
        displayName: displayName,
        px: px,
        radius: radius,
        outline: outline,
        highlight: highlight,
        lip: 0,
        shadow: 0,
        frame: frame,
        bubbleLayout: bubbleLayout,
      );
}

const List<QvPixelStyle> QV_PIXEL_STYLES = [
  QvPixelStyle(
    id: 'soft-bubble',
    displayName: 'Soft Bubble',
    radius: 6,
    outline: QvPixelOutline.tint,
    highlight: QvPixelHighlight.topLine,
    lip: 2,
    shadow: 1,
    bubbleLayout: true,
  ),
];

/// Null (including for an unknown id) means the classic PNG look.
QvPixelStyle? qvPixelStyleById(String? id) {
  for (final style in QV_PIXEL_STYLES) {
    if (style.id == id) return style;
  }
  return null;
}
