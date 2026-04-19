import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../stay_view/stay_view_ui.dart';

class RoomAvailabilityCard extends StatelessWidget {
  final String roomType;
  final String basePrice;
  final String discount;
  final String price;
  final bool isTablet;

  const RoomAvailabilityCard({
    super.key,
    required this.roomType,
    required this.basePrice,
    required this.discount,
    required this.price,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height:isTablet ? 45.h : 60.h,
      margin: EdgeInsets.symmetric(horizontal: 1.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical:isTablet ? 5.h :  10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/room_blue.png',
                width: isTablet ? 10.w : 14.w,
                height: isTablet ? 10.h : 14.h,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      roomType.length > 20
                          ? '${roomType.substring(0, 20)}...'
                          : roomType,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: isTablet ? 9.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      "Room Availability",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 11.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF8697AE),
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Discount Row
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  basePrice,
                  style: TextStyle(
                    fontSize: isTablet ? 9.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B6E7B),
                    height: 1.0,
                  ),
                ),
                CustomPaint(
                  painter: PartialLeftBorderPainter(
                    color: const Color(0xFF1FA155),
                    strokeWidth: 1.2,
                    borderRadius: 5,
                  ),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 1, horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/greenarrow.png',
                          width: isTablet ? 10.w : 14.w,
                          height: isTablet ? 10.h : 14.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          discount,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 10.sp : 14.sp,
                            color: Colors.black,
                          ),
                        ),
                      ],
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
