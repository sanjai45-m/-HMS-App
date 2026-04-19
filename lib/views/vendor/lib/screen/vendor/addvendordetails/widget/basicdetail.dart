import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/addvendordetails/widget/profilefieldrow.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';

Widget BasicDetail(TextEditingController firstname,
    TextEditingController lastname,
    TextEditingController companyName,
    TextEditingController emailaddress,
    TextEditingController mobilenumber,
    TextEditingController website,) {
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
          isRequired: true,
        ),

        ProfileFieldRow(
          icon: 'assets/images/first_name.png',
          label: "Last Name",
          placeholder: "--Enter Last Name--",
          controller: lastname,
        ),
        ProfileFieldRow(
          icon: 'assets/images/first_name.png',
          label: "Company Name",
          placeholder: "--Enter Company Name--",
          controller: companyName,
          isRequired: true,
        ),
        ProfileFieldRow(
          icon: 'assets/images/company.png',
          label: "Email Address",
          placeholder: "--Enter Email Address--",
          controller: emailaddress,
        ),
        ProfileFieldRow(
          icon: 'assets/images/mobile_icon.png',
          label: "Mobile Number",
          placeholder: "--Enter Mobile Number--",
          controller: mobilenumber,
          isRequired: true,
          inputtype: TextInputType.number,
          length: 10,
        ),
        ProfileFieldRow(
          icon: 'assets/images/website_icon.png',
          label: "Website",
          placeholder: "--Enter Website--",
          controller: website,
        ),
      ],
    ),
  );
}
