import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/detailsfield.dart';

import '../../../../theme/apptheme.dart';

Widget card2details(Vendor data) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Padding(
    padding: EdgeInsets.only(left: 15.w, right: 15.w),
    child: Container(
      height: isTablet?
         100.h
         : 99.h
          ,

      width: isTablet ? 340.w : 368.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.symmetric(vertical: isTablet ? 8.h : 0, horizontal: isTablet ? 8.w : 0),
      child: Column(
        mainAxisSize: isTablet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10.h),

          Row(
            children: [
              SizedBox(width: 5.w),
              Expanded(
                child: detailsfield(
                  'Contact Person',
                  (data.contactPerson==null || data.contactPerson!.isEmpty)?'NA':data.contactPerson!,
                  icon: Icons.person_outlined,
                ),
              ),
              SizedBox(width: 20.w),
            ],
          )
             ,

          SizedBox(height: 5.h),

           Row(
            children: [
              SizedBox(width: 5.w),
              Expanded(
                child: detailsfield(
                  'Mobile',
                  (data.contactPersonPhone == null || data.contactPersonPhone==0)
                      ? 'NA'
                      : '+91 ${data.contactPersonPhone}',
                  icon: Icons.phone_android_outlined,
                ),
              ),
              SizedBox(width: 20.w),
            ],
          )
             ,

          SizedBox(height: 5.h),
        ],
      ),
    ),
  );
}
