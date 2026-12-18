import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../constants.dart';
import '../jk_asset.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';
import '../style/qv_pixel_style_scope.dart';

class QvMetalCornerBorder extends StatelessWidget {
  final Widget child;
  final double widthFactor;
  final double heightFactor;
  final EdgeInsets padding;
  final Color? color;

  const QvMetalCornerBorder({
    super.key,
    required this.child,
    this.widthFactor = .95,
    this.heightFactor = .95,
    this.padding = const EdgeInsets.all(6),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final theme = context.watch<ThemeCubit>().state.theme;
    final themeId = theme.id;
    final pixelStyle = QvPixelStyleScope.of(context);
    if (pixelStyle != null) {
      // Code-drawn: a primary-coloured ring around the panel stands in
      // for the metal-cornered texture. It occupies the same outer box
      // and keeps the same inner margins, so content lays out as before.
      return LayoutBuilder(
        builder: (context, constraints) {
          final inset = EdgeInsets.symmetric(
            horizontal: constraints.hasBoundedWidth
                ? constraints.maxWidth * (1 - widthFactor) / 2
                : 0,
            vertical: constraints.hasBoundedHeight
                ? constraints.maxHeight * (1 - heightFactor) / 2
                : 0,
          );
          // Bubble: dialogs are plain raised cards, the same as sheets;
          // ringed frames are kept for rarity.
          if (pixelStyle.bubbleLayout) {
            return Padding(
              padding: inset,
              child: QvPixelBox(
                style: pixelStyle,
                colors: theme.surfaceContainerColors,
                padding: padding +
                    EdgeInsets.only(
                        bottom: (pixelStyle.lip + pixelStyle.shadow) *
                            pixelStyle.px),
                child: child,
              ),
            );
          }
          return QvPixelBox(
            style: pixelStyle,
            colors: theme.primaryColors,
            kind: QvPixelBoxKind.frame,
            frameFill: color ?? colorScheme.surface,
            padding: inset + padding,
            child: child,
          );
        },
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: METAL_CORNER_BORDER_MIN_SIZE.width,
        minHeight: METAL_CORNER_BORDER_MIN_SIZE.height,
      ),
      child: Stack(
        children: [
          Center(
            child: FractionallySizedBox(
              widthFactor: widthFactor,
              heightFactor: heightFactor,
              child: Container(
                color: color ?? colorScheme.surface,
                padding: padding,
                child: child,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                foregroundDecoration: BoxDecoration(
                  image: DecorationImage(
                    image: jkAsset(
                        'images/ui/borders/$themeId/border-primary-metal-edge.png'),
                    centerSlice: METAL_CORNER_BORDER_SLICE,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
