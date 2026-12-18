import 'package:flutter/material.dart';
import 'qv_button.dart';
import 'qv_inset_background.dart';
import 'qv_text_styles.dart';
import '../style/qv_pixel_style_scope.dart';

class QvSegmentedControlItem<T> {
  const QvSegmentedControlItem({
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Color? color;
}

/// A row of equal-width, tappable choices with a QvInsetBackground highlight
/// that slides between them — the same sliding-highlight pattern as the
/// bottom [NavBar], sized to its section instead of the full screen.
class QvSegmentedControl<T> extends StatelessWidget {
  const QvSegmentedControl({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    this.itemSize = 76,
    this.highlightWidthFraction,
    this.insetType = QvInsetBackgroundType.secondary,
  });

  /// Which recessed-panel colour to draw with — override when the default
  /// would disappear against whatever this sits on.
  final QvInsetBackgroundType insetType;

  final List<QvSegmentedControlItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  /// Width/height of each square selection box, and the row's overall
  /// height — shrink this for text-only item lists (no [QvSegmentedControlItem.icon])
  /// so the row doesn't carry empty space sized for an icon it no longer shows.
  final double itemSize;

  /// Widens the sliding highlight box to this fraction of each item's
  /// column width (0-1) instead of the default square sized to [itemSize].
  /// Leave null for the square highlight used elsewhere (Difficulty,
  /// Priority).
  final double? highlightWidthFraction;

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final selectedIndex =
        items.indexWhere((item) => item.value == selectedValue);
    final bubble = QvPixelStyleScope.of(context)?.bubbleLayout ?? false;

    return QvInsetBackground(
      type: insetType,
      width: double.infinity,
      child: SizedBox(
        height: itemSize,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / items.length;
            final boxWidth = highlightWidthFraction != null
                ? itemWidth * highlightWidthFraction!
                : itemSize;
            final boxOffset = (itemWidth - boxWidth) / 2;
            return Stack(
              children: [
                if (selectedIndex >= 0)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    left: itemWidth * selectedIndex + boxOffset,
                    top: 0,
                    width: boxWidth,
                    height: itemSize,
                    child: QvButton(
                      buttonColor: ButtonColor.primary,
                      width: boxWidth,
                      height: itemSize,
                      padding: EdgeInsets.zero,
                      child: const SizedBox.shrink(),
                    ),
                  ),
                Row(
                  children: List.generate(items.length, (i) {
                    final item = items[i];
                    final isSelected = i == selectedIndex;
                    final segmentColor = isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface.withValues(alpha: 0.6);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onChanged(item.value),
                        behavior: HitTestBehavior.translucent,
                        child: Center(
                          child: SizedBox(
                            // As wide as the highlight, so a label only
                            // wraps when it wouldn't fit inside it.
                            width: boxWidth,
                            height: itemSize,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (item.icon != null) ...[
                                    Icon(
                                      item.icon,
                                      size: 24,
                                      color: segmentColor,
                                      // Bubble styles draw icons solid.
                                      fill: (QvPixelStyleScope.of(context)
                                                  ?.bubbleLayout ??
                                              false)
                                          ? 1
                                          : null,
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                  if (bubble)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // A small swatch of the item's own
                                        // colour (a difficulty or priority
                                        // level) when there is no icon.
                                        if (item.color != null &&
                                            item.icon == null) ...[
                                          Container(
                                              width: 6,
                                              height: 6,
                                              color: item.color),
                                          const SizedBox(width: 5),
                                        ],
                                        Flexible(
                                          child: Text(
                                            item.label,
                                            maxLines: 1,
                                            softWrap: false,
                                            overflow: TextOverflow.fade,
                                            style: QvType.small
                                                .copyWith(color: segmentColor),
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Text(
                                      item.label,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      style: QvTextStyles.caption.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: segmentColor),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
