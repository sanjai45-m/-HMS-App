import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/utils/app_colors.dart';

class AppHeader extends StatelessWidget {
  final String title;

  const AppHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 402.w, // full width per Figma
      height: 106.h, // header height per Figma
      color: AppColors.headerBg, // background color (#FAECE3)
      child: Stack(
        children: [
          Positioned(
            top: 62.93.h,
            left: 22.w,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                width: 33.w,
                height: 35.14.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5.r),
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/Vector.png',
                  width: 6.w,
                  height: 12.h,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Center-aligned title text (e.g., Burger)
          Positioned.fill(
            top: 71.h,
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                  height: 1.0,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
