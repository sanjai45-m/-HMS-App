import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../models/dashboard/get_top_selling_Items_model.dart';
import '../../../providers/dashboard/get_top_selling_item_provider.dart';

class TopSellingItemsCard extends StatefulWidget {
  final bool isTablet;
  const TopSellingItemsCard({super.key, required this.isTablet});

  @override
  State<TopSellingItemsCard> createState() => _TopSellingItemsCardState();
}

class _TopSellingItemsCardState extends State<TopSellingItemsCard> {
  // available periods
  final List<String> _periods = ['Yearly', 'Monthly', 'Weekly'];

  // selected period
  String _selectedPeriod = 'Yearly';

  // colors for different items
  final List<Color> _itemColors = [
    const Color(0xFF6FA85A),
    const Color(0xFFF0A055),
    const Color(0xFF8B9AF6),
    const Color(0xFFE57373),
    const Color(0xFF64B5F6),
    const Color(0xFFBA68C8),
  ];

  @override
  void initState() {
    super.initState();
    // Fetch initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  void _fetchData() {
    final provider = Provider.of<GetTopSellingProvider>(context, listen: false);
    provider.fetchTopSelling(_selectedPeriod.toLowerCase());
  }

  String _formatRevenue(double revenue) {
    if (revenue >= 1000000) {
      return '₹${(revenue / 1000000).toStringAsFixed(1)}M';
    } else if (revenue >= 1000) {
      return '₹${(revenue / 1000).toStringAsFixed(1)}K';
    } else {
      return '₹${revenue.toStringAsFixed(0)}';
    }
  }

  List<String> _splitFoodName(String foodName) {
    final words = foodName.split(' ');
    if (words.length <= 2) {
      return [foodName, ''];
    } else {
      final firstPart = words.sublist(0, (words.length / 2).ceil()).join(' ');
      final secondPart = words.sublist((words.length / 2).ceil()).join(' ');
      return [firstPart, secondPart];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GetTopSellingProvider>(
      builder: (context, provider, child) {
        final isTablet = ScreenUtil().screenWidth > 600;
        final double headerTitleSize = widget.isTablet ? 10.sp : 13.sp;
        final double headerAmountSize = widget.isTablet ? 12.sp : 20.sp;
        final double labelSize = widget.isTablet ? 8.sp : 11.sp;
        final double percentSize = widget.isTablet ? 8.sp : 12.sp;

        // Get top 3 items for display
        final topItems = provider.topSellingItems.take(3).toList();

        return Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header row (title, amount, dropdown)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Top Selling Items',
                        style: TextStyle(
                          fontSize: headerTitleSize,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      if (provider.isLoading)
                        SizedBox(
                          width: 60.w,
                          height: headerAmountSize,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else
                        Text(
                          _formatRevenue(provider.totalRevenue),
                          style: TextStyle(
                            fontSize: headerAmountSize,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                    ],
                  ),
                  // dropdown
                  Container(
                    height: isTablet ? 25.h : 35.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedPeriod,
                            items: _periods
                                .map(
                                  (p) => DropdownMenuItem<String>(
                                    value: p,
                                    child: Text(
                                      p,
                                      style: TextStyle(
                                        fontSize: labelSize,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: provider.isLoading
                                ? null
                                : (val) {
                                    if (val == null) return;
                                    setState(() {
                                      _selectedPeriod = val;
                                    });
                                    _fetchData();
                                  },
                            icon: Icon(
                              Icons.keyboard_arrow_down,
                              size: widget.isTablet ? 12.r : 20.r,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              if (provider.isLoading)
                SizedBox(
                  height: 150.h,
                  child: const Center(child: CircularProgressIndicator()),
                )
              else if (provider.errorMessage != null)
                SizedBox(
                  height: 150.h,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 40.r,
                          color: Colors.red,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          provider.errorMessage!,
                          style: TextStyle(
                            fontSize: labelSize,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),
                        ElevatedButton(
                          onPressed: _fetchData,
                          child: Text(
                            'Retry',
                            style: TextStyle(fontSize: labelSize),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (topItems.isEmpty)
                SizedBox(
                  height: 150.h,
                  child: Center(
                    child: Text(
                      'No data available',
                      style: TextStyle(fontSize: labelSize, color: Colors.grey),
                    ),
                  ),
                )
              else
                // items row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: topItems
                      .asMap()
                      .entries
                      .map(
                        (entry) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            child: _SingleItemColumn(
                              item: entry.value,
                              index: entry.key,
                              isTablet: widget.isTablet,
                              labelSize: labelSize,
                              percentSize: percentSize,
                              itemColors: _itemColors,
                              onSplitFoodName: _splitFoodName,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SingleItemColumn extends StatelessWidget {
  final TopSellingItem item;
  final int index;
  final bool isTablet;
  final double labelSize;
  final double percentSize;
  final List<Color> itemColors;
  final List<String> Function(String) onSplitFoodName;

  const _SingleItemColumn({
    Key? key,
    required this.item,
    required this.index,
    required this.isTablet,
    required this.labelSize,
    required this.percentSize,
    required this.itemColors,
    required this.onSplitFoodName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // sizing
    final double barTotalHeight = isTablet ? 110.h : 120.h;
    final double barWidth = isTablet ? 40.w : 58.w;
    final double innerBarCorner = isTablet ? 8.r : 12.r;
    final double outerCorner = isTablet ? 8.r : 12.r;

    // compute inner height from percentage (clamp 0..100)
    final double percentage = item.percentage.clamp(0, 100).toDouble();
    final double innerHeight = (barTotalHeight - 8.h) * (percentage / 100.0);

    // get color based on index
    final Color itemColor = index < itemColors.length
        ? itemColors[index]
        : itemColors[index % itemColors.length];

    // light background color (same hue, lighter)
    final Color bgColor = itemColor.withOpacity(0.18);
    final Color fillColor = itemColor;

    // split food name for display
    final nameParts = onSplitFoodName(item.foodName);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name (two lines) and percentage
        if (nameParts[0].isNotEmpty)
          Text(
            nameParts[0],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: labelSize,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              height: 1.05,
            ),
          ),
        if (nameParts[1].isNotEmpty)
          Text(
            nameParts[1],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: labelSize,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              height: 1.05,
            ),
          ),
        SizedBox(height: 6.h),
        Text(
          '${percentage.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: percentSize,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8.h),

        // The stacked bars: outer light rounded container + inner filled rounded container bottom-aligned
        SizedBox(
          height: barTotalHeight,
          child: Center(
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // outer "tank"
                Container(
                  width: barWidth,
                  height: barTotalHeight,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(outerCorner),
                  ),
                ),
                Positioned(
                  bottom: 5.h,
                  child: Container(
                    width: barWidth - 10.w,
                    height: innerHeight.clamp(8.h, barTotalHeight - 8.h),
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(innerBarCorner),
                        topRight: Radius.circular(innerBarCorner),
                        bottomLeft: Radius.circular(6.r),
                        bottomRight: Radius.circular(6.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: fillColor.withOpacity(0.12),
                          offset: const Offset(0, 6),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 4.h),
        // Revenue display
        Text(
          '₹${item.revenue.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: labelSize - 1,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
