import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ExpenseCard extends StatelessWidget {
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final String amount;
  final bool isFirstCard;

  const ExpenseCard({
    super.key,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.isFirstCard = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60.h,
      margin: EdgeInsets.only(
        top: isFirstCard ? 6.h : 0,
        bottom: 8.h,
      ),
      // ⬇️ minimal padding: icon and arrow hug the edges closely
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
            blurRadius: 25,
          ),
          if (isFirstCard)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              offset: const Offset(0, -2),
              blurRadius: 10,
            ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 🔹 Left section (circle + texts)
          Row(
            children: [
              // 🟢 Circle icon
              Container(
                width: 30.w,
                height: 30.h,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                padding: EdgeInsets.all(8.w),
                child: Center(
                  child: Image.asset(
                    'assets/images/hotel.png',
                    width: 20.w,
                    height: 20.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              // 🧾 Text block
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      textStyle: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        height: 1.0,
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          textStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF6B6E7B),
                            height: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // 🔹 Right section (₹ + arrow)
          Row(
            children: [
              Text(
                "₹ $amount",
                style: GoogleFonts.inter(
                  textStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    height: 1.0,
                  ),
                ),
              ),
              SizedBox(width: 4.w), // tighter gap
              Container(
                width: 22.w,
                height: 22.h,
                decoration: const BoxDecoration(
                  color: Color(0xFFEB8080),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_outward,
                  color: Colors.white,
                  size: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}