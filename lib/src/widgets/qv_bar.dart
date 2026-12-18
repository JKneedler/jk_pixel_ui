import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';
import 'qv_inset_background.dart';

// Which resource a bar shows, i.e. its fill colours — an open, const-
// constructible class (not a closed enum) so a consuming app can register
// its own without forking this widget.
class QvBarResource {
  final QvPixelColors colors;
  const QvBarResource({required this.colors});

  static const health = QvBarResource(
      colors: QvPixelColors(
          main: Color(0xffff4646),
          light: Color(0xffffaeae),
          dark: Color(0xffff0404)));
  static const mana = QvBarResource(
      colors: QvPixelColors(
          main: Color(0xff4679ff),
          light: Color(0xffaec4ff),
          dark: Color(0xff0449ff)));
  static const exp = QvBarResource(
      colors: QvPixelColors(
          main: Color(0xffffd966),
          light: Color(0xfffff3ce),
          dark: Color(0xffffc924)));
  static const fire = QvBarResource(
      colors: QvPixelColors(
          main: Color(0xffff6b3d),
          light: Color(0xffffbaa5),
          dark: Color(0xfffa3b00)));
  static const ice = QvBarResource(
      colors: QvPixelColors(
          main: Color(0xff3da9ff),
          light: Color(0xffa5d7ff),
          dark: Color(0xff008bfa)));
}

// Fraction-fill resource bar: a fill in the resource's colours over a
// recessed track, with fully custom overlay content.
class QvBar extends StatelessWidget {
  const QvBar({
    super.key,
    required this.currentValue,
    required this.maxValue,
    required this.child,
    this.resource = QvBarResource.health,
    this.radius,
    this.insetBackgroundType = QvInsetBackgroundType.surface,
    this.height = 30,
    this.width,
  });

  final int currentValue;
  final int maxValue;
  // Overlay content — fully caller-controlled (text, icon, whatever else).
  final Widget child;
  final QvBarResource resource;
  final QvInsetBackgroundType insetBackgroundType;
  final double height;
  final double? width;

  /// Corner radius in art pixels, for a bar too slim for the standard one.
  final int? radius;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state.theme;
    final fraction =
        maxValue > 0 ? (currentValue / maxValue).clamp(0.0, 1.0) : 0.0;
    final pixelStyle = QvPixelStyle.standard
        .withRadius(radius ?? QvPixelStyle.standard.radius);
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
                  : math.min(
                      constraints.maxWidth, math.max(rawWidth, minFillWidth));
              return SizedBox(
                width: fillWidth,
                height: double.infinity,
                child: CustomPaint(
                  painter: QvPixelBoxPainter(
                    style: pixelStyle,
                    colors: resource.colors,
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
}
