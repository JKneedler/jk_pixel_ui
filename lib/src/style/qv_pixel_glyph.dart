import 'package:flutter/widgets.dart';

/// Small pixel-art symbols for code-drawn styles, where a smooth vector
/// icon would clash with the stepped box edges around it.
enum QvPixelGlyphType { plus, close }

/// One of [QvPixelGlyphType], drawn on a 12x12 grid scaled to [size].
class QvPixelGlyph extends StatelessWidget {
  final QvPixelGlyphType type;
  final double size;
  final Color color;

  const QvPixelGlyph({
    super.key,
    required this.type,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child:
          CustomPaint(painter: QvPixelGlyphPainter(type: type, color: color)),
    );
  }
}

class QvPixelGlyphPainter extends CustomPainter {
  final QvPixelGlyphType type;
  final Color color;

  const QvPixelGlyphPainter({required this.type, required this.color});

  static const _grid = 12;

  // Each rect is [left, top, width, height] in grid cells.
  static const _plus = [
    [5, 1, 2, 10],
    [1, 5, 10, 2],
  ];
  static const _close = [
    [2, 1, 2, 1],
    [8, 1, 2, 1],
    [2, 2, 3, 1],
    [7, 2, 3, 1],
    [3, 3, 3, 1],
    [6, 3, 3, 1],
    [4, 4, 4, 1],
    [5, 5, 2, 2],
    [4, 7, 4, 1],
    [3, 8, 3, 1],
    [6, 8, 3, 1],
    [2, 9, 3, 1],
    [7, 9, 3, 1],
    [2, 10, 2, 1],
    [8, 10, 2, 1],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / _grid;
    final ch = size.height / _grid;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final rects = type == QvPixelGlyphType.plus ? _plus : _close;
    for (final r in rects) {
      canvas.drawRect(
          Rect.fromLTWH(r[0] * cw, r[1] * ch, r[2] * cw, r[3] * ch), paint);
    }
  }

  @override
  bool shouldRepaint(QvPixelGlyphPainter old) =>
      old.color != color || old.type != type;
}
