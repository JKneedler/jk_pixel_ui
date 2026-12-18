import 'package:flutter/widgets.dart';
import 'qv_pixel_style.dart';

/// Makes a code-drawn [QvPixelStyle] the look for every jk_pixel_ui widget
/// below it. With no scope above (or a null style) widgets keep rendering
/// the classic 9-slice PNG textures.
class QvPixelStyleScope extends InheritedWidget {
  final QvPixelStyle? style;

  const QvPixelStyleScope({super.key, required this.style, required super.child});

  static QvPixelStyle? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<QvPixelStyleScope>()
      ?.style;

  @override
  bool updateShouldNotify(QvPixelStyleScope oldWidget) =>
      oldWidget.style != style;
}
