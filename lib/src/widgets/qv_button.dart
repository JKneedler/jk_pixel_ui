import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';
import '../constants.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';

enum ButtonColor {
  primary,
  secondary,
  surface,
  surfaceContainer,
  silver,
  common,
  uncommon,
  rare,
  legendary,
  epic,
  fireRed,
  iceBlue,
  arcanePurple;

  // The three tones the button is painted from. The four role colours come
  // from the theme; rarity, silver and skill colours are the same in every
  // theme.
  QvPixelColors colorsFor(AppTheme theme) {
    switch (this) {
      case ButtonColor.primary:
        return theme.primaryColors;
      case ButtonColor.secondary:
        return theme.secondaryColors;
      case ButtonColor.surface:
        return theme.surfaceColors;
      case ButtonColor.surfaceContainer:
        return theme.surfaceContainerColors;
      case ButtonColor.silver:
        return QvPixelColors.silver;
      case ButtonColor.common:
        return QvPixelColors.rarityCommon;
      case ButtonColor.uncommon:
        return QvPixelColors.rarityUncommon;
      case ButtonColor.rare:
        return QvPixelColors.rarityRare;
      case ButtonColor.legendary:
        return QvPixelColors.rarityLegendary;
      case ButtonColor.epic:
        return QvPixelColors.rarityEpic;
      case ButtonColor.fireRed:
        return QvPixelColors.fireRed;
      case ButtonColor.iceBlue:
        return QvPixelColors.iceBlue;
      case ButtonColor.arcanePurple:
        return QvPixelColors.arcanePurple;
    }
  }
}

class QvButton extends StatefulWidget {
  const QvButton({
    super.key,
    this.onTap,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(0),
    this.buttonColor = ButtonColor.primary,
    this.darkened = false,
    required this.child,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsets padding;
  final ButtonColor buttonColor;
  final bool darkened;
  @override
  State<QvButton> createState() => _QvButtonState();
}

class _QvButtonState extends State<QvButton> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed != pressed) {
      setState(() => _isPressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state.theme;
    const pixelStyle = QvPixelStyle.standard;
    final colors = widget.buttonColor.colorsFor(theme);
    // Keeps content centered on the button's face rather than on the
    // face plus its lip and shadow.
    final depth = (pixelStyle.lip + pixelStyle.shadow) * pixelStyle.px;
    return GestureDetector(
      onTap: widget.onTap ?? () {},
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onTapCancel: widget.onTap == null ? null : () => _setPressed(false),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: QvPixelBox(
          style: pixelStyle,
          colors: widget.darkened ? colors.darkened() : colors,
          pressed: _isPressed,
          padding: widget.padding.add(EdgeInsets.only(bottom: depth)),
          child: widget.child,
        ),
      ),
    );
  }
}
