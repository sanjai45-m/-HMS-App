import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../models/dashboard/frontdesk_dashboard_model.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/helpers.dart';
import '../../models/dashboard/dashboard_model.dart';
import '../../views/reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../../views/reservation_management/latest_reservation/todays_checkout_screen.dart';
import '../../views/stay_view/stay_view_ui.dart';
import '../dashboard/dashboard_card.dart';

class FoDashboardCardSimple extends StatelessWidget {
  final String title;
  final String value;
  final String imagePath;
  final Color backgroundColor;
  final String? subtitle;

  const FoDashboardCardSimple({
    super.key,
    required this.title,
    required this.value,
    required this.imagePath,
    required this.backgroundColor,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    final double imageW = isTablet ? 22.w : 45.w;
    final double imageH = isTablet ? 22.h : 45.h;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      constraints: BoxConstraints(minHeight: imageH),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff000000),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 4.h),
                Padding(
                  padding: EdgeInsets.only(right: imageW + 4.w),
                  child: Text(
                    subtitle!,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 10.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ],
            ],
          ),

          /// IMAGE ON RIGHT
          Positioned(
            right: 0,
            top: 10.h,
            child: Image.asset(
              imagePath,
              height: imageH,
              width: imageW,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class FoDashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final String imagePath;
  final Color backgroundColor;
  final String? subtitle;

  const FoDashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.imagePath,
    required this.backgroundColor,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w600,
                    color: Color(0xff000000),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 10.h),
            child: Image.asset(imagePath, height: 35.h, width: 35.w),
          ),
        ],
      ),
    );
  }
}

class FoStayViewSummaryCard extends StatelessWidget {
  final FrontOfficeDashboardStayDetails? stayDetails;
  const FoStayViewSummaryCard({super.key, this.stayDetails});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final int totalRooms = stayDetails?.total ?? 0;
    final int occupied = stayDetails?.occupied ?? 0;
    final int dirty = stayDetails?.dirty ?? 0;
    final maintenance = stayDetails?.maintenance ?? 0;
    final int reserved = stayDetails?.reserved ?? 0;
    final int vip = stayDetails?.vip ?? 0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              offset: Offset(0, 6),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Stay View Summary',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => pushFast(
                    context,
                    StayViewScreen(),
                    ms: 100,
                    useRootNavigator: true,
                  ),
                  child: Text(
                    'View All',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111111),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              'Total Rooms - $totalRooms',
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 10.sp,
                color: Color(0xFF37474F),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'Occupied',
                        count: occupied,
                        color: Color(0xFF1FA155),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _summaryCard(
                        label: 'Available',
                        count: totalRooms - occupied,
                        color: Color(0xFF3A72FF),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'Reserved',
                        count: reserved,
                        color: Color(0xFF792BDE),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _summaryCard(
                        label: 'Dirty',
                        count: dirty,
                        color: Color(0xFFFF1F23),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        label: 'Under\nMaintenance',
                        count: maintenance,
                        color: Color(0xFFF39F29),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: _summaryCard(
                        label: 'VIP Guest',
                        count: vip,
                        color: Color(0xFFD83AD6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required int count,
    required Color color,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      height: isTablet ? 30.h : 40.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1C),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            width: isTablet ? 18.w : 30.w,
            height: isTablet ? 18.w : 30.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FoReservationConsolidationCard extends StatefulWidget {
  final DateTime? startDate;
  final List<int>? counts;
  final void Function(int index, DateTime date)? onDateSelected;
  final String? headerDateText;

  FoReservationConsolidationCard({
    Key? key,
    this.startDate,
    this.counts,
    this.onDateSelected,
    this.headerDateText,
  }) : super(key: key);

  @override
  State<FoReservationConsolidationCard> createState() =>
      _FoReservationConsolidationCardState();
}

class _FoReservationConsolidationCardState
    extends State<FoReservationConsolidationCard> {
  int selectedIndex = 0;
  late DateTime _startDate;

  List<DateTime> getSevenDays() {
    final date = _startDate;
    final start = DateTime(date.year, date.month, date.day);
    return List<DateTime>.generate(7, (i) => start.add(Duration(days: i)));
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
  }

  @override
  void didUpdateWidget(covariant FoReservationConsolidationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newStart = widget.startDate ?? DateTime.now();
    if (!isSameDate(newStart, _startDate)) {
      setState(() {
        _startDate = DateTime(newStart.year, newStart.month, newStart.day);
        selectedIndex = 0;
      });
    }
  }

  bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final days = getSevenDays();
    final headerDateText =
        widget.headerDateText ?? DateFormat('MMM d yyyy').format(_startDate);
    final double itemWidth = 62.w;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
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
                  'Reservation Consolidation',
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.bold,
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
                      size: isTablet ? 10.sp : 18.sp,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            height: isTablet ? 100.h : 103.h,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List<Widget>.generate(days.length, (index) {
                  final d = days[index];
                  final dayNumber = DateFormat('dd').format(d);
                  final weekdayShort = DateFormat('E').format(d);
                  final isSelected = index == selectedIndex;
                  final count = getCountAt(index);

                  return Padding(
                    padding: EdgeInsets.only(right: 12.w),
                    child: SizedBox(
                      width: itemWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: itemWidth,
                            height: isTablet ? 60.h : 65.h,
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  isSelected
                                      ? 'assets/images/calendar.png'
                                      : 'assets/images/calendar.png',
                                  width: isTablet ? 10.sp : 18.sp,
                                  color: isSelected
                                      ? const Color(0xFF1FA155)
                                      : const Color(0xFF888888),
                                ),
                                Text(
                                  dayNumber,
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.5.sp : 12.sp,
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
                                // Text(
                                //   '/ ${widget.totalrooms}',
                                //   style: TextStyle(
                                //     fontSize: isTablet ? 8.sp : 11.sp,
                                //     fontWeight: FontWeight.w600,
                                //     color: Colors.black,
                                //   ),
                                // ),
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
                                    fontSize: isTablet ? 7.5.sp : 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                        ],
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
    final isTablet = ScreenUtil().screenWidth > 600;
    DateTime? tempSelected = _startDate;

    final config = CalendarDatePicker2Config(
      calendarType: CalendarDatePicker2Type.single,
      selectedDayHighlightColor: const Color(0xFF75985E),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      controlsTextStyle: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        fontWeight: FontWeight.w600,
      ),
      weekdayLabelTextStyle: TextStyle(
        fontSize: isTablet ? 7.sp : 11.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      dayTextStyle: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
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
                        onPressed: () {
                          Navigator.of(sheetContext).pop(null);
                        },
                        child: const Text('Cancel'),
                      ),
                      Builder(
                        builder: (ctx) {
                          final cur = tempSelected ?? _startDate;
                          final headerShort = DateFormat(
                            'MMM yyyy',
                          ).format(cur);
                          return Text(
                            headerShort,
                            style: TextStyle(
                              fontSize: isTablet ? 10.sp : 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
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
                      value: [tempSelected],
                      onValueChanged: (dates) {
                        if (dates.isNotEmpty && dates[0] != null) {
                          tempSelected = dates[0];
                          Future.microtask(
                            () => Navigator.of(sheetContext).pop(tempSelected),
                          );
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
      setState(() {
        _startDate = DateTime(picked.year, picked.month, picked.day);
        selectedIndex = 0;
      });
      widget.onDateSelected?.call(0, _startDate);
    }
  }
}

class ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorCard({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 8.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3F3),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: const Color(0xFFFFCFCF)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFECEC),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.error_outline,
                color: const Color(0xFFE53C52),
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xFF332F2F),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onRetry != null)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF75985E),
                ),
                onPressed: onRetry,
                child: Text(
                  'Retry',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Widget buildDashboardCardsStatic(
  BuildContext context, {
  DashboardModel? dashboardData,
  FrontOfficeDashboard? frontOfficeDashboard,
  bool isTablet = false,
}) {
  final details = dashboardData?.details;

  final int todayBookings = frontOfficeDashboard?.todayBookings ?? 0;
  final int todaysReservations = frontOfficeDashboard?.todaysReservations ?? 0;
  final int inHouseGuests = frontOfficeDashboard?.inHouseGuests ?? 0;
  final int todayCheckOuts = frontOfficeDashboard?.todayCheckOuts ?? 0;
  final int completedCheckOuts = frontOfficeDashboard?.completedCheckOuts ?? 0;
  final int pendingCheckOuts = frontOfficeDashboard?.pendingCheckOut ?? 0;

  return GestureDetector(
    onTap: () {
      pushFast(context, StayViewScreen(fromDashboard: true), ms: 100);
    },
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            offset: Offset(0, 4),
            blurRadius: 32,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Row(
          //   children: [
          //     Expanded(
          //       child: GestureDetector(
          //         onTap: () {
          //           pushFast(
          //             context,
          //             CheckedInReservationListScreen(
          //               initialDate: DateTime.now(),
          //             ),
          //             ms: 100,
          //           );
          //         },
          //         child: DashboardCardSimple(
          //           checkcount: false,
          //           title: "Check-Ins",
          //           value: "${details?.yetToCheckinToday ?? 0}",
          //           imagePath: "assets/images/icon1.png",
          //           backgroundColor: const Color(0xFFFCF5E7),
          //           yetToCheckinToday: details?.todayBookings ?? 0,
          //         ),
          //       ),
          //     ),
          //
          //     SizedBox(width: 10.w),
          //     Expanded(
          //       child: GestureDetector(
          //         onTap: () {
          //           pushFast(
          //             context,
          //             TodaysCheckoutScreen(
          //               initialDate: DateTime.now(),
          //             ),
          //             ms: 100,
          //           );
          //         },
          //         child: DashboardCardSimple(
          //           checkcount: true,
          //           completecheckouts:
          //           details?.completedCheckout ?? 0,
          //           title: "Check-Out",
          //           value: "${details?.todayCheckout ?? 0}",
          //           imagePath: "assets/images/dashcal.png",
          //           backgroundColor: const Color(0xFFDBF0F5),
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
          Row(
            children: [
              Expanded(
                child: FoDashboardCard(
                  title: "Today's Bookings",
                  value: "${details?.yetToCheckinToday ?? 0}",
                  imagePath: "assets/images/icon1.png",
                  backgroundColor: const Color(0xFFEAFFDC),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: FoDashboardCard(
                  title: "Today's Reservation",
                  value: "$todaysReservations",
                  imagePath: "assets/images/dashcal.png",
                  backgroundColor: const Color(0xFFDBF0F5),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: FoDashboardCardSimple(
                  title: "In-House Guests",
                  value: "$inHouseGuests",
                  subtitle: frontOfficeDashboard?.stayDetails != null
                      ? "${frontOfficeDashboard!.stayDetails!.occupied} Rooms Occupied"
                      : "No Rooms Occupied",
                  imagePath: "assets/images/foco.png",
                  backgroundColor: const Color(0xFFF5E9DB),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: FoDashboardCardSimple(
                  title: "Today's Check-outs",
                  value: "$todayCheckOuts",
                  subtitle:
                      "Completed $completedCheckOuts / Pending $pendingCheckOuts",
                  imagePath: "assets/images/foih.png",
                  backgroundColor: const Color(0xFFFCE7E7),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget todayCollectionCard({FrontOfficeDashboard? frontOfficeDashboard}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final String totalCollected = frontOfficeDashboard != null
      ? "₹ ${frontOfficeDashboard.totalCollectedAmount.toStringAsFixed(0)}"
      : "0";

  final String guestPendingText = frontOfficeDashboard != null
      ? "${frontOfficeDashboard.guestPending} Guests pending"
      : "0 Guests pending";

  final String totalPendingAmountText = frontOfficeDashboard != null
      ? "₹ ${frontOfficeDashboard.totalPendingAmount.toStringAsFixed(0)}"
      : "₹ 0";

  return Padding(
    padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Pending Amount",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      totalPendingAmountText,
                      style: TextStyle(
                        color: Color(0xffE53C52),
                        fontSize: isTablet ? 9.sp : 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),
                Text(
                  guestPendingText,
                  style: TextStyle(
                    fontSize: isTablet ? 7.5.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: Color(0xff37474F),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 100.w, maxHeight: 100.h),
            child: Image.asset("assets/images/foca.png", fit: BoxFit.contain),
          ),
        ],
      ),
    ),
  );
}

Widget commonListCard({
  required String title,
  required VoidCallback onViewAll,
  required List<dynamic> items,
  required Widget Function(dynamic item) itemBuilder,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Padding(
    padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 0),
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              GestureDetector(
                onTap: onViewAll,
                child: Text(
                  "View All",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 7.h),

          Column(
            children: List.generate(
              items.length,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: itemBuilder(items[index]),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget commonTile({
  required String name,
  required String roomNo,
  required String time,
  required String leadingIcon,
  required Color leadingBg,
  required String statusIcon,
  Color? statusIconColor,
  required String endIcon,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
    decoration: BoxDecoration(
      color: const Color(0xffF3F5F7),
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: Row(
      children: [
        Container(
          width: isTablet ? 30.w : 40.w,
          height: isTablet ? 30.w : 40.w,
          decoration: BoxDecoration(color: leadingBg, shape: BoxShape.circle),
          child: Center(
            child: Image.asset(
              leadingIcon,
              height: isTablet ? 13.h : 17.h,
              width: isTablet ? 13.h : 17.h,
              color: statusIconColor,
            ),
          ),
        ),

        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                roomNo,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: const Color(0xff7589A5),
                ),
              ),
            ],
          ),
        ),

        /// Time + Status Icon
        Row(
          children: [
            Text(
              time,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 6.w),

            Image.asset(
              statusIcon,
              width: isTablet ? 12.w : 16.w,
              height: isTablet ? 12.h : 16.h,
            ),
          ],
        ),

        SizedBox(width: 12.w),

        /// End Icon
        Image.asset(
          endIcon,
          width: isTablet ? 24.w : 31.w,
          height: isTablet ? 23.h : 30.h,
        ),
      ],
    ),
  );
}
