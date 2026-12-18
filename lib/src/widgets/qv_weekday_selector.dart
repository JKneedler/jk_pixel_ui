import 'package:flutter/material.dart';
import 'qv_button.dart';
import 'qv_text_styles.dart';
import '../style/qv_pixel_style_scope.dart';

/// A row of 7 independently-toggleable weekday buttons, for picking any
/// combination of days a weekly habit repeats on. Fully controlled — no
/// internal state — matching QvMonthCalendar/QvSegmentedControl. Labels
/// are Sunday-first single letters (S M T W T F S), matching
/// QvMonthCalendar's own weekday header row, but the values reported via
/// [onToggled] are Dart's own DateTime.weekday numbering (1=Mon..7=Sun) so
/// no translation layer is needed anywhere they're compared against a
/// DateTime's weekday.
class QvWeekdaySelector extends StatelessWidget {
  const QvWeekdaySelector({
    super.key,
    required this.selectedWeekdays,
    required this.onToggled,
  });

  final Set<int> selectedWeekdays;
  final ValueChanged<int> onToggled;

  static const _displayOrder = [7, 1, 2, 3, 4, 5, 6]; // Sun..Sat
  static const _labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bubble = QvPixelStyleScope.of(context)?.bubbleLayout ?? false;

    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Builder(builder: (context) {
              final weekday = _displayOrder[i];
              final isSelected = selectedWeekdays.contains(weekday);
              return QvButton(
                height: bubble ? 44 : 40,
                buttonColor: isSelected
                    ? ButtonColor.primary
                    : ButtonColor.surfaceContainer,
                onTap: () => onToggled(weekday),
                child: Center(
                  child: Text(
                    _labels[i],
                    style: (bubble ? QvType.body : QvTextStyles.body).copyWith(
                      fontWeight: bubble ? null : FontWeight.bold,
                      color: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}
