import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RevenueByCategorySection extends StatelessWidget {
  final bool isTablet;

  RevenueByCategorySection({super.key, required this.isTablet});

  final List<String> categories = [
    "Starters",
    "Main Course",
    "Beverages",
    "Desserts",
    "Drinks",
  ];

  final List<double> revenueValues = [
    6500,
    13000,
    6000,
    18500,
    9000,
  ];

  double get maxY {
    final maxValue = revenueValues.reduce((a, b) => a > b ? a : b);
    return (maxValue * 1.3);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Revenue by Category",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 10.h),

          SizedBox(
            height: isTablet ? 180.h : 180.h,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey[300], strokeWidth: 1),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.grey[300]!),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= categories.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 8.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),

                  /// Left Axis (Y labels)
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      interval: 5000,
                      getTitlesWidget: (value, meta) {
                        if (value % 5000 == 0) {
                          return Text(
                            value >= 1000
                                ? '${(value / 1000).toStringAsFixed(0)}k'
                                : value.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),

                /// Bar Groups
                barGroups: List.generate(categories.length, (index) {
                  final revenue = revenueValues[index];
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: revenue,
                        width: isTablet ? 20.w : 25.w,
                        borderRadius: BorderRadius.circular(8.r),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            const Color(0xFF75985E).withOpacity(0.9),
                            const Color(0xFF75985E).withOpacity(0.5),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}