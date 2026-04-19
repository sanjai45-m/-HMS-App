import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../models/dashboard/monthly_revenue_model.dart';
import '../../providers/dashboard/monthly_revenue_provider.dart';

class RevenueChartSection extends StatefulWidget {
  final bool isTablet;

  const RevenueChartSection({super.key, required this.isTablet});

  @override
  State<RevenueChartSection> createState() => _RevenueChartSectionState();
}

class _RevenueChartSectionState extends State<RevenueChartSection> {
  // --- Year filter state ---
  final List<int> years = [2023, 2024, 2025];
  int selectedYear = 2025;

  final List<String> months = [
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

  @override
  void initState() {
    super.initState();
    // Fetch initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchRevenueData();
    });
  }

  void _fetchRevenueData() {
    final provider = Provider.of<GetMonthlyRevenueProvider>(
      context,
      listen: false,
    );
    provider.fetchMonthlyRevenue(selectedYear);
  }

  void _onYearChanged(int? year) {
    if (year == null) return;
    setState(() {
      selectedYear = year;
    });
    _fetchRevenueData();
  }

  // Helper method to get revenue for a specific month from provider data
  double _getRevenueForMonth(List<MonthlyRevenueModel> revenueData, int month) {
    try {
      final monthlyData = revenueData.firstWhere(
        (data) =>
            data.month == month + 1, // API uses 1-12, we need 0-11 for indexing
        orElse: () => MonthlyRevenueModel(month: month + 1, revenue: 0.0),
      );
      return monthlyData.revenue;
    } catch (e) {
      return 0.0;
    }
  }

  // Check if we have any data (including zero revenue data)
  bool _hasData(List<MonthlyRevenueModel> revenueData) {
    return revenueData.isNotEmpty;
  }

  // Check if all revenue values are zero
  bool _allRevenueZero(List<MonthlyRevenueModel> revenueData) {
    if (revenueData.isEmpty) return false;
    return revenueData.every((data) => data.revenue == 0);
  }

  // Calculate max Y value for chart scaling
  double _calculateMaxY(List<MonthlyRevenueModel> revenueData) {
    if (revenueData.isEmpty) return 10000; // Default max if no data

    double maxRevenue = revenueData
        .map((data) => data.revenue)
        .reduce((a, b) => a > b ? a : b);

    // If all revenue is zero, set a reasonable default max
    if (maxRevenue == 0) return 10000;

    // Round up to nearest 5000 for better chart scaling
    return (maxRevenue * 1.2).ceilToDouble() + 5000;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GetMonthlyRevenueProvider>(
      builder: (context, provider, child) {
        final monthlyRevenue = provider.monthlyRevenue;
        final totalRevenue = provider.totalRevenue;
        final isLoading = provider.isLoading;
        final errorMessage = provider.errorMessage;

        final hasData = _hasData(monthlyRevenue);
        final allZero = _allRevenueZero(monthlyRevenue);

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row with Year Dropdown at right
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Revenue',
                        style: TextStyle(
                          fontSize: widget.isTablet ? 10.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '₹${totalRevenue.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: widget.isTablet ? 12.sp : 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      if (allZero)
                        Padding(
                          padding: EdgeInsets.only(top: 2.h),
                          child: Text(
                            'No revenue recorded',
                            style: TextStyle(
                              fontSize: widget.isTablet ? 7.sp : 10.sp,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      if (isLoading)
                        Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: SizedBox(
                            width: widget.isTablet ? 60.w : 80.w,
                            child: LinearProgressIndicator(
                              backgroundColor: Colors.grey[300],
                              color: const Color(0xFF75985E),
                              minHeight: 2.h,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Year dropdown
                  Container(
                    height: widget.isTablet ? 22.h : 28.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(5.r),
                      color: Colors.white,
                    ),
                    child: DropdownButton<int>(
                      value: selectedYear,
                      items: years.map((year) {
                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text(
                            year.toString(),
                            style: TextStyle(
                              fontSize: widget.isTablet ? 8.sp : 12.sp,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: isLoading ? null : _onYearChanged,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.keyboard_arrow_down, size: 18),
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              // Error message
              if (errorMessage != null && !isLoading)
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text(
                    errorMessage,
                    style: TextStyle(
                      fontSize: widget.isTablet ? 8.sp : 12.sp,
                      color: Colors.red,
                    ),
                  ),
                ),

              // Bar Chart or Empty State
              SizedBox(
                height: widget.isTablet ? 130.h : 130.h,
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF75985E),
                        ),
                      )
                    : !hasData
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bar_chart,
                              size: widget.isTablet ? 24.sp : 32.sp,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'No revenue data available',
                              style: TextStyle(
                                fontSize: widget.isTablet ? 8.sp : 12.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : BarChart(
                        BarChartData(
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
                            show: true,
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: widget.isTablet ? 30 : 30,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index >= 0 && index < months.length) {
                                    return Padding(
                                      padding: EdgeInsets.only(top: 6.h),
                                      child: Text(
                                        months[index],
                                        style: TextStyle(
                                          fontSize: widget.isTablet
                                              ? 8.sp
                                              : 10.sp,
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: _calculateMaxY(monthlyRevenue) > 20000
                                    ? 10000
                                    : 5000,
                                reservedSize: widget.isTablet ? 30 : 40,
                                getTitlesWidget: (value, meta) {
                                  if (value %
                                          (_calculateMaxY(monthlyRevenue) >
                                                  20000
                                              ? 10000
                                              : 5000) ==
                                      0) {
                                    final displayValue = value >= 1000
                                        ? '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}k'
                                        : value.toStringAsFixed(0);
                                    return Text(
                                      displayValue,
                                      style: TextStyle(
                                        fontSize: widget.isTablet
                                            ? 8.sp
                                            : 10.sp,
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
                          barGroups: List.generate(12, (index) {
                            final revenue = _getRevenueForMonth(
                              monthlyRevenue,
                              index,
                            );
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: revenue,
                                  width: widget.isTablet ? 15.w : 19.w,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(5.r),
                                    topRight: Radius.circular(5.r),
                                    bottomLeft: const Radius.circular(0),
                                    bottomRight: const Radius.circular(0),
                                  ),
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(
                                        0xFF75985E,
                                      ).withOpacity(revenue > 0 ? 0.8 : 0.4),
                                      const Color(
                                        0xFF75985E,
                                      ).withOpacity(revenue > 0 ? 1.0 : 0.6),
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                ),
                              ],
                            );
                          }),
                          maxY: _calculateMaxY(monthlyRevenue),
                          minY: 0,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
