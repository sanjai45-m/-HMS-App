import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'profilefieldrow.dart';

Widget contactdetails(
    TextEditingController firstname,
    TextEditingController lastname,
    TextEditingController mobilenumber,
    ) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    width: isTablet ? 340.w : 370.w,
    padding: EdgeInsets.symmetric(vertical: isTablet ? 8.h : 0),
    color: Colors.white,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProfileFieldRow(
          icon: 'assets/images/first_name.png',
          label: "First Name",
          placeholder: "--Enter First Name--",
          controller: firstname,
        ),
        ProfileFieldRow(
          icon: 'assets/images/first_name.png',
          label: "Last Name",
          placeholder: "--Enter Last Name--",
          controller: lastname,
        ),
        ProfileFieldRow(
          icon: 'assets/images/mobile_icon.png',
          label: "Mobile Number",
          placeholder: "--Enter Mobile Number--",
          controller: mobilenumber,
          length: 10,
          inputtype: TextInputType.number,

        ),
      ],
    ),
  );
}
