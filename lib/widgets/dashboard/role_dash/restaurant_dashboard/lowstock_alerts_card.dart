import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';

import '../../../../models/dashboard/restaurant_dashboard_model.dart';

class LowStockAlertsCard extends StatelessWidget {
  final bool isTablet;
  final VoidCallback? onViewAllTap;
  final List<LowStockAlert> lowStockAlerts;

  const LowStockAlertsCard({
    super.key, required this.isTablet, this.onViewAllTap, this.lowStockAlerts = const [],});

  @override
  Widget build(BuildContext context) {
    final items = lowStockAlerts.isNotEmpty
        ? lowStockAlerts
        : <LowStockAlert>[];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Low Stock Alerts',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1C1C1C),
                ),
              ),
              GestureDetector(
                onTap: onViewAllTap,
                child: Text(
                  'View All',
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF000000),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),
          Divider(
            height: 1.h,
            thickness: 1.h,
            color: const Color(0xFFF4F5F4),
          ),
          SizedBox(height: 8.h),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Center(
                child: Text(
                  'No low stock alerts',
                  style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.black54),
                ),
              ),
            )
          else
            Column(
              children: List.generate(
                items.length,
                    (index) => Padding(
                  padding: EdgeInsets.only(bottom: 6.h),
                  child: _buildStockItem(items[index], isTablet),
                ),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildStockItem(LowStockAlert item, bool isTablet) {
    final quantityLeftText = '${item.currentStockKg.toStringAsFixed(2)} Kg Left';
    final lastPurchased = item.lastPurchasedDate.isNotEmpty ? formatShortMonthDate(item.lastPurchasedDate ): '-';
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32.w,
            height: 32.w,
            child: ClipOval(
              child: Container(
                color: const Color(0xFFE9ECEF),
                child: (item.itemImage != null && item.itemImage!.isNotEmpty)
                    ? Image.network(
                  item.itemImage!,
                  fit: BoxFit.cover,
                  width: 32.w,
                  height: 32.w,
                  errorBuilder: (_, __, ___) => Icon(Icons.image, size: 16.w, color: const Color(0xFF6C757D)),
                )
                    : Icon(
                  Icons.image,
                  size: 16.w,
                  color: const Color(0xFF6C757D),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.itemName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1C1C1C),
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Last Purchased : $lastPurchased',
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 9.sp,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFEB5569)),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    quantityLeftText,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 9.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFEB5569),
                    ),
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

class StockItem {
  final String name;
  final String lastPurchased;
  final String quantityLeft;
  final String imagePath;

  StockItem({
    required this.name,
    required this.lastPurchased,
    required this.quantityLeft,
    this.imagePath = '',
  });
}