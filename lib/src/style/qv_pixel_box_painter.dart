import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'qv_pixel_style.dart';

enum QvPixelBoxKind {
  /// Buttons, cards, bar fills: sits above the page.
  raised,

  /// Recessed panels and bar tracks.
  inset,

  /// A ring around content (QvCardBorder).
  frame,
}

/// Draws one pixel-art box on an art-pixel grid, with no anti-aliasing.
/// Everything is measured inward from the box's own edges, so any size
/// works: there is no minimum size and nothing to 9-slice.
class QvPixelBoxPainter extends CustomPainter {
  final QvPixelStyle style;
  final QvPixelColors colors;
  final QvPixelBoxKind kind;
  final bool pressed;

  /// Drops the shadow and caps the lip at one row — for small fills such
  /// as the filled part of a bar.
  final bool compact;

  /// Fill behind a frame's content; transparent leaves it open.
  final Color frameFill;

  const QvPixelBoxPainter({
    required this.style,
    required this.colors,
    this.kind = QvPixelBoxKind.raised,
    this.pressed = false,
    this.compact = false,
    this.frameFill = Colors.transparent,
  });

  /// Rows of a stepped quarter circle: how far each of the top rows is
  /// pulled in from the side, outermost row first.
  static List<int> cornerInsets(int radius) {
    final insets = <int>[];
    for (var i = 0; i < radius; i++) {
      final y = radius - i - 0.5;
      final inset = (radius - math.sqrt(radius * radius - y * y)).round();
      if (inset <= 0) break;
      insets.add(inset);
    }
    return insets;
  }

  /// The corner rows of the same shape shrunk by one art pixel on every
  /// side (a 4-neighbour erosion), relative to the shrunk box.
  static List<int> _erode(List<int> t) {
    int at(int i) => i < t.length ? t[i] : 0;
    final out = <int>[];
    for (var j = 0; j < t.length; j++) {
      final inset = math.max(at(j + 1), at(j) - 1);
      if (inset <= 0) break;
      out.add(inset);
    }
    return out;
  }

  /// The style's corner rows, with the radius reduced for boxes too small
  /// to hold it — a thin bar gets a neat pill end instead of a point.
  List<int> _cornersFor(Size size) {
    final cells = (math.min(size.width, size.height) / style.px / 2).floor();
    return cornerInsets(math.min(style.radius, cells));
  }

  static List<int> _erodeBy(List<int> t, int times) {
    var out = t;
    for (var i = 0; i < times; i++) {
      out = _erode(out);
    }
    return out;
  }

  /// The box [depth] art pixels in from each edge of [size], with stepped
  /// corners [insets]. Empty when the box is too small to hold it.
  Path _shape(Size size, List<int> insets, int depth) {
    final px = style.px;
    final path = Path();
    final left = depth * px;
    final top = depth * px;
    final right = size.width - depth * px;
    final bottom = size.height - depth * px;
    if (right <= left || bottom <= top) return path;

    final rows = math.min(insets.length, ((bottom - top) / px / 2).floor());
    for (var j = 0; j < rows; j++) {
      final l = left + insets[j] * px;
      final r = right - insets[j] * px;
      if (r <= l) continue;
      path.addRect(Rect.fromLTRB(l, top + j * px, r, top + (j + 1) * px));
      path.addRect(
          Rect.fromLTRB(l, bottom - (j + 1) * px, r, bottom - j * px));
    }
    final midTop = top + rows * px;
    final midBottom = bottom - rows * px;
    if (midBottom > midTop) {
      path.addRect(Rect.fromLTRB(left, midTop, right, midBottom));
    }
    return path;
  }

  /// The strip of [shape] exposed when a copy of it is slid by [offset] —
  /// e.g. sliding down by one art pixel leaves the top edge, following the
  /// corner steps.
  Path _edge(Path shape, Offset offset) =>
      Path.combine(PathOperation.difference, shape, shape.shift(offset));

  Paint _fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = false;

  Color get _outlineColor => style.outline == QvPixelOutline.black
      ? Colors.black
      : Color.lerp(colors.dark, Colors.black, 0.55)!;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < style.px || size.height < style.px) return;
    switch (kind) {
      case QvPixelBoxKind.raised:
        _paintRaised(canvas, size);
        break;
      case QvPixelBoxKind.inset:
        _paintInset(canvas, size);
        break;
      case QvPixelBoxKind.frame:
        _paintFrame(canvas, size);
        break;
    }
  }

  void _paintRaised(Canvas canvas, Size size) {
    final px = style.px;
    final shadow = compact ? 0 : style.shadow;
    final fullLip = compact ? math.min(style.lip, 1) : style.lip;
    final lip = pressed ? math.min(fullLip, 1) : fullLip;
    // Pressed: the face sinks into its own lip and shadow.
    final drop = pressed ? (fullLip - lip) + shadow : 0;
    final bodySize = Size(
      size.width,
      size.height - (pressed ? drop : shadow) * px,
    );
    if (bodySize.height < px) return;
    final outer = _cornersFor(bodySize);

    if (!pressed && shadow > 0) {
      canvas.drawPath(
        _shape(bodySize, outer, 0).shift(Offset(0, shadow * px)),
        _fill(Colors.black.withValues(alpha: 0.22)),
      );
    }

    canvas.save();
    canvas.translate(0, drop * px);

    final hasOutline = style.outline != QvPixelOutline.none;
    if (hasOutline) {
      canvas.drawPath(_shape(bodySize, outer, 0), _fill(_outlineColor));
    }
    final body = hasOutline
        ? _shape(bodySize, _erode(outer), 1)
        : _shape(bodySize, outer, 0);
    canvas.drawPath(
      body,
      _fill(pressed ? Color.lerp(colors.main, colors.dark, 0.3)! : colors.main),
    );

    if (lip > 0) {
      canvas.drawPath(_edge(body, Offset(0, -lip * px)), _fill(colors.dark));
    }
    if (pressed) {
      if (style.highlight != QvPixelHighlight.none) {
        canvas.drawPath(_edge(body, Offset(0, px)), _fill(colors.dark));
      }
    } else {
      switch (style.highlight) {
        case QvPixelHighlight.none:
          break;
        case QvPixelHighlight.topLine:
          canvas.drawPath(_edge(body, Offset(0, px)), _fill(colors.light));
          break;
        case QvPixelHighlight.bevel:
          canvas.drawPath(_edge(body, Offset(0, -px)), _fill(colors.dark));
          canvas.drawPath(_edge(body, Offset(-px, 0)), _fill(colors.dark));
          canvas.drawPath(_edge(body, Offset(0, px)), _fill(colors.light));
          canvas.drawPath(_edge(body, Offset(px, 0)), _fill(colors.light));
          break;
      }
    }
    canvas.restore();
  }

  void _paintInset(Canvas canvas, Size size) {
    final px = style.px;
    final outer = _cornersFor(size);
    final hasOutline = style.outline == QvPixelOutline.black;
    if (hasOutline) {
      canvas.drawPath(_shape(size, outer, 0), _fill(_outlineColor));
    }
    final body =
        hasOutline ? _shape(size, _erode(outer), 1) : _shape(size, outer, 0);
    canvas.drawPath(body, _fill(colors.main));
    switch (style.highlight) {
      case QvPixelHighlight.none:
        break;
      case QvPixelHighlight.topLine:
        canvas.drawPath(_edge(body, Offset(0, px)), _fill(colors.dark));
        break;
      case QvPixelHighlight.bevel:
        canvas.drawPath(_edge(body, Offset(0, -px)), _fill(colors.light));
        canvas.drawPath(_edge(body, Offset(-px, 0)), _fill(colors.light));
        canvas.drawPath(_edge(body, Offset(0, px)), _fill(colors.dark));
        canvas.drawPath(_edge(body, Offset(px, 0)), _fill(colors.dark));
        break;
    }
  }

  void _paintFrame(Canvas canvas, Size size) {
    final px = style.px;
    final shadow = style.shadow;
    final bodySize = Size(size.width, size.height - shadow * px);
    if (bodySize.height < px) return;
    final outer = _cornersFor(bodySize);
    final hasOutline = style.outline != QvPixelOutline.none;

    if (shadow > 0) {
      canvas.drawPath(
        _shape(bodySize, outer, 0).shift(Offset(0, shadow * px)),
        _fill(Colors.black.withValues(alpha: 0.22)),
      );
    }

    final ringDepth = hasOutline ? 1 : 0;
    final ringOuter = _shape(bodySize, _erodeBy(outer, ringDepth), ringDepth);
    final holeDepth = ringDepth + style.frame;
    final hole = _shape(bodySize, _erodeBy(outer, holeDepth), holeDepth);
    final contentDepth = holeDepth + (hasOutline ? 1 : 0);
    final content =
        _shape(bodySize, _erodeBy(outer, contentDepth), contentDepth);

    if (frameFill.a > 0) {
      canvas.drawPath(hasOutline ? hole : content, _fill(frameFill));
    }
    if (hasOutline) {
      canvas.drawPath(
        Path.combine(
            PathOperation.difference, _shape(bodySize, outer, 0), ringOuter),
        _fill(_outlineColor),
      );
      canvas.drawPath(
        Path.combine(PathOperation.difference, hole, content),
        _fill(_outlineColor),
      );
    }
    final ring = Path.combine(PathOperation.difference, ringOuter, hole);
    canvas.drawPath(ring, _fill(colors.main));
    if (style.highlight != QvPixelHighlight.none) {
      canvas.drawPath(
        Path.combine(PathOperation.intersect, ring,
            _edge(ringOuter, Offset(0, -px))),
        _fill(colors.dark),
      );
      canvas.drawPath(
        Path.combine(
            PathOperation.intersect, ring, _edge(ringOuter, Offset(0, px))),
        _fill(colors.light),
      );
    }
  }

  @override
  bool shouldRepaint(QvPixelBoxPainter old) =>
      old.style != style ||
      old.colors.main != colors.main ||
      old.colors.light != colors.light ||
      old.colors.dark != colors.dark ||
      old.kind != kind ||
      old.pressed != pressed ||
      old.compact != compact ||
      old.frameFill != frameFill;
}

/// A code-drawn pixel box around [child].
class QvPixelBox extends StatelessWidget {
  final QvPixelStyle style;
  final QvPixelColors colors;
  final QvPixelBoxKind kind;
  final bool pressed;
  final bool compact;
  final Color frameFill;
  final EdgeInsetsGeometry padding;
  final Widget? child;

  const QvPixelBox({
    super.key,
    required this.style,
    required this.colors,
    this.kind = QvPixelBoxKind.raised,
    this.pressed = false,
    this.compact = false,
    this.frameFill = Colors.transparent,
    this.padding = EdgeInsets.zero,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: QvPixelBoxPainter(
        style: style,
        colors: colors,
        kind: kind,
        pressed: pressed,
        compact: compact,
        frameFill: frameFill,
      ),
      child: child == null ? null : Padding(padding: padding, child: child),
    );
  }
}
