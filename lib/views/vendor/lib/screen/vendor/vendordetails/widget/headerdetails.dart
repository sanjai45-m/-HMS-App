import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

Widget headerdetails(
    BuildContext context, {
      String? title,
      Widget? subwidget,
      void Function()? ontap,
      bool? isSearching,
      TextEditingController? searchcontroller,
      Function(String)? searchcallback,
    }) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    height: isTablet ? 70.h : 80.h,
    width: MediaQuery.sizeOf(context).width,
    color: Apptheme.appbarbackgroundcolor,
    child: Padding(
      padding: isTablet
          ? EdgeInsets.only(
              top: 25.h,
              left: 12.w,
              right: 12.w,
              bottom: 5.h,
            )
          : EdgeInsets.only(top: 50.0, left: 15.0, right: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: ontap,
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: isSearching == true
                ? Container(
                    key: const ValueKey('search'),
                    height: isTablet ? 26.h : 25.h,
                    margin: EdgeInsets.symmetric(
                      horizontal: 10.w,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(
                        8.r,
                      ),
                    ),
                    child: TextField(
                      controller: searchcontroller,
                      autofocus: true,
                      cursorColor: Colors.white,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: "Search Vendor...",
                        hintStyle: TextStyle(
                          color: Colors.white70,
                          fontSize: isTablet ? 7.sp : 11.sp,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: isTablet ? 8.h : 4.h,
                        ),
                      ),
                      onChanged: (value) {
                        if (searchcallback != null) searchcallback!(value);
                      },
                    ),
                  )
                : Text(
                    title ?? "",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
          if (subwidget != null)
            SizedBox(height: isTablet ? 20.h : 26.h, width: isTablet ? 20.w : 26.w, child: subwidget),
        ],
      ),
    ),
  );
}
