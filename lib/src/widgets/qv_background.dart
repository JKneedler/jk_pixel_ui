import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';

enum QvBackgroundType { surfaceContainerNoBottom, surfaceNoBottom }

/// A large backing panel (a sheet, the quest panel): a capped top edge with
/// the rest a flat fill running off the bottom, so it reads as joined to
/// whatever is below it.
class QvBackground extends StatelessWidget {
  const QvBackground({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(0),
    this.width,
    this.height,
    this.type = QvBackgroundType.surfaceContainerNoBottom,
  });

  final Widget child;
  final EdgeInsets padding;
  final double? width;
  final double? height;
  final QvBackgroundType type;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state.theme;
    const pixelStyle = QvPixelStyle.standard;
    return CustomPaint(
      painter: _OpenBottomBoxPainter(
        box: QvPixelBoxPainter(
          style: pixelStyle.flattened,
          colors: type == QvBackgroundType.surfaceContainerNoBottom
              ? theme.surfaceContainerColors
              : theme.surfaceColors,
        ),
      ),
      child: Container(
        width: width,
        height: height,
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Paints a pixel box whose bottom cap runs off the widget's own edge,
/// leaving that side as a straight continuation of the fill.
class _OpenBottomBoxPainter extends CustomPainter {
  final QvPixelBoxPainter box;

  const _OpenBottomBoxPainter({required this.box});

  @override
  void paint(Canvas canvas, Size size) {
    // Far enough to push the cap's corners and edge lines out of view.
    final overhang = (box.style.radius + 4) * box.style.px;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    box.paint(canvas, Size(size.width, size.height + overhang));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OpenBottomBoxPainter old) => old.box.shouldRepaint(box);
}
