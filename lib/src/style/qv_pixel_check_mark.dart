import 'package:flutter/widgets.dart';

/// A chunky pixel-art tick, drawn on a 12x12 grid scaled to [size].
class QvPixelCheckMark extends StatelessWidget {
  final double size;
  final Color color;

  const QvPixelCheckMark({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: QvPixelCheckMarkPainter(color: color)),
    );
  }
}

class QvPixelCheckMarkPainter extends CustomPainter {
  final Color color;

  const QvPixelCheckMarkPainter({required this.color});

  static const _grid = 12;
  // Top-left cell of each 1-wide, 3-tall piece of the tick.
  static const _cells = [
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
    for (final cell in _cells) {
      canvas.drawRect(
          Rect.fromLTWH(cell[0] * cw, cell[1] * ch, cw, 3 * ch), paint);
    }
  }

  @override
  bool shouldRepaint(QvPixelCheckMarkPainter old) => old.color != color;
}
