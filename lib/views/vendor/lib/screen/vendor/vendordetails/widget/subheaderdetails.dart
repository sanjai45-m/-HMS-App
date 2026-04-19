import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/addvendordetails/addvendordetailsscreen.dart';

Widget subheaderdetails(BuildContext context, Vendor data, bool canEditAndDelete) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    height: isTablet ? 40.h : 42.h,
    width: MediaQuery.sizeOf(context).width,
    color: Colors.white,
    child: Stack(
      children: [
        // Top Title
        Positioned(
          left: 18,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Vendor Details',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        // ID text at bottom left
        // Positioned(
        //   left: 20,
        //   bottom: 14,
        //   child: Text(
        //     'ID:AGT-12345',
        //     style: TextStyle(
        //       fontSize: isTablet ? 8.sp : 12.sp,
        //       color: Color(0xFF617589),
        //       fontWeight: FontWeight.w400,
        //     ),
        //   ),
        // ),
        if(canEditAndDelete)
        Positioned(
          top: isTablet ? 8.h : 6.h,
          right: isTablet ? 10.w : 18.w,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Addvendordetailsscreen(data: data,canEditAndDelete: canEditAndDelete,),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xFFECF0FF),
                borderRadius: BorderRadius.circular(5.r),
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/edit_purple.png', width:isTablet ? 10.w :14.w, height: isTablet ? 10.h : 14.h),
                  SizedBox(width: 4.w),
                  Text(
                    "Edit",
                    style: TextStyle(fontSize: isTablet ? 7.sp : 10.sp,fontWeight: FontWeight.w600, color: const Color(0xFF475CB2)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
