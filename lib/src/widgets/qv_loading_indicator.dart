import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../style/qv_pixel_style.dart';
import '../theme/theme_cubit.dart';

/// The kit's loading indicator: three pixel blocks in a row that hop up one
/// after another, then rest a beat. It steps between frames instead of
/// tweening, so it moves like pixel art.
///
/// Each block is 4×4 art pixels with a 1-pixel lip in the darker tone, like
/// a raised button, and hops 2 art pixels. Colours default to the theme's
/// primary tones; sizes are in art pixels, drawn at [px] points each.
class QvLoadingIndicator extends StatefulWidget {
  const QvLoadingIndicator({
    super.key,
    this.colors,
    this.px = 2,
    this.frame = const Duration(milliseconds: 120),
  });

  /// Main (face) and Dark Accent (lip); the theme's primary when null.
  final QvPixelColors? colors;

  /// Points per art pixel.
  final double px;

  /// How long each frame shows. A cycle is four frames: each block up in
  /// turn, then all three down.
  final Duration frame;

  static const int blockSize = 4;
  static const int lip = 1;
  static const int hop = 2;
  static const int gap = 3;
  static const int frames = 4;

  /// The indicator's size in art pixels.
  static const int artWidth = blockSize * 3 + gap * 2;
  static const int artHeight = hop + blockSize + lip;

  /// The raised block in [frame] of a cycle, or null for the resting frame.
  static int? raisedBlock(int frame) {
    final f = frame % frames;
    return f < 3 ? f : null;
  }

  @override
  State<QvLoadingIndicator> createState() => _QvLoadingIndicatorState();
}

class _QvLoadingIndicatorState extends State<QvLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.frame * QvLoadingIndicator.frames,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        widget.colors ?? context.watch<ThemeCubit>().state.theme.primaryColors;
    return Semantics(
      label: 'Loading',
      child: SizedBox(
        width: QvLoadingIndicator.artWidth * widget.px,
        height: QvLoadingIndicator.artHeight * widget.px,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final frame =
                (_controller.value * QvLoadingIndicator.frames).floor();
            return CustomPaint(
              painter: _BlocksPainter(
                raised: QvLoadingIndicator.raisedBlock(frame),
                colors: colors,
                px: widget.px,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BlocksPainter extends CustomPainter {
  final int? raised;
  final QvPixelColors colors;
  final double px;

  _BlocksPainter(
      {required this.raised, required this.colors, required this.px});

  @override
  void paint(Canvas canvas, Size size) {
    const block = QvLoadingIndicator.blockSize;
    final face = Paint()..color = colors.main;
    final lip = Paint()..color = colors.dark;
    for (int i = 0; i < 3; i++) {
      final left = i * (block + QvLoadingIndicator.gap);
      final top = i == raised ? 0 : QvLoadingIndicator.hop;
      canvas.drawRect(
          Rect.fromLTWH(left * px, top * px, block * px, block * px), face);
      canvas.drawRect(
          Rect.fromLTWH(left * px, (top + block) * px, block * px,
              QvLoadingIndicator.lip * px),
          lip);
    }
  }

  @override
  bool shouldRepaint(_BlocksPainter old) =>
      old.raised != raised || old.colors != colors || old.px != px;
}
