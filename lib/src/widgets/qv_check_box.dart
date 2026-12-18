import 'package:flutter/material.dart';
import '../jk_asset.dart';
import '../style/qv_pixel_style_scope.dart';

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

    if (QvPixelStyleScope.of(context) != null) {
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
  // Top-left cell of each 1-wide, 3-tall piece of the tick.
  static const _tick = [
    [2, 5],
    [3, 6],
    [4, 7],
    [5, 6],
    [6, 5],
    [7, 4],
    [8, 3],
    [9, 2],
  ];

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
      for (final cell in _tick) {
        cells(cell[0], cell[1], 1, 3);
      }
    }
  }

  @override
  bool shouldRepaint(_PixelCheckBoxPainter old) =>
      old.color != color || old.isChecked != isChecked;
}
