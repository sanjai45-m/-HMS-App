import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/detailsfield.dart';

import '../../../../theme/apptheme.dart';

Widget card1details(Vendor data) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Padding(
    padding: EdgeInsets.only(left: 15.w, right: 15.w),
    child: Container(
      height: isTablet ? 200.h : 210.h,

      width: isTablet ? 340.w : 368.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 8.h : 0,
        horizontal: isTablet ? 8.w : 0,
      ),
      child: Column(
        mainAxisSize: isTablet ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10.h),

          Row(
            children: [
              SizedBox(width: 5.w),
              Container(
                height: isTablet ? 32.h : 46.h,
                width: isTablet ? 32.h : 46.h,
                decoration: BoxDecoration(
                  color: Color(0x1A137FEC),
                  borderRadius: BorderRadius.circular(28.r),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/images/Icon.png',
                    height: isTablet ? 16.h : 26.h,
                    width: isTablet ? 14.w : 22.w,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${data.companyName}',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Color(0xFF111418),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${data.firstName + " " + data.lastName}',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Color(0xFF111418),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: isTablet ? 16.h : 24.h,
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 8.w : 12.w,
                ),
                decoration: BoxDecoration(
                  color: data.status == true
                      ? Color(0xFFF4FFF1)
                      : Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: data.status == true
                        ? Color(0xFFD7F2CD)
                        : Color(0xFFF2CDCD),
                  ),
                ),
                child: Center(
                  child: Text(
                    '${data.status == true ? 'Active' : 'Inactive'}',
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 10.sp,
                      color: data.status == true
                          ? Apptheme.appbarbackgroundcolor
                          : Color(0xFFEB3B3B),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 20.w),
            ],
          ),
          Divider(
            color: Color(0xFFDDDDDD),
            thickness: 1,
            indent: 15,
            endIndent: 30,
          ),
          SizedBox(height: 10.h),

          /// Row: Contact Person + Mobile
          Row(
            children: [
              SizedBox(width: 5.w),
              Expanded(
                child: detailsfield(
                  'Mobile',
                  data.primaryPhone == null
                      ? ''
                      : '+91 ${data.primaryPhone.toString()}',
                  icon: Icons.phone_outlined,
                ),
              ),
              SizedBox(width: 20.w),
            ],
          ),

          SizedBox(height: 5.h),

          /// Row: Mail
          Row(
            children: [
              SizedBox(width: 5.w),
              Expanded(
                child: detailsfield(
                  'Email',
                  (data.primaryEmail == null || data.primaryEmail!.isEmpty)
                      ? 'NA'
                      : data.primaryEmail!,                  icon: Icons.mail_outline,
                ),
              ),
              SizedBox(width: 20.w),
            ],
          ),

          SizedBox(height: 5.h),

          /// Row: Website
          Row(
            children: [
              SizedBox(width: 5.w),
              Image.asset(
                'assets/images/website_icon.png',
                height: isTablet ? 17.h : 20.h,
                width: isTablet ? 17.w : 20.w,
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Website',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      (data.webSite == null || data.webSite!.isEmpty)
                          ? 'NA'
                          : data.webSite!,                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 20.w),
            ],
          ),
        ],
      ),
    ),
  );
}
