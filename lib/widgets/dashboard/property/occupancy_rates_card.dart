import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../providers/branch/selected_branch_provider.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/dashboard/room_type_provider.dart';

class OccupancyRatesCard extends StatefulWidget {
  final String selectedFilter;

  const OccupancyRatesCard({super.key, required this.selectedFilter});

  @override
  State<OccupancyRatesCard> createState() => _OccupancyRatesCardState();
}

class _OccupancyRatesCardState extends State<OccupancyRatesCard> {
  final List<String> timeframes = [
    'vs Yesterday',
    'vs same day last week',
    'vs same day last year',
  ];
  String? _selectedTimeframe;

  final List<Color> palette = [
    const Color(0xFF75985E),
    const Color(0xFFDC9D34),
    const Color(0xFFFF8A58),
    const Color(0xFF5966BD),
    const Color(0xFF14BA6D),
    const Color(0xFF7B1FA2),
    const Color(0xFF03A9F4),
  ];

  @override
  void didUpdateWidget(covariant OccupancyRatesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedFilter != widget.selectedFilter) {
      _fetchForSelectedTimeframe();
    }
  }




  Map<String, DateTime> _getDateRangeForFilter(String filter) {
    final now = DateTime.now();
    switch (filter) {
      case 'Today':
        return {
          'from': DateTime(now.year, now.month, now.day, 0, 0, 0),
          'to': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      case 'Last 7 days':
        final start = now.subtract(
          const Duration(days: 6),
        ); // Last 7 days inclusive
        return {
          'from': DateTime(start.year, start.month, start.day, 0, 0, 0),
          'to': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      case 'Last 30 days':
        final start = now.subtract(
          const Duration(days: 29),
        ); // Last 30 days inclusive
        return {
          'from': DateTime(start.year, start.month, start.day, 0, 0, 0),
          'to': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      case 'Month-to-Date(MTD)':
        final start = DateTime(now.year, now.month, 1, 0, 0, 0);
        return {
          'from': start,
          'to': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      default:
        return {
          'from': DateTime(now.year, now.month, now.day, 0, 0, 0),
          'to': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedTimeframe = timeframes.first;

    // Fetch initial data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchForSelectedTimeframe();
    });
  }

  void _fetchForSelectedTimeframe() {
    final provider = Provider.of<RoomTypePerformanceProvider>(
      context,
      listen: false,
    );

    // Get the base date range from the main filter (CURRENT PERIOD)
    final baseRange = _getDateRangeForFilter(widget.selectedFilter);
    final baseFromDate = baseRange['from']!;
    final baseToDate = baseRange['to']!;

    DateTime fromDate;
    DateTime toDate;

    // For the main data (current period), always use the base range
    fromDate = baseFromDate;
    toDate = baseToDate;

    print('=== Room Type Performance Date Range ===');
    print('Main Filter: ${widget.selectedFilter}');
    print('Timeframe: $_selectedTimeframe');
    print('Current Period Range: $fromDate to $toDate');

    // If you need to fetch comparison data separately, you would do:
    if (_selectedTimeframe != null && _selectedTimeframe != 'No Comparison') {
      DateTime comparisonFromDate;
      DateTime comparisonToDate;

      // Calculate comparison range
      if (_selectedTimeframe == 'vs Yesterday') {
        comparisonFromDate = baseFromDate.subtract(const Duration(days: 1));
        comparisonToDate = baseToDate.subtract(const Duration(days: 1));
      } else if (_selectedTimeframe == 'vs same day last week') {
        comparisonFromDate = baseFromDate.subtract(const Duration(days: 7));
        comparisonToDate = baseToDate.subtract(const Duration(days: 7));
      } else if (_selectedTimeframe == 'vs same day last year') {
        comparisonFromDate = DateTime(
          baseFromDate.year - 1,
          baseFromDate.month,
          baseFromDate.day,
          baseFromDate.hour,
          baseFromDate.minute,
          baseFromDate.second,
        );
        comparisonToDate = DateTime(
          baseToDate.year - 1,
          baseToDate.month,
          baseToDate.day,
          baseToDate.hour,
          baseToDate.minute,
          baseToDate.second,
        );
      } else {
        comparisonFromDate = baseFromDate;
        comparisonToDate = baseToDate;
      }

      print('Comparison Range: $comparisonFromDate to $comparisonToDate');
    }

    provider.fetchRoomTypePerformance(fromDate: fromDate, toDate: toDate, context: context);
  }

  void _onTimeframeChanged(String? newValue) {
    if (newValue != null && newValue != _selectedTimeframe) {
      setState(() {
        _selectedTimeframe = newValue;
      });
      _fetchForSelectedTimeframe();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;
    final isTablet = ScreenUtil().screenWidth > 600;
    final double cardRadius = 8.r;
    final double trackHeight = isTablet ? 8.h : 10.h;
    final double cornerRadius = isTablet ? 40.r : 50.r;

    return Consumer<RoomTypePerformanceProvider>(
      builder: (context, provider, child) {
        final roomList = provider.roomTypePerformanceList;

        // FIX: Convert percentage value from API (0-100) to decimal (0-1) for progress bar
        final overallValue = (provider.overallPercentage / 100.0).clamp(0.0, 1.0,);

        final isLoading = provider.isLoading;
        final error = provider.errorMessage;

        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                offset: Offset(0, 4),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Title + dropdown ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Room Type Performance',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1C1C1C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 6.h),

              // Loading / error
              if (isLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Center(
                    child: SizedBox(
                      height: 24.h,
                      width: 24.h,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (error != null)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(
                    error,
                    style: TextStyle(color: Colors.redAccent, fontSize:isTablet ? 7.sp : 12.sp),
                  ),
                )
              else
                // content
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 6.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'All Rooms',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Stack(
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    Container(
                                      height: trackHeight,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(
                                          cornerRadius,
                                        ),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: overallValue,
                                      child: Container(
                                        height: trackHeight,
                                        decoration: BoxDecoration(
                                          color: palette.first,
                                          borderRadius: BorderRadius.circular(
                                            cornerRadius,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: palette.first.withOpacity(
                                                0.16,
                                              ),
                                              offset: const Offset(0, 2),
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 5.w),
                              SizedBox(
                                width: 34.w,
                                child: Text(
                                  // FIX: Display the original percentage value directly
                                  '${provider.overallPercentage.toInt()}%',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // room-type rows
                    ...roomList.mapIndexed((index, perf) {
                      // FIX: Convert percentage value from API (0-100) to decimal (0-1) for progress bar
                      final value = (perf.percentage / 100.0).clamp(0.0, 1.0);
                      final color = palette[(index + 1) % palette.length];

                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perf.roomTypeName,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      Container(
                                        height: trackHeight,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(
                                            cornerRadius,
                                          ),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        widthFactor: value,
                                        child: Container(
                                          height: trackHeight,
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(
                                              cornerRadius,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: color.withOpacity(0.16),
                                                offset: const Offset(0, 2),
                                                blurRadius: 6,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 5.w),
                                SizedBox(
                                  width: 34.w,
                                  child: Text(
                                    // FIX: Display the original percentage value directly
                                    '${perf.percentage.toInt()}%',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

extension IndexedIterable<E> on Iterable<E> {
  Iterable<T> mapIndexed<T>(T Function(int index, E e) f) sync* {
    var i = 0;
    for (final e in this) {
      yield f(i++, e);
    }
  }
}
