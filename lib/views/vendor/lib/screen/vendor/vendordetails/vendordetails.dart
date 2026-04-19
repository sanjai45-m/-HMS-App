import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/card1details.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/card2details.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/card3details.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/headerdetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/subheaderdetails.dart';

import '../vendorscreen.dart';

class MyVendorDetails extends StatefulWidget {
  final Vendor data;
  final bool canEditAndDelete;
  const MyVendorDetails({super.key, required this.data,required this.canEditAndDelete,});

  @override
  State<MyVendorDetails> createState() => _MyVendorDetailsState();
}

class _MyVendorDetailsState extends State<MyVendorDetails> {
  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => VendorScreen()),
          );
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Color(0xFFF4F5F4),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(56.h),
          child: headerdetails(context, title: "Vendor Details", ontap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => VendorScreen()));
          }),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [

              subheaderdetails(context, widget.data, widget.canEditAndDelete,),
              SizedBox(height: isTablet ? 6.h : 10.w),
              card1details(widget.data),
              SizedBox(height: isTablet ? 6.h : 10.w),

             card2details(
                  widget.data),
              SizedBox(height: isTablet ? 6.h : 10.w),

              carddetails(widget.data),
            ],
          ),
        ),
      ),
    );
  }
}
