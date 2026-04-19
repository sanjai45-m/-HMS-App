import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class BottomConfirmBar extends StatelessWidget {
  final String buttonText;
  final VoidCallback onPressed;

  const BottomConfirmBar({
    super.key,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;

    return SafeArea(
      top: false,
      child: Container(
        width: 401.w,
        height: isTablet ? 55.h : 82.h,
        padding: EdgeInsets.only(top: isTablet ? 5.h : 10.h, left: 16.w, right: 16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0x1F000000), // ≈ #00000012
              blurRadius: 32,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Center(
          child: GestureDetector(
            onTap: onPressed,
            child: Container(
              width: 354.w,
              height: isTablet ? 30.h : 35.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(5.r),
              ),
              alignment: Alignment.center,
              child: Text(
                buttonText,
                style: GoogleFonts.inter(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}