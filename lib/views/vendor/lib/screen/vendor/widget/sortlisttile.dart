import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

Widget sortlisttile(
    void Function()? onTap,
    String title,
    String subtitle,
    String subtitle2,
    bool _isclicked,
    bool _isfilterclicked,
    void Function()? isFilteredTap,
    ) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return GestureDetector(
    onTap: _isclicked == true ? isFilteredTap : onTap,
    child: Container(
      height: isTablet ? 28.h : 33.h,
      width: isTablet ? 300.w : 370.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: _isclicked == true
            ? Border.all(color: Color(0xFF75985E))
            : Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ),
          Spacer(),
          _isclicked == true
              ? Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _isfilterclicked == true ? subtitle2 : subtitle,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF90929E),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 2.0),
                child: _isfilterclicked == true
                    ? Icon(
                  Icons.arrow_downward_sharp,
                  size: isTablet ? 10.sp : 14.sp,
                  color: Apptheme.appbarbackgroundcolor,
                )
                    : Icon(
                  Icons.arrow_upward_sharp,
                  size: isTablet ? 10.sp : 14.sp,
                  color: Apptheme.appbarbackgroundcolor,
                ),
              ),
            ],
          )
              : Container(),
        ],
      ),
    ),
  );
}
