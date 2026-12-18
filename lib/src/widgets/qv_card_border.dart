import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';

enum QvCardBorderType {
  rarity,
  primary,
  surface,
  surfaceContainer,
}

class QvCardBorder extends StatelessWidget {
  final QvCardBorderType type;
  // Only consulted when type == QvCardBorderType.rarity — the caller
  // supplies the colours, since this library has no concept of "rarity"
  // itself.
  final QvPixelColors? rarityColors;
  final double width;
  final double height;
  final Widget child;
  final Color bgColor;
  final EdgeInsets padding;

  const QvCardBorder(
      {super.key,
      this.type = QvCardBorderType.rarity,
      this.rarityColors,
      required this.child,
      this.width = 0,
      this.height = 0,
      this.bgColor = Colors.transparent,
      this.padding = const EdgeInsets.all(12)});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state.theme;
    const pixelStyle = QvPixelStyle.standard;
    final QvPixelColors colors;
    switch (type) {
      case QvCardBorderType.rarity:
        colors = rarityColors ?? QvPixelColors.silver;
        break;
      case QvCardBorderType.primary:
        colors = theme.primaryColors;
        break;
      case QvCardBorderType.surface:
        colors = theme.surfaceColors;
        break;
      case QvCardBorderType.surfaceContainer:
        colors = theme.surfaceContainerColors;
        break;
    }
    return SizedBox(
      height: height > 0 ? height : null,
      width: width > 0 ? width : null,
      child: QvPixelBox(
        style: pixelStyle,
        colors: colors,
        kind: QvPixelBoxKind.frame,
        frameFill: bgColor,
        padding: padding,
        child: child,
      ),
    );
  }
}
