import 'package:flutter/material.dart';
import 'qv_button.dart';
import 'qv_text_styles.dart';
import '../style/qv_pixel_style_scope.dart';

// Shows a transient "<prefix> N <label>" pill about a third of the way down
// the screen — e.g. an app might call this as showAmountToast(context,
// amount: 5, label: 'AP') for a resource gain, or with prefix: '-' and a
// different buttonColor for a loss/damage indicator. Fire-and-forget:
// inserts its own OverlayEntry and removes itself once its animation
// finishes, so callers don't need to hold a reference. Originally two
// near-identical widgets (an "AP gained" toast and a "damage taken" toast)
// that only differed in label text and color — merged into one generic
// shape once this moved out of an app that only ever needed those two.
void showAmountToast(
  BuildContext context, {
  required int amount,
  required String label,
  String prefix = '+',
  ButtonColor buttonColor = ButtonColor.primary,
  Color? textColor,
  // Extra distance (logical px) above the default resting spot
  // (screenHeight/5 from the bottom) — lets a caller showing more than one
  // toast at a time (e.g. a rarer event alongside a routine one) pin the
  // more important toast higher so it stays visible instead of the two
  // landing on top of each other.
  double bottomOffset = 0,
}) {
  final overlay = Overlay.of(context);
  // The overlay sits above whatever theme, font and pixel style the caller
  // is drawn in; carry those across so the toast matches it.
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => themes.wrap(_AmountToast(
      amount: amount,
      label: label,
      prefix: prefix,
      buttonColor: buttonColor,
      textColor: textColor,
      bottomOffset: bottomOffset,
      onDone: () => entry.remove(),
    )),
  );
  overlay.insert(entry);
}

class _AmountToast extends StatefulWidget {
  final int amount;
  final String label;
  final String prefix;
  final ButtonColor buttonColor;
  final Color? textColor;
  final double bottomOffset;
  final VoidCallback onDone;

  const _AmountToast({
    required this.amount,
    required this.label,
    required this.prefix,
    required this.buttonColor,
    required this.textColor,
    required this.bottomOffset,
    required this.onDone,
  });

  @override
  State<_AmountToast> createState() => _AmountToastState();
}

class _AmountToastState extends State<_AmountToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _translateY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    );
    // Fade-in and hold keep their original ~210ms/~840ms pace; fade-out is
    // stretched to ~700ms (was ~350ms) so the sink-and-fade reads as a slow
    // drift rather than a quick disappear.
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 12),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 48),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
    ]).animate(_controller);
    // Holds in place through the fade-in and hold phases, then sinks
    // downward as it fades out — like a game's floating EXP indicator.
    _translateY = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 60),
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 30.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
    ]).animate(_controller);
    _controller.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.of(context).size.height;
    final resolvedTextColor = widget.textColor ?? colorScheme.onPrimary;

    return Positioned(
      bottom: screenHeight / 5 + widget.bottomOffset,
      left: 0,
      right: 0,
      child: IgnorePointer(
        // showAmountToast inserts this straight into the Overlay (see
        // showAmountToast above), not through a Scaffold/MaterialPageRoute
        // the way a normal screen renders — those happen to carry their own
        // Material ancestor, but a raw Overlay entry doesn't get one for
        // free. Without it, every Text below falls back to Flutter's
        // debug-only placeholder TextStyle (bold red, yellow-underlined) —
        // easy to mistake for a text-overflow indicator (similar yellow),
        // but it's really "no Material found", not an overflow.
        child: Material(
          type: MaterialType.transparency,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, _translateY.value),
                child: Opacity(opacity: _opacity.value, child: child),
              ),
              child: QvButton(
                buttonColor: widget.buttonColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Text(
                  '${widget.prefix} ${widget.amount} ${widget.label}',
                  style: ((QvPixelStyleScope.of(context)?.bubbleLayout ?? false)
                          ? QvType.body
                          : QvTextStyles.sectionTitle).copyWith(
                    color: resolvedTextColor,
                    // Without an explicit line-height multiplier, Text
                    // falls back to the font's own natural ascent+descent —
                    // which varies by platform/OS version, so padding tuned
                    // against one rendering can end up a few px short on
                    // another, clipping the bottom. A fixed multiplier
                    // makes the text block's height deterministic instead.
                    height: 1.3,
                  ),
                  // The button sizes its Container tightly to this Text's
                  // own height with no headroom to spare — the platform's
                  // text scale setting (Dynamic Type/accessibility) can
                  // otherwise inflate the rendered glyph height past what
                  // that padding budgeted for, clipping a sliver off the
                  // bottom. A transient toast reads fine at a fixed size,
                  // so it opts out of scaling rather than needing the
                  // container to guess at headroom for every possible
                  // scale factor.
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
