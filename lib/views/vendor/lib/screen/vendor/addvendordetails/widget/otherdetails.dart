import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

import 'profilefieldrow.dart';

Widget OtherDetail(
    void Function(bool?)? onChanged,
    bool status,
    TextEditingController openingbalance,
    TextEditingController gstdetails,

    TextEditingController pandetails,
    TextEditingController paymentterms,
    TextEditingController description,
    ) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    width: isTablet ? 340.w : 370.w,
    padding: EdgeInsets.symmetric(vertical: isTablet ? 8.h : 0),
    color: Colors.white,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        ProfileFieldRow(
          icon: 'assets/images/opening_balance.png',
          label: "Opening Balance",
          placeholder: "--Enter Balance--",
          controller: openingbalance,
          inputtype: TextInputType.number,
          isRequired: true,
        ),
        ProfileFieldRow(
          icon: 'assets/images/gst.png',
          label: "GST Number",
          placeholder: "--Enter GST Number--",
          controller: gstdetails,
        ),
        ProfileFieldRow(
          icon: 'assets/images/pan_details.png',
          label: "PAN Details",
          placeholder: "--Enter PAN Details--",
          controller: pandetails,
        ),
        ProfileFieldRow(
          icon: 'assets/images/payment_terms.png',
          label: "Payment Terms",
          placeholder: "--Enter Payment Terms--",
          controller: paymentterms,
        ),
        Container(
          height: 61.h,
          width: 370.w,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: SizedBox(
                  height: isTablet ? 19.h : 22.h,
                  width: isTablet ? 19.w : 22.w,
                  child: Checkbox(
                    side: BorderSide(color: Apptheme.appbarbackgroundcolor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    value: status,
                    splashRadius: 14.r,
                    tristate: false,
                    checkColor: Colors.white,
                    activeColor: Apptheme.appbarbackgroundcolor,
                    onChanged: onChanged,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MSME Registered ?',
                    style: TextStyle(
                      color: Color(0xFF3A3C43),
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'This vendor is MSME Registered',
                    style: TextStyle(
                      color: Color(0xFF6F7176),
                      fontSize: isTablet ? 7.sp : 11.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              'Billing Address',
              style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            height: 100.h,
            width: 350.w,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                maxLines: 5,
                controller: description,
                decoration: InputDecoration(
                  fillColor: Color(0xFFF5F5F5),
                  filled: true,
                  hintText: 'Enter Billing Address',
                  hintStyle: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: Colors.grey,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 8,
                  ),
                ),
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
