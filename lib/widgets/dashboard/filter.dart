import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

class GlobalFiltersWidget extends StatelessWidget {
  final String selectedFilter;
  final List<String> filterOptions;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<DateTimeRange> onCustomDateSelected;
  final DateTimeRange? selectedDateRange;

  const GlobalFiltersWidget({
    Key? key,
    required this.selectedFilter,
    required this.filterOptions,
    required this.onFilterChanged,
    required this.onCustomDateSelected,
    this.selectedDateRange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
        builder: (context, sizingInfo) {
          bool isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
          final width = MediaQuery.of(context).size.width;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: width * 0.03),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          // child: Row(
          //   children: [
          //     Expanded(
          //       child: Column(
          //         crossAxisAlignment: CrossAxisAlignment.start,
          //         children: [
          //           Text(
          //             'Global Filters',
          //             style: TextStyle(
          //               fontSize: isTablet ? 8.sp : 13.sp,
          //               fontWeight: FontWeight.w700,
          //               color: const Color(0xFF3F3F3F),
          //             ),
          //           ),
          //           SizedBox(height: 6.h),
          //           Text(
          //             'Selections made here will update all data\nmodules displayed below.',
          //             style: TextStyle(
          //               fontSize: isTablet ? 7.sp : 10.sp,
          //               fontWeight: FontWeight.w400,
          //               color: const Color(0xFF8B8B8B),
          //               height: 1.2,
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //     PopupMenuButton<String>(
          //       onSelected: (value) async {
          //         if (value == 'Custom Date') {
          //           final range = await _showCustomDatePicker(
          //             context,
          //             selectedDateRange,
          //           );
          //           if (range != null) {
          //             onCustomDateSelected(range);
          //           }
          //         } else {
          //           onFilterChanged(value);
          //         }
          //       },
          //       color: Colors.white,
          //       offset: Offset(0, 48.h),
          //       itemBuilder: (context) {
          //         return [
          //           ...filterOptions.map((option) {
          //             return PopupMenuItem<String>(
          //               value: option,
          //               child: Text(option),
          //             );
          //           }).toList(),
          //           const PopupMenuItem<String>(
          //             value: 'Custom Date',
          //             child: Text('Custom Date'),
          //           ),
          //         ];
          //       },
          //       child: Container(
          //         padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          //         decoration: BoxDecoration(
          //           color: const Color(0xFFD5F7D2),
          //           borderRadius: BorderRadius.circular(26),
          //           boxShadow: [
          //             BoxShadow(
          //               color: Colors.black.withOpacity(0.04),
          //               blurRadius: 6,
          //               offset: const Offset(0, 2),
          //             ),
          //           ],
          //         ),
          //         child: Row(
          //           mainAxisSize: MainAxisSize.min,
          //           children: [
          //             Container(
          //               constraints: BoxConstraints(maxWidth: 120.w),
          //               child: Text(
          //                 selectedFilter.length > 5
          //                     ? '${selectedFilter.substring(0, 5)}..'
          //                     : selectedFilter,
          //                 style: TextStyle(
          //                   fontSize: isTablet ? 7.sp : 12.sp,
          //                   fontWeight: FontWeight.w700,
          //                   color: const Color(0xFF3F3F3F),
          //                 ),
          //                 overflow: TextOverflow.ellipsis,
          //                 maxLines: 1,
          //               ),
          //             ),
          //             SizedBox(width: 6.w),
          //             Icon(
          //               Icons.keyboard_arrow_down_rounded,
          //               size: isTablet ? 14.sp : 20.sp,
          //               color: const Color(0xFF3F3F3F),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
        ),
      );
          }
    );
  }

  Future<DateTimeRange?> _showCustomDatePicker(
      BuildContext context,
      DateTimeRange? selectedDateRange,
      ) async {
    DateTime? rangeStart = selectedDateRange?.start != null
        ? DateTime(selectedDateRange!.start.year, selectedDateRange!.start.month, selectedDateRange!.start.day)
        : null;
    DateTime? rangeEnd = selectedDateRange?.end != null
        ? DateTime(selectedDateRange!.end.year, selectedDateRange!.end.month, selectedDateRange!.end.day)
        : null;

    DateTime displayedMonth = DateTime(
      selectedDateRange?.start?.year ?? DateTime.now().year,
      selectedDateRange?.start?.month ?? DateTime.now().month,
      1,
    );

    final isTablet = ScreenUtil().screenWidth > 600;
    final headerColor = const Color(0xff75985E);
    final rangeFillColor = const Color(0x1AE85829);

    DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
    bool _isSameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    return await showDialog<DateTimeRange>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          child: StatefulBuilder(builder: (context, setState) {
            final year = displayedMonth.year;
            final month = displayedMonth.month;
            final firstOfMonth = DateTime(year, month, 1);
            final firstWeekdayIndex = firstOfMonth.weekday % 7;
            final daysInMonth = DateTime(year, month + 1, 1).subtract(const Duration(days: 1)).day;

            final totalCells = (() {
              final raw = firstWeekdayIndex + daysInMonth;
              final rows = (raw / 7).ceil();
              return rows * 7;
            })();
            final rows = (totalCells / 7).ceil();
            final calendarHeight = isTablet ? 240.h : 210.h;
            final weekdayRowHeight = isTablet ? 40.h : 28.h;
            final dayGridHeight = calendarHeight - weekdayRowHeight;
            final cellHeight = dayGridHeight / rows;

            void _onDayTap(DateTime tapped) {
              final t = _dateOnly(tapped);
              setState(() {
                if (rangeStart == null) {
                  rangeStart = t;
                  rangeEnd = null;
                } else if (rangeStart != null && rangeEnd == null) {
                  if (t.isBefore(rangeStart!)) {
                    rangeEnd = rangeStart;
                    rangeStart = t;
                  } else {
                    rangeEnd = t;
                  }
                } else {
                  rangeStart = t;
                  rangeEnd = null;
                }
              });
            }

            return Container(
              width: isTablet ? 220.w : 85.w,
              padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.chevron_left, size: isTablet ? 18.sp : 22),
                        onPressed: () {
                          setState(() {
                            displayedMonth = DateTime(displayedMonth.year, displayedMonth.month - 1, 1);
                          });
                        },
                      ),
                      Text(
                        DateFormat.yMMMM().format(displayedMonth),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.chevron_right, size: isTablet ? 18.sp : 22),
                        onPressed: () {
                          setState(() {
                            displayedMonth = DateTime(displayedMonth.year, displayedMonth.month + 1, 1);
                          });
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: isTablet ? 4.h : 6.h),
                  Container(
                    height: weekdayRowHeight,
                    child: Row(
                      children: List.generate(7, (i) {
                        const weekdayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                        return Expanded(
                          child: Center(
                            child: Text(
                              weekdayNames[i],
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(
                    height: calendarHeight - weekdayRowHeight,
                    child: Column(
                      children: List.generate(rows, (row) {
                        return SizedBox(
                          height: cellHeight,
                          child: Row(
                            children: List.generate(7, (col) {
                              final cellIndex = row * 7 + col;
                              final dayNumber = cellIndex - firstWeekdayIndex + 1;
                              if (cellIndex < firstWeekdayIndex || dayNumber > daysInMonth) {
                                return Expanded(child: SizedBox());
                              }
                              final dayDate = DateTime(year, month, dayNumber);
                              final today = _dateOnly(DateTime.now());
                              final isToday = _isSameDay(dayDate, today);
                              final start = rangeStart;
                              final end = rangeEnd;
                              final inRange = start != null && end != null && (dayDate.isAfter(start) && dayDate.isBefore(end));
                              final isStart = start != null && _isSameDay(dayDate, start);
                              final isEnd = end != null && _isSameDay(dayDate, end);

                              Widget cellChild;
                              if (isStart || isEnd) {
                                cellChild = Container(
                                  width: isTablet ? 30.w : 36.w,
                                  height: isTablet ? 30.w : 36.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: headerColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                );
                              } else if (inRange) {
                                cellChild = Container(
                                  width: isTablet ? 30.w : 36.w,
                                  height: isTablet ? 30.w : 36.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: rangeFillColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                );
                              } else if (isToday) {
                                cellChild = Container(
                                  width: isTablet ? 30.w : 36.w,
                                  height: isTablet ? 30.w : 36.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: headerColor, width: 1.4),
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              } else {
                                cellChild = Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                );
                              }
                              return Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18.r),
                                  onTap: () => _onDayTap(dayDate),
                                  child: Center(child: cellChild),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),

                  SizedBox(height: isTablet ? 14.h : 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: headerColor,
                            fontWeight: FontWeight.w500,
                            fontSize: isTablet ? 8.sp : 13.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: isTablet ? 18.w : 12.w),
                      TextButton(
                        onPressed: () {
                          if (rangeStart == null) {
                            Navigator.of(dialogContext).pop(null);
                          } else {
                            final result = DateTimeRange(
                              start: _dateOnly(rangeStart!),
                              end: _dateOnly(rangeEnd ?? rangeStart!),
                            );
                            Navigator.of(dialogContext).pop(result);
                          }
                        },
                        child: Text(
                          'OK',
                          style: TextStyle(
                            color: headerColor,
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 13.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

}