import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../constants.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';

enum QvInsetBackgroundType {
  surface,
  secondary,
  surfaceContainer;

  QvPixelColors colorsFor(AppTheme theme) {
    switch (this) {
      case QvInsetBackgroundType.surface:
        return theme.wellColors;
      case QvInsetBackgroundType.secondary:
        return theme.secondaryColors;
      case QvInsetBackgroundType.surfaceContainer:
        return theme.surfaceContainerColors;
    }
  }
}

class QvInsetBackground extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double? width;
  final double? height;
  final QvInsetBackgroundType type;
  final bool enabled;
  const QvInsetBackground({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    this.width,
    this.height,
    this.type = QvInsetBackgroundType.secondary,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state.theme;
    const pixelStyle = QvPixelStyle.standard;
    final content = Padding(padding: padding, child: child);
    return SizedBox(
      width: width,
      height: height,
      child: enabled
          ? CustomPaint(
              painter: QvPixelBoxPainter(
                style: pixelStyle,
                colors: type.colorsFor(theme),
                kind: QvPixelBoxKind.inset,
              ),
              child: content,
            )
          : content,
    );
  }
}
