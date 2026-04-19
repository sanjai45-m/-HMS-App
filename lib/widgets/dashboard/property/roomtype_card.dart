import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../providers/dashboard/room_occupancy_provider.dart';

class RoomTypeBreakdownCard extends StatelessWidget {
  const RoomTypeBreakdownCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<GetRoomOccupancyProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return _buildLoadingState(isTablet);
        }

        if (provider.errorMessage != null) {
          return _buildErrorState(provider.errorMessage!, isTablet);
        }

        if (!provider.hasData()) {
          return _buildEmptyState(isTablet);
        }

        return _buildChart(provider, isTablet);
      },
    );
  }

  Widget _buildChart(GetRoomOccupancyProvider provider, bool isTablet) {
    final data = provider.getRoomTypeBreakdownData();
    final maxY = provider.getMaxYValue();
    final statuses = provider.getAvailableStatuses();

    if (data.isEmpty) {
      return _buildEmptyState(isTablet);
    }

    // Define colors for different statuses
    const colorMap = {
      'clean': Color(0xFF21BF73),
      'occupied': Color(0xFFCE8D3F),
      'dirty': Color(0xFF6C757D),
      'maintenance': Color(0xFF79C2D0),
      'out_of_order': Color(0xFFDC3545),
      'clean_&_available': Color(0xFF21BF73),
    };

    // Fallback colors if we have more statuses than defined
    final fallbackColors = [
      const Color(0xFF21BF73),
      const Color(0xFFCE8D3F),
      const Color(0xFF79C2D0),
      const Color(0xFF6C757D),
      const Color(0xFFDC3545),
      const Color(0xFF6F42C1),
    ];

    BorderRadius topOnlyRadius(double r) => BorderRadius.only(
      topLeft: Radius.circular(r),
      topRight: Radius.circular(r),
    );

    final barGroups = data.asMap().entries.map((entry) {
      final idx = entry.key;
      final item = entry.value;

      final bars = <BarChartRodData>[];
      int colorIndex = 0;

      for (final status in statuses) {
        final statusKey = status.toLowerCase().replaceAll(' ', '_');
        final value = item[statusKey] ?? 0.0;

        final color =
            colorMap[statusKey] ??
            fallbackColors[colorIndex % fallbackColors.length];

        bars.add(
          BarChartRodData(
            toY: value.toDouble(),
            width: 22.w,
            borderRadius: topOnlyRadius(5.r),
            color: color,
          ),
        );

        colorIndex++;
      }

      return BarChartGroupData(x: idx, barsSpace: 6.w, barRods: bars);
    }).toList();

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Room Type Breakdown',
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B4C4F),
            ),
          ),
          SizedBox(height: 18.h),
          SizedBox(
            height: 160.h,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                barGroups: barGroups,
                groupsSpace: 32.w,
                alignment: BarChartAlignment.spaceBetween,
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    axisNameSize: 8.h,
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40.h,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= data.length) return const SizedBox();
                        final label = data[i]['type'] as String;
                        return Padding(
                          padding: EdgeInsets.only(top: 5.h),
                          child: SizedBox(
                            width: 50.w,
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 10.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36.w,
                      interval: _calculateInterval(maxY),
                      getTitlesWidget: (value, meta) {
                        final intVal = value.toInt();
                        if (intVal % _calculateInterval(maxY) != 0 &&
                            intVal != maxY.toInt()) {
                          return const SizedBox();
                        }
                        return Text(
                          intVal.toString(),
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 10.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _calculateInterval(maxY),
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withOpacity(0.15),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBorder: const BorderSide(
                      color: Colors.grey,
                      width: 1,
                    ),
                    tooltipPadding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    tooltipRoundedRadius: 6.r,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final status = statuses[rodIndex];
                      return BarTooltipItem(
                        '$status\n${rod.toY.toStringAsFixed(0)} rooms',
                        TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 10.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
              ),
              swapAnimationDuration: const Duration(milliseconds: 400),
            ),
          ),
          SizedBox(height: 2.h),
          _buildLegend(statuses, colorMap, fallbackColors, isTablet),
        ],
      ),
    );
  }

  Widget _buildLegend(
    List<String> statuses,
    Map<String, Color> colorMap,
    List<Color> fallbackColors,
    bool isTablet,
  ) {
    return Wrap(
      spacing: 18.w,
      runSpacing: 4.h,
      children: statuses.asMap().entries.map((entry) {
        final index = entry.key;
        final status = entry.value;
        final statusKey = status.toLowerCase().replaceAll(' ', '_');
        final color =
            colorMap[statusKey] ??
            fallbackColors[index % fallbackColors.length];

        return _LegendDot(color: color, text: status, isTablet: isTablet);
      }).toList(),
    );
  }

  double _calculateInterval(double maxY) {
    if (maxY <= 20) return 5;
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 200) return 50;
    return 100;
  }

  Widget _buildLoadingState(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Room Type Breakdown',
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B4C4F),
            ),
          ),
          SizedBox(height: 18.h),
          Container(
            height: 180.h,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, bool isTablet) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Room Type Breakdown',
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B4C4F),
            ),
          ),
          SizedBox(height: 18.h),
          Container(
            height: 180.h,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 32.w),
                SizedBox(height: 8.h),
                Text(
                  'Failed to load data',
                  style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Room Type Breakdown',
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B4C4F),
            ),
          ),
          SizedBox(height: 18.h),
          Container(
            height: 180.h,
            alignment: Alignment.center,
            child: Text(
              'No room data available',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;
  final bool isTablet;

  const _LegendDot({
    required this.color,
    required this.text,
    required this.isTablet,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isTablet ? 4.w : 8.w,
          height: isTablet ? 4.w : 8.w,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
