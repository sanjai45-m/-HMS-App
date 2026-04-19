// Updated HotelRoomRateCard.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HotelRoomRateCard extends StatelessWidget {
  final String roomType;
  final String basePrice;
  final String discount;
  final String price;
  final bool isTablet;

  const HotelRoomRateCard({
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
      height: isTablet ? 75.h : 90.h,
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
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/room_blue.png',
                height: isTablet ? 12.h : 14.h,
                width: isTablet ? 12.w : 14.w,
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
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      basePrice,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3A3A3A),
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),

          // Discount Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/discount.png',
                height: isTablet ? 12.h : 14.h,
                width: isTablet ? 12.w : 14.w,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      discount,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF6B6E7B),
                        height: 1.0,
                      ),
                    ),
                    Text(
                      "Inclusive of all taxes",
                      style: TextStyle(
                        color: Color(0xFFEB5569),
                        fontSize: isTablet ? 7.sp : 10.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Spacer(),

          // Price Row
          Container(
            width: double.infinity,
            height: isTablet ? 20.h : 25.h,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(5.r),
                bottomRight: Radius.circular(5.r),
              ),
              border: const Border(
                top: BorderSide(color: Color(0xFFEBEBEB), width: 1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      "Final Rate : ",
                      style: TextStyle(
                        color: Color(0xFF6B6E7B),
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                    ),
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 6.w),
                Image.asset(
                  'assets/images/greenarrow.png',
                  height: isTablet ? 14.h : 16.h,
                  width: isTablet ? 14.w : 16.w,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
