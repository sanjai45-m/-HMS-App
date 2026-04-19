import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/amenities/update_amenities.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';

import '../../core/utils/helpers.dart';
import '../../models/amenity/amenity_model.dart';

class AmenitiesDetailsScreen extends StatefulWidget {
  final AmenityModel amenity;
  final bool canEditAndDelete;

  const AmenitiesDetailsScreen({
    super.key,
    required this.amenity,
    required this.canEditAndDelete,
  });

  @override
  State<AmenitiesDetailsScreen> createState() => _AmenitiesDetailsScreenState();
}

class _AmenitiesDetailsScreenState extends State<AmenitiesDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final bool isTablet = ScreenUtil().screenWidth > 600;
    print(widget.amenity.createdDate);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(title: widget.amenity.amenityName),
      body: SingleChildScrollView(
        child: Container(
          width: width,
          padding: EdgeInsets.all(width * 0.04),
          color: const Color(0xFFF6F6F6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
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
                        Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  widget.amenity.amenityName,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: Color(0xFF475CB2),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (widget.canEditAndDelete)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  pushFast(
                                    context,
                                    UpdateAmenities(amenity: widget.amenity),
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
                                          color: Color(0xFF475CB2),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: width * 0.03),
                              // GestureDetector(
                              //   onTap: () {
                              //     _showDeleteAmenityBottomSheet(context);
                              //   },
                              //   child: Container(
                              //     padding: EdgeInsets.symmetric(
                              //       vertical: height * 0.006,
                              //       horizontal: width * 0.01,
                              //     ),
                              //     decoration: BoxDecoration(
                              //       color: Color(0xFFFEF3F4),
                              //       borderRadius: BorderRadius.circular(5.r),
                              //     ),
                              //     child: Image.asset(
                              //       'assets/images/delete_icon.png',
                              //       height: isTablet ? 13.h : 15.h,
                              //       width: isTablet ? 12.w : 15.w,
                              //       color: const Color(0xffD11A2A),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                      ],
                    ),
                    SizedBox(height: height * 0.01),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Category
                        const Divider(height: 1, color: Color(0xFFE0E0E0)),
                        SizedBox(height: height * 0.015),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoColumn(
                              context,
                              label: "Description",
                              value:
                                  (widget.amenity.description == null ||
                                      widget.amenity.description!
                                          .trim()
                                          .isEmpty)
                                  ? "N/A"
                                  : widget.amenity.description!,
                            ),

                            // SizedBox(width: 100.w,),
                            // _infoColumn(
                            //   context,
                            //   label: "Amenity Code",
                            //   value: widget.amenity.amenityCode ?? '',
                            // ),
                          ],
                        ),

                        SizedBox(height: 10.h),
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
                                      color: const Color(0xFFDFF2D9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      widget.amenity.status
                                          ? "Active"
                                          : "Inactive",
                                      style: TextStyle(
                                        color: Colors.green,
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
                                value: "${widget.amenity.createdDate}",
                              ),
                            ),
                            SizedBox(width: width * 0.08),
                            Expanded(
                              child: _highlightedInfo(
                                label: "Last Updated On",
                                value: "${widget.amenity.updatedDate}",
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
      if (value.isNotEmpty) {
        DateTime dateTime = DateTime.parse(value);
        formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
      }
    } catch (e) {
      print("Error parsing date in _footerInfo: $e");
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
