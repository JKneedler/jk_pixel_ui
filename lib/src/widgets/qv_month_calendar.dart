import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../style/qv_icon.dart';
import 'qv_button.dart';
import 'qv_inset_background.dart';
import 'qv_text_styles.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatMonthYear(DateTime date) =>
    '${_months[date.month - 1]} ${date.year}';

/// Month calendar grid — fully controlled, no internal state, so each
/// caller owns which month is displayed and which date is selected.
class QvMonthCalendar extends StatelessWidget {
  const QvMonthCalendar({
    super.key,
    required this.displayedMonth,
    required this.onMonthChanged,
    required this.onDateSelected,
    this.selectedDate,
    this.markedDates = const {},
    this.firstDate,
    this.lastDate,
    this.insetType = QvInsetBackgroundType.secondary,
    this.weekOnly = false,
    this.onHeaderTap,
    this.cellAspectRatio = 1,
  });

  /// Shows just the week containing [selectedDate] (or today) instead of
  /// the whole month. The arrows still call [onMonthChanged]; the caller
  /// decides what a step means (typically a week) in this mode.
  final bool weekOnly;

  /// When set, the month label is tappable (used to switch between the
  /// one-week strip and the full month) and shows a chevron.
  final VoidCallback? onHeaderTap;

  /// Width / height of each day cell; above 1 makes the grid shorter.
  final double cellAspectRatio;

  /// Which recessed-panel colour to draw with — override when the default
  /// would disappear against whatever this sits on.
  final QvInsetBackgroundType insetType;

  final DateTime displayedMonth;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? selectedDate;
  final Set<DateTime> markedDates;
  final DateTime? firstDate;
  final DateTime? lastDate;

  static const _weekdayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  // firstDate/lastDate often arrive as DateTime.now() — carrying today's
  // time-of-day rather than midnight — while each day cell below is built
  // at exactly midnight. Comparing those directly would mark today itself
  // as before firstDate (and thus disabled) for the rest of the day, so
  // both bounds are truncated to day-precision before comparing.
  bool _isOutOfRange(DateTime date) {
    if (firstDate != null) {
      final first = DateTime(firstDate!.year, firstDate!.month, firstDate!.day);
      if (date.isBefore(first)) return true;
    }
    if (lastDate != null) {
      final last = DateTime(lastDate!.year, lastDate!.month, lastDate!.day);
      if (date.isAfter(last)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final today = DateTime.now();

    final firstOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday % 7;
    final totalCells = ((leadingBlanks + daysInMonth) / 7).ceil() * 7;
    final anchor = selectedDate ?? today;
    final weekStart = DateTime(anchor.year, anchor.month, anchor.day)
        .subtract(Duration(days: anchor.weekday % 7));
    final List<DateTime?> cells = weekOnly
        ? [
            for (var i = 0; i < 7; i++)
              DateTime(weekStart.year, weekStart.month, weekStart.day + i)
          ]
        : [
            for (var i = 0; i < totalCells; i++)
              (i - leadingBlanks + 1 < 1 || i - leadingBlanks + 1 > daysInMonth)
                  ? null
                  : DateTime(displayedMonth.year, displayedMonth.month,
                      i - leadingBlanks + 1)
          ];
    final arrowSize = 44.0;
    // On a raised card (recessed pieces in the page colour) the
    // arrows take the page colour too, so they don't vanish into the card.
    final arrowColor = insetType == QvInsetBackgroundType.surface
        ? ButtonColor.surface
        : ButtonColor.surfaceContainer;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              QvButton(
                width: arrowSize,
                height: arrowSize,
                buttonColor: arrowColor,
                onTap: () => onMonthChanged(-1),
                child: QvIcon(QvIcons.chevronLeft,
                    color: colorScheme.onSurface, size: 16),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onHeaderTap,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: arrowSize),
                  child: Center(
                    widthFactor: 1,
                    child: QvInsetBackground(
                      type: insetType,
                      padding: EdgeInsets.fromLTRB(
                          16, 4, onHeaderTap != null ? 12 : 16, 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatMonthYear(
                                weekOnly ? anchor : displayedMonth),
                            style: QvType.body
                                .copyWith(color: colorScheme.onSurface),
                          ),
                          if (onHeaderTap != null) ...[
                            const SizedBox(width: 8),
                            QvIcon(
                              weekOnly
                                  ? QvIcons.chevronDown
                                  : QvIcons.chevronUp,
                              color:
                                  colorScheme.onSurface.withValues(alpha: 0.6),
                              size: 12,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              QvButton(
                width: arrowSize,
                height: arrowSize,
                buttonColor: arrowColor,
                onTap: () => onMonthChanged(1),
                child: QvIcon(QvIcons.chevronRight,
                    color: colorScheme.onSurface, size: 16),
              ),
            ],
          ),
        ),
        Row(
          children: _weekdayLabels
              .map((label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: QvType.small.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: cellAspectRatio,
          ),
          itemCount: cells.length,
          itemBuilder: (context, index) {
            final date = cells[index];
            if (date == null) return const SizedBox.shrink();
            final dayNum = date.day;
            final isSelected = selectedDate != null &&
                date.year == selectedDate!.year &&
                date.month == selectedDate!.month &&
                date.day == selectedDate!.day;
            final isToday = date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;
            final hasMark = markedDates.contains(date);
            final isDisabled = _isOutOfRange(date);

            final dayContent = Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$dayNum',
                  style: QvType.small.copyWith(
                    color: isDisabled
                        ? colorScheme.onSurface.withValues(alpha: 0.25)
                        : isSelected
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                SizedBox(
                  height: 5,
                  child: hasMark
                      ? Icon(
                          Symbols.circle,
                          size: 5,
                          fill: 1,
                          color: isSelected
                              ? colorScheme.onPrimary
                              : colorScheme.primary,
                        )
                      : null,
                ),
              ],
            );

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isDisabled ? null : () => onDateSelected(date),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: isSelected
                    ? QvButton(
                        padding: EdgeInsets.zero,
                        // Nudged down so the number stays on the
                        // same line as its neighbours despite the lip.
                        child: Center(
                          child: Transform.translate(
                            offset: const Offset(0, 2),
                            child: dayContent,
                          ),
                        ),
                      )
                    : isToday
                        ? QvInsetBackground(
                            type: insetType,
                            padding: EdgeInsets.zero,
                            child: Center(child: dayContent),
                          )
                        : Center(child: dayContent),
              ),
            );
          },
        ),
      ],
    );
  }
}
