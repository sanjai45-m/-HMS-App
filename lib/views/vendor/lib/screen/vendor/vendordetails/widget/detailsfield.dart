import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

Widget detailsfield(
    String title,
    String subtitle, {
      String? image,
      IconData? icon,
      double? widthsegment,
      double? heightsegment,
    }) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      /// ICON (aligned at the edge)
      if (icon != null || image !=null)
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child:image!=null?
          Image.asset(
            image,
            width: isTablet ? 15.sp : 18.sp,
            height: isTablet ? 15.sp : 18.sp,
          ):
          Icon(
            icon,
            size: isTablet ? 15.sp : 18.sp,
            color: Apptheme.iconbackgroundcolor,
          ),
        ),

      /// Spacing ONLY if icon exists
      if (icon != null || image !=null) SizedBox(width: 6.w),

      /// TEXT COLUMN (also at the left edge)
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          SizedBox(
            height: heightsegment!=null?heightsegment:null ,
            width: widthsegment != null ? widthsegment : null,
            child: Text(
              subtitle == null || subtitle.isEmpty ? 'NA' : subtitle,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.black,
                overflow: TextOverflow.visible,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
