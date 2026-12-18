import 'package:flutter/material.dart';
import 'qv_pixel_style.dart';

/// Makes a code-drawn [QvPixelStyle] the look for every jk_pixel_ui widget
/// below it. With no scope above (or a null style) widgets keep rendering
/// the classic 9-slice PNG textures.
///
/// An [InheritedTheme], so it travels with the ambient Theme into new
/// routes: a dialog or bottom sheet opened from a context inside the scope
/// (showDialog / showModalBottomSheet capture themes) is drawn in the same
/// style without wrapping it again.
class QvPixelStyleScope extends InheritedTheme {
  final QvPixelStyle? style;

  const QvPixelStyleScope(
      {super.key, required this.style, required super.child});

  static QvPixelStyle? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<QvPixelStyleScope>()?.style;

  /// Reads the style without subscribing to it — for one-off decisions
  /// made in a callback (which way to open a dialog), not during build.
  static QvPixelStyle? peek(BuildContext context) =>
      context.getInheritedWidgetOfExactType<QvPixelStyleScope>()?.style;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      QvPixelStyleScope(style: style, child: child);

  @override
  bool updateShouldNotify(QvPixelStyleScope oldWidget) =>
      oldWidget.style != style;
}
