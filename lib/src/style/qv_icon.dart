import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One pixel icon: a white-on-transparent PNG at its true grid size, which
/// [QvIcon] tints and scales. An app declares its own icons by leaving
/// [package] null.
class QvIconData {
  final String asset;

  /// Width and height of the PNG, in art pixels.
  final int grid;
  final String? package;

  /// How far to move the drawing right and down, in art pixels: 0.5 centres
  /// a shape whose odd width can't sit in the middle of an even [grid].
  final double nudgeX;
  final double nudgeY;

  const QvIconData(this.asset,
      {this.grid = 12, this.package, this.nudgeX = 0, this.nudgeY = 0});

  ImageProvider get image => AssetImage(asset, package: package);
}

/// The basic controls, shipped with this package because its own widgets use
/// them. To change one, replace its PNG in `images/icons/`.
abstract class QvIcons {
  static const _package = 'jk_pixel_ui';

  static const plus = QvIconData('images/icons/plus.png', package: _package);
  static const close = QvIconData('images/icons/close.png',
      package: _package, nudgeX: 0.5, nudgeY: 0.5);
  static const tick = QvIconData('images/icons/tick.png', package: _package);
  static const dots = QvIconData('images/icons/dots.png', package: _package);
  static const chevronLeft =
      QvIconData('images/icons/chevron-left.png', package: _package);
  static const chevronRight =
      QvIconData('images/icons/chevron-right.png', package: _package);
  static const chevronUp =
      QvIconData('images/icons/chevron-up.png', package: _package);
  static const chevronDown =
      QvIconData('images/icons/chevron-down.png', package: _package);
  static const arrowRight =
      QvIconData('images/icons/arrow-right.png', package: _package);
  static const arrowUp =
      QvIconData('images/icons/arrow-up.png', package: _package);
  static const arrowDown =
      QvIconData('images/icons/arrow-down.png', package: _package);
  static const marker =
      QvIconData('images/icons/marker.png', package: _package);

  static const all = [
    plus,
    close,
    tick,
    dots,
    chevronLeft,
    chevronRight,
    chevronUp,
    chevronDown,
    arrowRight,
    arrowUp,
    arrowDown,
    marker,
  ];
}

/// A [QvIconData] in one flat [color], centred in a [size] square.
///
/// Every art pixel covers the same whole number of screen pixels, so the icon
/// stays sharp at any [size]; it draws slightly smaller than [size] when the
/// grid doesn't divide into it evenly.
class QvIcon extends StatelessWidget {
  final QvIconData icon;
  final double size;
  final Color color;

  const QvIcon(this.icon, {super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    // The small allowance keeps rounding error from dropping a whole step.
    final step = math.max(1, (size * ratio / icon.grid + 0.001).floor());
    final drawn = math.min(size, step * icon.grid / ratio);
    // Whole screen pixels, so a nudged icon stays sharp.
    double shift(double nudge) => (nudge * step).roundToDouble() / ratio;
    return SizedBox(
      width: size,
      height: size,
      child: Transform.translate(
        offset: Offset(shift(icon.nudgeX), shift(icon.nudgeY)),
        child: Center(
          child: Image(
            image: icon.image,
            width: drawn,
            height: drawn,
            fit: BoxFit.fill,
            color: color,
            filterQuality: FilterQuality.none,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
