import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../core/utils/helpers.dart';
import '../../views/stay_view/stay_view_ui.dart';

class ReservationConsolidationCard extends StatefulWidget {
  final DateTime? startDate;
  final List<int>? counts;
  final void Function(int index, DateTime date)? onDateSelected;
  final String? headerDateText;
  final int? totalrooms;

  const ReservationConsolidationCard({
    super.key,
    this.startDate,
    this.counts,
    this.onDateSelected,
    this.headerDateText,
    this.totalrooms,
  });

  @override
  State<ReservationConsolidationCard> createState() =>
      _ReservationConsolidationCardState();
}

class _ReservationConsolidationCardState
    extends State<ReservationConsolidationCard> {
  int selectedIndex = 0;
  late DateTime _startDate;

  List<DateTime> getSixDays(DateTime start) {
    final s = DateTime(start.year, start.month, start.day);
    return List<DateTime>.generate(6, (i) => s.add(Duration(days: i)));
  }

  int getCountAt(int index) {
    if (widget.counts == null) return 0;
    if (index < widget.counts!.length) return widget.counts![index];
    return 0;
  }

  @override
  void initState() {
    super.initState();
    _startDate = widget.startDate ?? DateTime.now();
    print(
      '[CHILD initState] widget.key=${widget.key} widget.startDate=${widget.startDate} stateHash=${this.hashCode} _startDate=$_startDate now=${DateTime.now().toIso8601String()}',
    );
  }

  @override
  void didUpdateWidget(covariant ReservationConsolidationCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final DateTime? newStartRaw = widget.startDate;
    final DateTime? newStart = newStartRaw == null
        ? null
        : DateTime(newStartRaw.year, newStartRaw.month, newStartRaw.day);

    print(
      '[CHILD didUpdateWidget] widget.key=${widget.key} oldWidget.start=${oldWidget.startDate} newStartRaw=$newStartRaw newStart=$newStart stateHash=${this.hashCode} _startDate=$_startDate now=${DateTime.now().toIso8601String()}',
    );

    if (newStart != null && !isSameDate(newStart, _startDate)) {
      _startDate = newStart;
      selectedIndex = 0;
      setState(() {});
      print(
        '[CHILD didUpdateWidget] applied newStart -> _startDate=$_startDate stateHash=${this.hashCode} now=${DateTime.now().toIso8601String()}',
      );
    }
  }

  bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final effectiveStartRaw = widget.startDate ?? _startDate;
    final effectiveStart = DateTime(
      effectiveStartRaw.year,
      effectiveStartRaw.month,
      effectiveStartRaw.day,
    );
    print(
      '[CHILD build] widget.key=${widget.key} widget.startDate=${widget.startDate} effectiveStart=$effectiveStart _startDate=$_startDate selectedIndex=$selectedIndex counts=${widget.counts} stateHash=${this.hashCode} now=${DateTime.now().toIso8601String()}',
    );

    final days = getSixDays(effectiveStart);
    final headerDateText = DateFormat('MMM d yyyy').format(effectiveStart);

    print('Card build: headerDateText=$headerDateText counts=${widget.counts}');

    final double itemWidth = 62.w;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0F000000),
            offset: const Offset(0, 6),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Occupancy Consolidation',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => pickHeaderDate(context),
                child: Row(
                  children: [
                    Text(
                      headerDateText,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF000000),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: const Color(0xFF1FA155),
                      size: isTablet ? 12.sp : 18.sp,
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          SizedBox(
            height: 103.h,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List<Widget>.generate(days.length, (index) {
                  final d = days[index];
                  final dayNumber = DateFormat('dd').format(d);
                  final weekdayShort = DateFormat('E').format(d);
                  final isSelected = index == selectedIndex;
                  final count = getCountAt(index);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                      pushFast(context,
                        StayViewScreen(initialFilter: 'Occupied', initialDate: d, fromOccupancy: true,),
                        ms: 100,
                        useRootNavigator: true,
                      );
                    },

                    child: Padding(
                      padding: EdgeInsets.only(right: 12.w),
                      child: SizedBox(
                        width: itemWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: itemWidth,
                              height: 65.h,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFD1F5D1)
                                    : const Color(0xFFF9FAF9),
                                borderRadius: BorderRadius.circular(4.r),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: const Color(0x1A1FA155),
                                          offset: const Offset(0, 6),
                                          blurRadius: 10,
                                        ),
                                      ]
                                    : null,
                                border: Border(
                                  bottom: BorderSide(
                                    color: isSelected
                                        ? const Color(0xFF1FA155)
                                        : const Color(0xFFE05C1A),
                                    width: 2.0,
                                  ),
                                ),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    isSelected
                                        ? 'assets/images/calendar.png'
                                        : 'assets/images/calendar.png',
                                    width: isTablet ? 12.w : 18.w,
                                    height: isTablet ? 18.h : 18.h,
                                    color: isSelected
                                        ? const Color(0xFF1FA155)
                                        : const Color(0xFF888888),
                                  ),
                                  Text(
                                    dayNumber,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    weekdayShort,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 4.h),
                            if (isSelected)
                              Row(
                                children: [
                                  SizedBox(width: 10.w),
                                  SizedBox(height: 30.h),
                                  Container(
                                    width: 18.w,
                                    height: 18.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1FA155),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 10.3.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Text(
                                    '/ ${widget.totalrooms}',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              )
                            else
                              SizedBox(
                                height: 30.h,
                                width: 48.w,
                                child: Center(
                                  child: Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> pickHeaderDate(BuildContext parentContext) async {
    bool isTablet = ScreenUtil().screenWidth > 600;
    DateTime initial = widget.startDate ?? _startDate;
    print(
      '[CHILD pickHeaderDate] started: initial=$initial widget.key=${widget.key} stateHash=${this.hashCode} now=${DateTime.now().toIso8601String()}',
    );

    final config = CalendarDatePicker2Config(
      calendarType: CalendarDatePicker2Type.single,
      selectedDayHighlightColor: const Color(0xFF75985E),
      firstDate: DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      ),
      lastDate: DateTime(2100),
      controlsTextStyle: TextStyle(
        fontSize: isTablet ? 7.sp : 11.sp,
        fontWeight: FontWeight.w600,
      ),
      weekdayLabelTextStyle: TextStyle(
        fontSize: isTablet ? 7.sp : 11.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      dayTextStyle: TextStyle(fontSize: isTablet ? 7.sp : 13.sp),
    );

    final maxWidth = MediaQuery.of(parentContext).size.width;
    final double sheetWidth = (maxWidth - 16).clamp(300.0, 900.0);

    final picked = await showModalBottomSheet<DateTime?>(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Center(
            child: Container(
              width: sheetWidth,
              margin: EdgeInsets.symmetric(vertical: 12.h),
              padding: EdgeInsets.all(12.w),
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
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => Navigator.of(sheetContext).pop(null),
                        child: const Text('Cancel'),
                      ),
                      Text(
                        DateFormat('MMM yyyy').format(initial),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 60.w),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(sheetContext).size.height * 0.72,
                      minWidth: sheetWidth - 24,
                    ),
                    child: CalendarDatePicker2(
                      config: config,
                      value: [
                        DateTime(initial.year, initial.month, initial.day),
                      ],
                      onValueChanged: (dates) {
                        if (dates.isNotEmpty && dates[0] != null) {
                          Navigator.of(sheetContext).pop(dates[0]);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (picked != null) {
      final normalized = DateTime(picked.year, picked.month, picked.day);
      print(
        '[CHILD pickHeaderDate] picked raw=$picked normalized=$normalized widget.key=${widget.key} stateHash=${this.hashCode} now=${DateTime.now().toIso8601String()}',
      );

      widget.onDateSelected?.call(0, normalized);
    }
  }
}
