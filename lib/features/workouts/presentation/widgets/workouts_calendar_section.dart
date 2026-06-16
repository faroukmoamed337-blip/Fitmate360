import 'dart:ui';
import 'package:flutter/material.dart';
import '../../domain/entities/workout_dashboard_entities.dart';
import '../../../../core/localization/app_localizations.dart';

class WorkoutsCalendarSection extends StatefulWidget {
  final List<CalendarDayEntity> calendarDays;
  final void Function(String month)? onMonthChanged;

  const WorkoutsCalendarSection({
    super.key,
    required this.calendarDays,
    this.onMonthChanged,
  });

  @override
  State<WorkoutsCalendarSection> createState() =>
      _WorkoutsCalendarSectionState();
}

class _WorkoutsCalendarSectionState extends State<WorkoutsCalendarSection> {
  static const _cyan = Color(0xFF1BC7F2);

  late DateTime _focusedMonth;
  int _selectedDayIndex = -1;

  @override
  void initState() {
    super.initState();
    _focusedMonth = DateTime.now();
    _selectToday();
  }

  @override
  void didUpdateWidget(WorkoutsCalendarSection old) {
    super.didUpdateWidget(old);
    if (old.calendarDays != widget.calendarDays) _selectToday();
  }

  void _selectToday() {
    final todayStr = _toDateString(DateTime.now());
    final idx = widget.calendarDays.indexWhere((d) => d?.date == todayStr);
    setState(() => _selectedDayIndex = idx);
  }

  String _toDateString(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _monthLabel(DateTime dt) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${context.tr(months[dt.month - 1])} ${dt.year}';
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
      _selectedDayIndex = -1;
    });
    final monthStr =
        '${_focusedMonth.year}-${_focusedMonth.month.toString().padLeft(2, '0')}';
    widget.onMonthChanged?.call(monthStr);
  }

  @override
  Widget build(BuildContext context) {
    final hasDays = widget.calendarDays.isNotEmpty;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF021426) : theme.colorScheme.surface;
    final borderColor = isDark ? _cyan : theme.colorScheme.outline.withValues(alpha: 0.25);
    final gradientColors = isDark
        ? [
            const Color(0xFF063354).withValues(alpha: 0.85),
            const Color(0xFF010E1A).withValues(alpha: 0.95),
          ]
        : [
            theme.colorScheme.surface,
            theme.colorScheme.surface,
          ];
    final shadowColor = isDark ? _cyan.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.04);
    final textColor = isDark ? Colors.white : theme.colorScheme.onSurface;
    final subtitleColor = isDark ? Colors.white54 : theme.colorScheme.onSurfaceVariant;

    return Column(
      children: [
        Row(
          children: [
            Text(
              context.tr("Calendar"),
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 18,
              sigmaY: 18,
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor, width: 1.2),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.topRight,
                  colors: gradientColors,
                ),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month selector
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _changeMonth(-1),
                        child: Icon(Icons.chevron_left,
                            color: subtitleColor, size: 20),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _monthLabel(_focusedMonth),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_down_rounded,
                          color: isDark ? _cyan : theme.colorScheme.primary, size: 20),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _changeMonth(1),
                        child: Icon(Icons.chevron_right,
                            color: subtitleColor, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (hasDays)
                    _buildDynamicCalendar()
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          context.tr("No calendar data available."),
                          style: TextStyle(color: subtitleColor, fontSize: 14),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicCalendar() {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.white54 : theme.colorScheme.onSurfaceVariant;

    // Show up to 7 days from the API response
    final displayDays = widget.calendarDays.take(7).toList();

    return Column(
      children: [
        // Day name header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: displayDays.map((d) {
            final dt = d?.date != null ? DateTime.tryParse(d!.date) : null;
            final dayName = dt != null ? context.tr(dayNames[(dt.weekday - 1) % 7]) : '';
            return Expanded(
              child: Center(
                child: Text(
                  dayName,
                  style: TextStyle(
                      color: subtitleColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        // Date row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(displayDays.length, (i) {
            final day = displayDays[i];
            final dt = day?.date != null ? DateTime.tryParse(day!.date) : null;
            final dayNum = dt?.day.toString() ?? '?';
            final isSelected = i == _selectedDayIndex;
            final isCompleted = day?.isCompleted ?? false;

            final activeColor = isDark ? _cyan : theme.colorScheme.primary;

            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedDayIndex = i),
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor
                          : isCompleted
                              ? activeColor.withValues(alpha: 0.15)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        dayNum,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : isCompleted
                                  ? activeColor
                                  : isDark
                                      ? Colors.white70
                                      : theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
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
  }
}
