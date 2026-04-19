import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/laundry_service/laundry_vendor/update_laundry_vendor_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/helpers.dart' as NavigationHelper;
import '../../../core/utils/helpers.dart';
import '../../../models/laundry_vendor/laundry_vendor_response_model.dart';
import 'laundry_vendor_main_screen.dart';

class LaundryVendorDetailsScreen extends StatefulWidget {
  final LaundryVendorItem vendorData;
  final bool canEditAndDelete;

  const LaundryVendorDetailsScreen({
    super.key,
    required this.vendorData,
    required this.canEditAndDelete,
  });

  @override
  State<LaundryVendorDetailsScreen> createState() =>
      _LaundryVendorDetailsScreenState();
}

class _LaundryVendorDetailsScreenState
    extends State<LaundryVendorDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(title: widget.vendorData.vendorName),
      body: SingleChildScrollView(
        child: Container(
          width: width,
          padding: EdgeInsets.all(width * 0.04),
          color: const Color(0xFFF6F6F6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: width,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.all(width * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.local_laundry_service,
                                    size: isTablet ? 10.sp : 14.sp,
                                    color: const Color(0xFF475CB2),
                                  ),
                                  SizedBox(width: width * 0.01),
                                  Text(
                                    widget.vendorData.vendorName,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF475CB2),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (widget.canEditAndDelete)
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                pushFast(
                                  context,
                                  UpdateLaundryVendorScreen(
                                    vendorData: widget.vendorData,
                                  ),
                                  ms: 100,
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: width * 0.025,
                                  vertical: height * 0.006,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECF0FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      "assets/images/edit_purple.png",
                                      height: isTablet ? 12.h : 15.h,
                                      width: isTablet ? 12.w : 15.w,
                                    ),
                                    SizedBox(width: width * 0.01),
                                    Text(
                                      "Edit",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF475CB2),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.01),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1, color: Color(0xFFE0E0E0)),
                        SizedBox(height: height * 0.015),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _infoColumn(
                              context,
                              label: "Contact Person",
                              value: widget.vendorData.contactPerson,
                            ),

                            _infoColumn(
                              context,
                              label: "Mobile Number",
                              value: widget.vendorData.mobileNumber,
                            ),

                            SizedBox(height: height * 0.015),
                          ],
                        ),
                        SizedBox(height: height * 0.015),

                        Row(children: []),
                        _infoColumn(
                          context,
                          label: "Email",
                          value: widget.vendorData.email.isNotEmpty
                              ? widget.vendorData.email
                              : "N/A",
                        ),

                        SizedBox(height: height * 0.015),

                        _infoColumn(
                          context,
                          label: "Address",
                          value: widget.vendorData.address.isNotEmpty
                              ? widget.vendorData.address
                              : "N/A",
                        ),

                        SizedBox(height: height * 0.015),

                        _infoColumn(
                          context,
                          label: "GST Number",
                          value: widget.vendorData.gstNumber.isNotEmpty
                              ? widget.vendorData.gstNumber
                              : "N/A",
                        ),

                        SizedBox(height: height * 0.02),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Status",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  SizedBox(height: height * 0.004),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width * 0.03,
                                      vertical: height * 0.003,
                                    ),
                                    decoration: BoxDecoration(
                                      color: widget.vendorData.status
                                          ? const Color(0xFFDFF2D9)
                                          : const Color(0xFFFEF3F4),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      widget.vendorData.status
                                          ? "Active"
                                          : "Inactive",
                                      style: TextStyle(
                                        color: widget.vendorData.status
                                            ? Colors.green
                                            : const Color(0xffD11A2A),
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: height * 0.02),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _highlightedInfo(
                                label: "Created On",
                                value: widget.vendorData.createdDate.toString(),
                              ),
                            ),
                            SizedBox(width: width * 0.08),
                            Expanded(
                              child: _highlightedInfo(
                                label: "Last Updated On",
                                value: widget.vendorData.createdDate.toString(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        title: Text(
          'Delete Vendor',
          style: TextStyle(
            fontSize: isTablet ? 9.sp : 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${widget.vendorData.vendorName}"? This action cannot be undone.',
          style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteVendor(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
            child: Text(
              'Delete',
              style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteVendor(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Vendor deleted successfully'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );

    Future.delayed(const Duration(milliseconds: 500), () {
      NavigationHelper.pushReplacementFast(
        context,
        const LaundryVendorMainScreen(),
      );
    });
  }
}

Widget _infoColumn(
  BuildContext context, {
  required String label,
  required String value,
}) {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          color: Colors.black54,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    ],
  );
}

class _highlightedInfo extends StatelessWidget {
  final String label;
  final String value;
  const _highlightedInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    String formattedDate = 'N/A';
    try {
      if (value.isNotEmpty && value != "null") {
        DateTime dateTime = DateTime.parse(value);
        formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
      }
    } catch (e) {
      print("Error parsing date in _highlightedInfo: $e");
    }
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "$label ",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          formattedDate,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
