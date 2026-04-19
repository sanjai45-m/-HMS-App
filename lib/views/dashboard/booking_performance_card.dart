import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard/booking_overview_provider.dart';
import '../reports/credit_debit_report.dart';
import '../reports/ota_booking_and_revenue_report.dart';
import 'harriet_revenue_card.dart' show FilterDropdownsPaymentTracker;

class BookingPerformanceCard extends StatefulWidget {
  final int branchId;

  const BookingPerformanceCard({super.key, required this.branchId});

  @override
  State<BookingPerformanceCard> createState() => _BookingPerformanceCardState();
}

class _BookingPerformanceCardState extends State<BookingPerformanceCard> {
  int touchedIndex = -1;

  String selectedFilter = 'Today';
  String? fromDate;
  String? toDate;
  String? customDateLabel;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  void _fetchInitialData() async {
    final provider = context.read<BookingOverviewProvider>();
    final dates = _getDateRangeForFilter('Today');

    await provider.getBookingOverview(
      branchId: widget.branchId,
      startDate: dates['startDate']!,
      endDate: dates['endDate']!,
    );
  }

  Map<String, String> _getDateRangeForFilter(String filter) {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd');

    switch (filter) {
      case 'Yesterday':
        final yesterday = now.subtract(Duration(days: 1));
        return {
          'startDate': formatter.format(yesterday),
          'endDate': formatter.format(yesterday),
        };
      case 'This Week':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return {
          'startDate': formatter.format(startOfWeek),
          'endDate': formatter.format(now),
        };
      case 'This Month':
        final startOfMonth = DateTime(now.year, now.month, 1);
        return {
          'startDate': formatter.format(startOfMonth),
          'endDate': formatter.format(now),
        };
      case 'Custom Date':
        if (fromDate != null && toDate != null) {
          return {'startDate': fromDate!, 'endDate': toDate!};
        }
        return {
          'startDate': formatter.format(now),
          'endDate': formatter.format(now),
        };
      default:
        return {
          'startDate': formatter.format(now),
          'endDate': formatter.format(now),
        };
    }
  }

  String _formatDateRange(String? fromDate, String? toDate) {
    if (fromDate == null || toDate == null) {
      return 'Custom Date';
    }

    try {
      final from = DateTime.parse(fromDate);
      final to = DateTime.parse(toDate);

      final fromFormatted = DateFormat('MMM d').format(from);
      final toFormatted = DateFormat('MMM d').format(to);

      if (from.year == to.year) {
        return '$fromFormatted - $toFormatted';
      } else {
        final fromFormattedWithYear = DateFormat('MMM d, yyyy').format(from);
        final toFormattedWithYear = DateFormat('MMM d, yyyy').format(to);
        return '$fromFormattedWithYear - $toFormattedWithYear';
      }
    } catch (e) {
      return 'Custom Date';
    }
  }

  Map<String, DateTime?> _getDateRangeForOtaReport() {
    final now = DateTime.now();

    switch (selectedFilter) {
      case 'Yesterday':
        final yesterday = now.subtract(Duration(days: 1));
        return {
          'startDate': DateTime(
            yesterday.year,
            yesterday.month,
            yesterday.day,
            now.hour,
            now.minute,
            now.second,
          ),
          'endDate': DateTime(
            yesterday.year,
            yesterday.month,
            yesterday.day,
            now.hour,
            now.minute,
            now.second,
          ),
        };
      case 'This Week':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return {
          'startDate': DateTime(
            startOfWeek.year,
            startOfWeek.month,
            startOfWeek.day,
          ),
          'endDate': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      case 'This Month':
        final startOfMonth = DateTime(now.year, now.month, 1);
        return {
          'startDate': DateTime(
            startOfMonth.year,
            startOfMonth.month,
            startOfMonth.day,
          ),
          'endDate': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      case 'Custom Date':
        if (fromDate != null && toDate != null) {
          final start = DateTime.parse(fromDate!);
          final end = DateTime.parse(toDate!);
          return {
            'startDate': DateTime(start.year, start.month, start.day),
            'endDate': DateTime(end.year, end.month, end.day, 23, 59, 59),
          };
        }
        return {
          'startDate': DateTime(now.year, now.month, now.day),
          'endDate': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      default:
        return {'startDate': now, 'endDate': now};
    }
  }

  Future<void> _refreshData() async {
    final provider = context.read<BookingOverviewProvider>();
    final dates = _getDateRangeForFilter(selectedFilter);

    await provider.getBookingOverview(
      branchId: widget.branchId,
      startDate: dates['startDate']!,
      endDate: dates['endDate']!,
    );
  }

  void _navigateToOtaReport(
    int? otaId,
    String otaName,
    BuildContext context,
  ) async {
    final dateRange = _getDateRangeForOtaReport();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtaBookingAndRevenueReportView.withFilter(
          initialOtaId: otaId,
          initialOtaName: otaName,
          initialStartDate: dateRange['startDate'],
          initialEndDate: dateRange['endDate'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<BookingOverviewProvider>(
      builder: (context, provider, child) {
        final data = provider.pieChartData;
        final totalRoomCount = provider.totalRooms;
        final totalBookedAmount = provider.totalBookedAmount;
        final isLoading = provider.isLoading;
        final hasData = data.isNotEmpty;
        return Container(
          padding: EdgeInsets.all(16.w),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking Performance',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  FilterDropdownsPaymentTracker(
                    hint: "Filter",
                    selectedValue: selectedFilter == 'Custom Date' && customDateLabel != null
                        ? _formatDateRange(fromDate, toDate)
                        : selectedFilter,
                    width: 120.w,
                    options: const [
                      'Today',
                      'Yesterday',
                      'This Week',
                      'This Month',
                      'Custom Date',
                    ],
                      onChanged: (value) async {
                        if (value == null) return;

                        if (value == 'Custom Date') {
                          final result = await _showCustomDatePicker(
                            context,
                            (fromDate != null && toDate != null)
                                ? DateTimeRange(
                              start: DateTime.parse(fromDate!),
                              end: DateTime.parse(toDate!),
                            )
                                : null,
                          );

                          if (result != null) {
                            final formatter = DateFormat('yyyy-MM-dd');

                            setState(() {
                              fromDate = formatter.format(result.start);
                              toDate = formatter.format(result.end);
                              customDateLabel = _formatDateRange(fromDate, toDate);
                              selectedFilter = 'Custom Date';
                              touchedIndex = -1;
                            });

                            await _refreshData();
                          }
                        } else {
                          setState(() {
                            selectedFilter = value;
                            customDateLabel = null;
                            fromDate = null;
                            toDate = null;
                            touchedIndex = -1;
                          });

                          await _refreshData();
                        }
                      }

                  )
                ],
              ),

              if (isLoading)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 30.h),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (provider.errorMessage != null)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.h),
                    child: Text(
                      provider.errorMessage!,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Center(
                            child: SizedBox(
                              height: 160.h,
                              width: 200.w,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  PieChart(
                                    PieChartData(
                                      startDegreeOffset: -90,
                                      sectionsSpace: 1,
                                      centerSpaceRadius: 43.r,
                                      borderData: FlBorderData(show: false),
                                      sections: _buildSections(data),
                                      pieTouchData: PieTouchData(
                                        touchCallback:
                                            (
                                              FlTouchEvent event,
                                              pieTouchResponse,
                                            ) {
                                              setState(() {
                                                if (!event
                                                        .isInterestedForInteractions ||
                                                    pieTouchResponse == null ||
                                                    pieTouchResponse
                                                            .touchedSection ==
                                                        null) {
                                                  touchedIndex = -1;
                                                  return;
                                                }
                                                touchedIndex = pieTouchResponse
                                                    .touchedSection!
                                                    .touchedSectionIndex;
                                              });
                                            },
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        hasData
                                            ? totalRoomCount.toString()
                                            : '0',
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 18.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Rooms',
                                        style: TextStyle(
                                          fontSize: isTablet ? 6.sp : 12.sp,
                                          color: const Color(0xFF838387),
                                        ),
                                      ),
                                      if (hasData) ...[
                                        SizedBox(height: 2.h),
                                        Text(
                                          '${provider.overallOccupancyPercentage.toStringAsFixed(2)}%',
                                          style: TextStyle(
                                            fontSize: isTablet ? 6.sp : 11.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF05CD99),
                                          ),
                                        ),
                                        Text(
                                          'Occ.',
                                          style: TextStyle(
                                            fontSize: isTablet ? 4.sp : 8.sp,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: 30.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Total Amount',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF838387),
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  '₹${totalBookedAmount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: isTablet ? 10.sp : 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF4B4C4F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (hasData)
                      GridView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4.w,
                          mainAxisSpacing: 5.h,
                          mainAxisExtent: isTablet ? 60.h : 40.h,
                        ),
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final e = data[index];
                          final isTouched = index == touchedIndex;

                          return GestureDetector(
                            onTap: () {
                              _navigateToOtaReport(
                                e['otaId'],
                                e['label'],
                                context,
                              );
                            },
                            child: _GridLegendItem(
                              color: e['color'],
                              text: e['label'],
                              percentage: '${e['value'].toStringAsFixed(1)}%',
                              isTouched: isTouched,
                              bookingCount: e['bookingCount'],
                              roomCount: e['totalRoomCount'],
                              totalBookedAmount: e['totalBookedAmount'] ?? 0,
                            ),
                          );
                        },
                      )
                    else
                      Center(
                        child: Text(
                          'No booking data available',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Future<DateTimeRange?> _showCustomDatePicker(
      BuildContext context,
      DateTimeRange? selectedDateRange,
      ) async {
    DateTime? rangeStart = selectedDateRange?.start != null
        ? DateTime(
      selectedDateRange!.start.year,
      selectedDateRange!.start.month,
      selectedDateRange!.start.day,
    )
        : null;
    DateTime? rangeEnd = selectedDateRange?.end != null
        ? DateTime(
      selectedDateRange!.end.year,
      selectedDateRange!.end.month,
      selectedDateRange!.end.day,
    )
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              final year = displayedMonth.year;
              final month = displayedMonth.month;
              final firstOfMonth = DateTime(year, month, 1);
              final firstWeekdayIndex = firstOfMonth.weekday % 7;
              final daysInMonth = DateTime(
                year,
                month + 1,
                1,
              ).subtract(const Duration(days: 1)).day;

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
                          icon: Icon(
                            Icons.chevron_left,
                            size: isTablet ? 18.sp : 22,
                          ),
                          onPressed: () {
                            setState(() {
                              displayedMonth = DateTime(
                                displayedMonth.year,
                                displayedMonth.month - 1,
                                1,
                              );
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
                          icon: Icon(
                            Icons.chevron_right,
                            size: isTablet ? 18.sp : 22,
                          ),
                          onPressed: () {
                            setState(() {
                              displayedMonth = DateTime(
                                displayedMonth.year,
                                displayedMonth.month + 1,
                                1,
                              );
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
                          const weekdayNames = [
                            'Sun',
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                          ];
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
                                final dayNumber =
                                    cellIndex - firstWeekdayIndex + 1;
                                if (cellIndex < firstWeekdayIndex ||
                                    dayNumber > daysInMonth) {
                                  return Expanded(child: SizedBox());
                                }
                                final dayDate = DateTime(
                                  year,
                                  month,
                                  dayNumber,
                                );
                                final today = _dateOnly(DateTime.now());
                                final isToday = _isSameDay(dayDate, today);
                                final start = rangeStart;
                                final end = rangeEnd;
                                final inRange =
                                    start != null &&
                                        end != null &&
                                        (dayDate.isAfter(start) &&
                                            dayDate.isBefore(end));
                                final isStart =
                                    start != null && _isSameDay(dayDate, start);
                                final isEnd =
                                    end != null && _isSameDay(dayDate, end);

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
                                      border: Border.all(
                                        color: headerColor,
                                        width: 1.4,
                                      ),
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
            },
          ),
        );
      },
    );
  }


  List<PieChartSectionData> _buildSections(List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return [
        PieChartSectionData(
          color: Colors.grey.withOpacity(0.3),
          value: 100,
          title: '',
          radius: 30.r,
          borderSide: BorderSide(color: Colors.white, width: 2.w),
        ),
      ];
    }

    return List.generate(data.length, (i) {
      final isTablet = ScreenUtil().screenWidth > 600;
      final isTouched = i == touchedIndex;
      final radius = isTouched ? 30.r : 30.r;

      return PieChartSectionData(
        color: data[i]['color'],
        value: data[i]['value'],
        title: isTouched ? '${data[i]['value'].toStringAsFixed(1)}%' : '',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: isTablet ? 7.sp : 10.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        borderSide: BorderSide(color: Colors.white, width: 2.w),
      );
    });
  }
}

class _GridLegendItem extends StatelessWidget {
  final Color color;
  final String text;
  final String percentage;
  final bool isTouched;
  final int bookingCount;
  final int roomCount;
  final double totalBookedAmount;

  const _GridLegendItem({
    required this.color,
    required this.text,
    required this.percentage,
    this.isTouched = false,
    required this.bookingCount,
    required this.roomCount,
    required this.totalBookedAmount,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Row(
      children: [
        Container(
          width: isTablet ? 8.w : 8.w,
          height: isTablet ? 8.w : 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 10.sp,
                  fontWeight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                ),
                maxLines: 1,
              ),
              Text(
                '₹ ${totalBookedAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$roomCount rooms',
                style: TextStyle(
                  fontSize: isTablet ? 6.sp : 9.sp,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
