
 import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/detailsfield.dart';

Widget billingAddress(String title,String subtitle){
  return Container(
    width: 310.w,
    child: detailsfield(title, subtitle,widthsegment:310.w,heightsegment: 40.h),
  );
}
