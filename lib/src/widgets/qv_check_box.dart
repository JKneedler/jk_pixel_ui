import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../style/qv_icon.dart';
import '../style/qv_pixel_box_painter.dart';
import '../style/qv_pixel_style.dart';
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
    const pixelStyle = QvPixelStyle.standard;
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
        child: isChecked
            ? Center(
                child: QvIcon(QvIcons.tick,
                    size: width * 5 / 6, color: theme.surfaceMain))
            : null,
      ),
    );
  }
}
