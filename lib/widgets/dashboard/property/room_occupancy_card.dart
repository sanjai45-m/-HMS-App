import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../providers/dashboard/room_occupancy_provider.dart';

class OccupancyDistributionCard extends StatefulWidget {
  const OccupancyDistributionCard({super.key});

  @override
  State<OccupancyDistributionCard> createState() =>
      _OccupancyDistributionCardState();
}

class _OccupancyDistributionCardState extends State<OccupancyDistributionCard> {
  int touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  Future<void> _fetchData() async {
    final provider = Provider.of<GetRoomOccupancyProvider>(
      context,
      listen: false,
    );
    if (!provider.hasData()) {
      await provider.fetchRoomOccupancy();
    }
  }

  // Color mapping
  final Map<String, Color> _statusColors = {
    'clean': const Color(0xFF05CD99),
    'occupied': const Color(0xFFDC9D34),
    'maintenance': const Color(0xFF67C7FB),
    'dirty': const Color(0xFFF48179),
    'available': const Color(0xFF05CD99),
    'clean & available': const Color(0xFF05CD99),
  };

  final Color defaultColor = const Color(0xFF9E9E9E); // Default gray color

  Color _getColorForStatus(String status, int index) {
    final normalized = status.trim().toLowerCase();

    if (_statusColors.containsKey(normalized)) {
      return _statusColors[normalized]!;
    }

    for (var entry in _statusColors.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }

    return defaultColor; // Always fallback to default color
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<GetRoomOccupancyProvider>(
      builder: (context, provider, _) {
        if (!provider.hasData()) return _buildEmptyState(isTablet);
        final occupancyData = _buildOccupancyData(provider);
        if (occupancyData.isEmpty) return _buildEmptyState(isTablet);

        occupancyData.sort(
          (a, b) =>
              (b['percentage'] as double).compareTo(a['percentage'] as double),
        );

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
                'Room Occupancy Distribution',
                style: TextStyle(
                  fontSize: isTablet ? 10.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4B4C4F),
                ),
              ),
              SizedBox(height: 16.h),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 160.h,
                    width: 160.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            startDegreeOffset: -90,
                            sectionsSpace: 4,
                            centerSpaceRadius: 45.r,
                            borderData: FlBorderData(show: false),
                            pieTouchData: PieTouchData(
                              touchCallback: (event, response) {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.touchedSection == null) {
                                  setState(() => touchedIndex = -1);
                                  return;
                                }
                                setState(() {
                                  touchedIndex = response
                                      .touchedSection!
                                      .touchedSectionIndex;
                                });
                              },
                            ),
                            sections: _buildSections(occupancyData),
                          ),
                        ),
                        if (touchedIndex != -1 &&
                            touchedIndex < occupancyData.length)
                          Text(
                            '${(occupancyData[touchedIndex]['percentage'] as double).toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.bold,
                              color:
                                  (occupancyData[touchedIndex]['color']
                                      as Color),
                            ),
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${provider.totalRooms ?? 0}',
                                style: TextStyle(
                                  fontSize: isTablet ? 12.sp : 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF4B4C4F),
                                ),
                              ),
                              Text(
                                'Total Rooms',
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 10.sp,
                                  color: const Color(0xFF838387),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: 24.w),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: occupancyData.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final e = entry.value;
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  touchedIndex = (touchedIndex == idx)
                                      ? -1
                                      : idx;
                                });
                              },
                              child: _LegendDot(
                                color: e['color'] as Color,
                                text: e['label'] as String,
                                percentage:
                                    '${(e['percentage'] as double).toStringAsFixed(1)}%',
                                count: (e['count'] as int),
                                isSelected: touchedIndex == idx,
                              ),
                            ),
                          );
                        }).toList(),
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

  List<Map<String, dynamic>> _buildOccupancyData(
    GetRoomOccupancyProvider provider,
  ) {
    final distributions =
        provider.roomOccupancyResponse?.roomOccupancyDistributions ?? [];

    return distributions.asMap().entries.map((entry) {
      final index = entry.key;
      final distribution = entry.value;
      final percentage = (distribution.percentage is num)
          ? (distribution.percentage as num).toDouble()
          : double.tryParse('${distribution.percentage}') ?? 0.0;

      final count = (distribution.count is int)
          ? distribution.count
          : int.tryParse('${distribution.count}') ?? 0;

      return {
        'label': distribution.roomStatus?.toString() ?? 'Unknown',
        'percentage': percentage,
        'count': count,
        'color': _getColorForStatus(
          distribution.roomStatus?.toString() ?? 'Unknown',
          index,
        ),
      };
    }).toList();
  }

  List<PieChartSectionData> _buildSections(List<Map<String, dynamic>> data) {
    return List.generate(data.length, (i) {
      final isTouched = i == touchedIndex;
      final opacity = (touchedIndex == -1 || isTouched) ? 1.0 : 0.3;
      final color = (data[i]['color'] as Color).withOpacity(opacity);

      return PieChartSectionData(
        color: color,
        value: (data[i]['percentage'] as double),
        title: '',
        radius: isTouched ? 35.r : 30.r,
        borderSide: BorderSide(color: Colors.white, width: 2.w),
      );
    });
  }

  Widget _buildEmptyState(bool isTablet) => _buildStateContainer(
    isTablet,
    Icon(Icons.pie_chart_outline, color: Colors.grey, size: 32.sp),
    'No data available',
  );

  Widget _buildStateContainer(bool isTablet, Widget icon, String text) {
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
            'Room Occupancy Distribution',
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4B4C4F),
            ),
          ),
          SizedBox(height: 16.h),
          Center(
            child: Column(
              children: [
                icon,
                SizedBox(height: 8.h),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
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
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;
  final String percentage;
  final int count;
  final bool isSelected;

  const _LegendDot({
    required this.color,
    required this.text,
    required this.percentage,
    required this.count,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: isTablet ? 4.w : 8.w,
          height: isTablet ? 4.w : 8.w,
          margin: EdgeInsets.only(top: 2.h),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: isSelected
                ? Border.all(color: Colors.black26, width: 1.w)
                : null,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Text(
                    percentage,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 11.sp,
                      color: const Color(0xFF838387),
                    ),
                  ),
                  //SizedBox(width: 2.w),
                  // Text(
                  //   '($count rooms)',
                  //   style: TextStyle(
                  //     fontSize: isTablet ? 8.sp : 11.sp,
                  //     color: const Color(0xFF838387),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
