import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../constants.dart';
import '../jk_asset.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';
import '../style/qv_pixel_style_scope.dart';
import 'qv_inset_background.dart';

// Which resource's baked-color bar asset to use — an open, const-
// constructible class (not a closed enum) so a consuming app can register
// its own resource/color without forking this widget; images/ui/bars/
// ships health/mana/exp/fire/ice out of the box (each has its own
// pre-colored PNG per QvBarSize, generated from the same template via
// retheme_color.py). A new resource just needs its own
// <prefix>-bar-<size>.png pair bundled by the consuming app under the same
// images/ui/bars/ path — see jkAsset's doc comment for why that only
// works if the app also declares that asset path itself, since a bare
// resource with a new prefix isn't one jk_pixel_ui bundles.
class QvBarResource {
  final String assetPrefix;
  // The fill's colors for code-drawn styles (QvPixelStyleScope); a
  // resource without them falls back to the theme's primary there.
  final QvPixelColors? colors;
  const QvBarResource({required this.assetPrefix, this.colors});

  static const health = QvBarResource(
      assetPrefix: 'health',
      colors: QvPixelColors(
          main: Color(0xffff4646),
          light: Color(0xffffaeae),
          dark: Color(0xffff0404)));
  static const mana = QvBarResource(
      assetPrefix: 'mana',
      colors: QvPixelColors(
          main: Color(0xff4679ff),
          light: Color(0xffaec4ff),
          dark: Color(0xff0449ff)));
  static const exp = QvBarResource(
      assetPrefix: 'exp',
      colors: QvPixelColors(
          main: Color(0xffffd966),
          light: Color(0xfffff3ce),
          dark: Color(0xffffc924)));
  static const fire = QvBarResource(
      assetPrefix: 'fire',
      colors: QvPixelColors(
          main: Color(0xffff6b3d),
          light: Color(0xffffbaa5),
          dark: Color(0xfffa3b00)));
  static const ice = QvBarResource(
      assetPrefix: 'ice',
      colors: QvPixelColors(
          main: Color(0xff3da9ff),
          light: Color(0xffa5d7ff),
          dark: Color(0xff008bfa)));
}

// Fraction-fill resource bar: a bordered 9-slice bar image (QvBarResource +
// QvBarSize pick the color/geometry) stacked over an inset background of the
// same size variant, with fully custom overlay content. The bar image's own
// border only wraps the filled portion (FractionallySizedBox), so the
// unfilled remainder just shows the inset background underneath, with no
// fill-bar border of its own.
class QvBar extends StatelessWidget {
  const QvBar({
    super.key,
    required this.currentValue,
    required this.maxValue,
    required this.child,
    this.resource = QvBarResource.health,
    this.size = QvBarSize.small,
    this.insetBackgroundType = QvInsetBackgroundType.surface,
    this.height = 30,
    this.width,
  });

  final int currentValue;
  final int maxValue;
  // Overlay content — fully caller-controlled (text, icon, whatever else).
  final Widget child;
  final QvBarResource resource;
  final QvBarSize size;
  final QvInsetBackgroundType insetBackgroundType;
  final double height;
  final double? width;

  static const _padding = EdgeInsets.all(0);

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state.theme;
    final themeId = theme.id;
    final fraction =
        maxValue > 0 ? (currentValue / maxValue).clamp(0.0, 1.0) : 0.0;
    final pixelStyle = QvPixelStyleScope.of(context);
    if (pixelStyle != null) {
      // Narrow enough and the fill's two rounded ends would meet; keep a
      // nonzero fill at least as wide as both ends.
      final corner = QvPixelBoxPainter.cornerInsets(pixelStyle.radius);
      final minFillWidth =
          ((corner.isEmpty ? 0 : corner.first) * 2 + 2) * pixelStyle.px;
      return SizedBox(
        height: height,
        width: width,
        child: CustomPaint(
          painter: QvPixelBoxPainter(
            style: pixelStyle,
            colors: insetBackgroundType.colorsFor(theme),
            kind: QvPixelBoxKind.inset,
          ),
          child: Stack(
            children: [
              LayoutBuilder(builder: (context, constraints) {
                final rawWidth = constraints.maxWidth * fraction;
                final fillWidth = fraction <= 0
                    ? 0.0
                    : math.min(constraints.maxWidth,
                        math.max(rawWidth, minFillWidth));
                return SizedBox(
                  width: fillWidth,
                  height: double.infinity,
                  child: CustomPaint(
                    painter: QvPixelBoxPainter(
                      style: pixelStyle,
                      colors: resource.colors ?? theme.primaryColors,
                      compact: true,
                    ),
                  ),
                );
              }),
              Center(child: child),
            ],
          ),
        ),
      );
    }
    final barAssetPath =
        'images/ui/bars/${resource.assetPrefix}-bar-${size.assetSuffix}.png';
    final backgroundAssetPath =
        'images/ui/backgrounds/$themeId/background-${insetBackgroundType.name}-${size.assetSuffix}.png';
    // Below size.minSize, the slice's fixed corners overlap and paintImage
    // throws — enforced here (padding included) so no caller can pass a
    // height that crashes, or shrinks either the bar or background image
    // below its own corners into a borderless flat box.
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: size.minSize.width + _padding.horizontal,
        minHeight: size.minSize.height + _padding.vertical,
      ),
      child: Container(
        height: height,
        width: width,
        padding: _padding,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: jkAsset(backgroundAssetPath),
            centerSlice: size.slice,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          ),
        ),
        child: Stack(
          children: [
            // A plain FractionallySizedBox(widthFactor: fraction) can paint
            // this fill narrower than size.minSize once currentValue/
            // maxValue is a small enough ratio (e.g. a character down at
            // 7/160 HP) — the same "corners overlap and paintImage throws"
            // failure the outer ConstrainedBox above already guards the
            // whole bar against, just hitting the inner fill instead. Floor
            // a nonzero fraction's rendered width at the safe minimum
            // rather than crash every frame; a genuinely empty bar
            // (fraction == 0) stays at 0 width instead of showing a
            // phantom sliver of fill.
            LayoutBuilder(builder: (context, constraints) {
              final rawWidth = constraints.maxWidth * fraction;
              final fillWidth =
                  fraction <= 0 ? 0.0 : math.max(rawWidth, size.minSize.width);
              return Container(
                width: fillWidth,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: jkAsset(barAssetPath),
                    centerSlice: size.slice,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              );
            }),
            Center(child: child),
          ],
        ),
      ),
    );
  }
}
