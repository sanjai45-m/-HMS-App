import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/reports/room_revenue_report.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../core/utils/helpers.dart';
import '../../providers/reports/revenue_report_provider.dart';
import '../menu/menu_screen.dart';
import 'food_revenue_report_screen.dart';
import 'overall_revenue_report.dart';


class RevenueReportScreen extends StatefulWidget {
  const RevenueReportScreen({super.key});

  @override
  State<RevenueReportScreen> createState() =>
      _RevenueReportScreenState();
}

class _RevenueReportScreenState
    extends State<RevenueReportScreen> {

  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<RevenueOverviewProvider>();
      provider.fetchRevenueOverview();
    });

  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Scaffold(
              backgroundColor: const Color(0xffFFFFFF),
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(120.h),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF75985E)],
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: 45.h,
                    left: 12.w,
                    right: 12.w,
                    bottom: 5.h,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => pushAndRemoveUntilFast(
                          context,
                          MenuScreen(),
                              (route) => route.isFirst,
                          ms: 100,
                        ),
                        child: SizedBox(
                          height: isTablet ? 20.h : 28.h,
                          width: isTablet ? 20.w : 28.w,
                          child: Image.asset(
                            'assets/images/white_back_button.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Revenue Report',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: isTablet ? 20.h : 28.h,
                        width: isTablet ? 20.w : 28.w,
                      ),
                    ],
                  ),
                ),
              ),
              body: Column(
                children: [
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Consumer<RevenueOverviewProvider>(
                      builder: (_, provider, __) {
                        final overview = provider.overview;

                        final totalBill = overview?.totalBill ?? 0;
                        final totalRevenue = overview?.totalRevenue ?? 0;
                        final totalTax = overview?.totalTax ?? 0;

                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 10.w,
                          mainAxisSpacing: 10.h,
                          childAspectRatio: 1.8,
                          children: [
                            _summaryCard(
                              bgColor: const Color(0xFFFFF6F1),
                              iconColor: const Color(0xFFE67B40),
                              title: "Total Bill",
                              value: totalBill.toString(),
                              isTablet: isTablet,
                            ),
                            _summaryCard(
                              bgColor: const Color(0xFFECFAEC),
                              iconColor: const Color(0xFF4DAB4D),
                              title: "Total Revenue",
                              value: "₹ ${totalRevenue.toStringAsFixed(2)}",
                              isTablet: isTablet,
                            ),
                            _summaryCard(
                              bgColor: const Color(0xFFFFF7FF),
                              iconColor: const Color(0xFFC177C1),
                              title: "Tax Amount",
                              value: "₹ ${totalTax.toStringAsFixed(2)}",
                              isTablet: isTablet,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Divider(
                      color: Colors.grey.shade300,
                      thickness: 1.2,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(14.w, 2.h, 14.w, 6.h),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Revenue Grouping",
                        style: TextStyle(
                          fontSize: isTablet ? 8.2.sp : 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Consumer<RevenueOverviewProvider>(
                      builder: (_, provider, __) {
                        final overview = provider.overview;
                        final roomRevenue = overview?.totalRoomRevenue ?? 0;
                        final foodRevenue = overview?.totalOrderRevenue ?? 0;
                        final otherRevenue = overview?.otherRevenue ?? 0;

                        return Column(
                          children: [
                            GestureDetector(
                              onTap: roomRevenue == 0
                                  ? null
                                  : () {
                                pushFast(context, RoomRevenueReportScreen(), ms: 100);
                              },
                              child: _revenueTile(
                                icon: "assets/images/roomrev.png",
                                title: "ROOM REVENUE",
                                value: "₹ ${roomRevenue.toStringAsFixed(2)}",
                                isTablet: isTablet,
                              ),
                            ),
                            GestureDetector(
                              onTap: foodRevenue == 0
                                  ? null
                                  : () {
                                pushFast(context, FoodRevenueReportScreen(), ms: 100);
                              },
                              child: _revenueTile(
                                icon: "assets/images/foodrev.png",
                                title: "FOOD & BEVERAGE REVENUE",
                                value: "₹ ${foodRevenue.toStringAsFixed(2)}",
                                isTablet: isTablet,
                              ),
                            ),
                            _revenueTile(
                              icon: "assets/images/otherrev.png",
                              title: "OTHER SERVICES REVENUE",
                              value: "₹ ${otherRevenue.toStringAsFixed(2)}",
                              isTablet: isTablet,
                              showChevron: false,
                            ),
                          ],
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }

  Widget _emptyState(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hotel_outlined,
            color: const Color(0xFF9D9D9D),
            size: isTablet ? 50.sp : 70.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            message,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: const Color(0xFF737373),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required Color bgColor,
    required Color iconColor,
    required String title,
    required String value,
    required bool isTablet,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 6.w : 8.w,
        isTablet ? 6.h : 8.h,
        isTablet ? 6.w : 8.w,
        isTablet ? 3.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: isTablet ? 24.w : 28.w,
            height: isTablet ? 24.w : 28.w,
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Center(
              child: Text(
                "₹",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: isTablet ? 12.sp : 14.sp,
                ),
              ),
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: Color(0xff37474F),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black
            ),
          ),
        ],
      ),
    );
  }

  Widget _revenueTile({
    required String icon,
    required String title,
    required String value,
    required bool isTablet,
    bool showChevron = true,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 8.h : 10.h),
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 10.w : 12.w,
        vertical: isTablet ? 10.h : 12.h,
      ),
      decoration: BoxDecoration(
        color: Color(0xffFCFCFC),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Color(0xffE0E4F2)),
      ),
      child: Row(
        children: [
          Image.asset(
            icon,
            width: isTablet ? 26.w : 33.w,
            height: isTablet ? 26.w : 33.w,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 7.4.sp : 11.sp,
                    color: Color(0xff37474F),
                  ),
                ),
                SizedBox(height: isTablet ? 2.h : 4.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff000000),
                  ),
                ),
              ],
            ),
          ),
          if (showChevron)
            CircleAvatar(
              radius: 14.r,
              backgroundColor: Color(0xffF3F3F3),
              child: Icon(
                Icons.chevron_right,
                size: isTablet ? 15.sp : 18.sp,
                color: Colors.black,
              ),
            ),
        ],
      ),
    );
  }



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

class ItemReportCard extends StatelessWidget {
  final bool isTablet;
  const ItemReportCard({super.key,   required this.isTablet,});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30.w,
                height: 30.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFF16262),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/arrup.png',
                  width: isTablet ? 20.w : 16.w,
                  height: isTablet ? 20.h : 16.h,
                  fit: BoxFit.contain,
                ),
              ),

              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stock Reduced',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '26 Oct 2025',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: const Color(0xFF8A8A8A),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '10.0',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'PCS',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: const Color(0xFF8A8A8A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: 'ISSUED TO : ',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w400,
                      ),
                      children: [
                        TextSpan(
                          text: "FRONT OFFICE",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp :12.sp,
                            color: const Color(0xFF181A1C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
              ),
              Text(
                'Handled By',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'ISS-298',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
              Text(
                'Sanjay Jaganathan',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
