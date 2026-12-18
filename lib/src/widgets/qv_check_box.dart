import 'package:flutter/material.dart';
import '../jk_asset.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_check_mark.dart';
import '../style/qv_pixel_style.dart';
import '../style/qv_pixel_style_scope.dart';
import '../theme/theme_cubit.dart';

class QvCheckBox extends StatelessWidget {
  final double width;
  final double height;
  final bool isChecked;

  const QvCheckBox(
      {super.key,
      required this.width,
      required this.height,
      required this.isChecked});

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final color = isChecked
        ? colorScheme.onSurface.withValues(alpha: 0.5)
        : colorScheme.onSurface;

    final pixelStyle = QvPixelStyleScope.of(context);
    if (pixelStyle != null && pixelStyle.bubbleLayout) {
      // Filled rather than outlined: an empty well when unchecked, a
      // primary-colored bubble with a tick when checked.
      final theme = context.watch<ThemeCubit>().state.theme;
      return SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: QvPixelBoxPainter(
            style: pixelStyle.withRadius(4),
            colors: isChecked
                ? theme.primaryColors.darkened(0.25)
                : theme.surfaceColors,
            kind: isChecked ? QvPixelBoxKind.raised : QvPixelBoxKind.inset,
            compact: true,
          ),
          foregroundPainter: isChecked
              ? QvPixelCheckMarkPainter(color: theme.surfaceMain)
              : null,
        ),
      );
    }
    if (pixelStyle != null) {
      return SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _PixelCheckBoxPainter(color: color, isChecked: isChecked),
        ),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: Image(
        color: color,
        filterQuality: FilterQuality.none,
        image: isChecked
            ? jkAsset('images/ui/checkbox-checked.png')
            : jkAsset('images/ui/checkbox-unchecked.png'),
        fit: BoxFit.fill,
      ),
    );
  }
}

// A rounded pixel box with an optional tick, drawn on a 12x12 grid scaled
// to whatever size the checkbox is given.
class _PixelCheckBoxPainter extends CustomPainter {
  final Color color;
  final bool isChecked;

  const _PixelCheckBoxPainter({required this.color, required this.isChecked});

  static const _grid = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / _grid;
    final ch = size.height / _grid;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    void cells(int x, int y, int w, int h) => canvas.drawRect(
        Rect.fromLTWH(x * cw, y * ch, w * cw, h * ch), paint);

    // Ring with the corner cells left out.
    cells(2, 0, 8, 1);
    cells(2, 11, 8, 1);
    cells(0, 2, 1, 8);
    cells(11, 2, 1, 8);
    cells(1, 1, 1, 1);
    cells(10, 1, 1, 1);
    cells(1, 10, 1, 1);
    cells(10, 10, 1, 1);

    if (isChecked) {
      QvPixelCheckMarkPainter(color: color).paint(canvas, size);
    }
  }

  @override
  bool shouldRepaint(_PixelCheckBoxPainter old) =>
      old.color != color || old.isChecked != isChecked;
}
