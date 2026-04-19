import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'update_organisation_screen.dart';

class OrganisationDetailScreen extends StatelessWidget {
  final String name;
  final String type;
  final String image;
  final String email;
  final String mobile;
  final String website;
  final String databaseName;
  final String startDate;
  final String endDate;
  final String createdOn;
  final String updatedOn;
  final int organizationId;
  final int roomCount;
  final int branchCount;
  final int userCount;
  final bool status;
  final String socialMediaLink;
  final bool canEditAndDelete;

  const OrganisationDetailScreen({
    super.key,
    required this.name,
    required this.type,
    required this.image,
    required this.email,
    required this.mobile,
    required this.databaseName,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdOn,
    required this.updatedOn,
    required this.organizationId,
    required this.roomCount,
    required this.branchCount,
    required this.userCount,
    required this.socialMediaLink,
    required this.website,
    this.canEditAndDelete = false,
  });

  Color get _statusBg =>
      status == true ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);

  Color get _statusBorder =>
      status == true ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);

  Color get _statusText =>
      status == true ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);

  Widget _fixedImage(String imgPath, bool isTablet) {
    ImageProvider provider;

    try {
      if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
        provider = NetworkImage(imgPath.trim());
      }
      else if (imgPath.startsWith('file://') ||
          imgPath.startsWith('/') ||
          imgPath.contains(Platform.pathSeparator)) {
        final file = File(imgPath.replaceFirst('file://', ''));
        if (file.existsSync()) {
          provider = FileImage(file);
        } else {
          provider = NetworkImage(
            '${BaseUrl.imageUrl}${imgPath.replaceFirst('file://', '')}'.trim(),
          );
        }
      }
      else if (imgPath.startsWith('data:image')) {
        provider = MemoryImage(base64Decode(imgPath.split(',').last));
      }
      else {
        provider = AssetImage(
          imgPath.isNotEmpty
              ? imgPath
              : "assets/images/organize_sample_hotelcard.png",
        );
      }
    } catch (e) {
      print('Error loading image: $e');
      provider = const AssetImage(
        "assets/images/organize_sample_hotelcard.png",
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(isTablet ? 12.r : 8.r),
      child: Image(
        image: provider,
        width: isTablet ? 35.w : 54.w,
        height: isTablet ? 35.h : 54.h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: isTablet ? 35.w : 54.w,
            height: isTablet ? 35.h : 54.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
              color: Colors.grey[200],
            ),
            child: Icon(Icons.business, color: Colors.grey[400]),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: isTablet ? 35.w : 54.w,
            height: isTablet ? 35.h : 54.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
              color: Colors.grey[200],
            ),
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('request');
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        final double pad = isTablet ? 30.w : 16.w;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(
            title: "Organization Details",
            onBack: () => Navigator.pop(context),
          ),
          body: SingleChildScrollView(
            child: Container(
              color: Colors.white,
              width: double.infinity,
              padding: EdgeInsets.only(bottom: 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, isTablet ? 8.h : 16.h, pad, isTablet ? 5.h : 10.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF121319),
                          ),
                        ),
                        if (canEditAndDelete)
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UpdateOrganisationScreen(
                                  name: name,
                                  type: type,
                                  website: website,
                                  phone: mobile,
                                  email: email,
                                  databaseName: databaseName,
                                  startDate: startDate,
                                  endDate: endDate,
                                  imagePath: image.isNotEmpty
                                      ? image
                                      : "assets/images/organize_sample_hotelcard.png",
                                  organizationId: organizationId,
                                  roomCount: roomCount,
                                  branchCount: branchCount,
                                  userCount: userCount,
                                  status: status,
                                  socialMediaLink: socialMediaLink,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 8.w : 10.w,
                              vertical: isTablet ? 4.h : 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FF),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/images/edit.png',
                                  width: isTablet ? 10.w : 14.w,
                                  height: isTablet ? 10.h : 14.h,
                                  color: const Color(0xFF4260BA),
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  "Edit",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF4260BA),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(
                    color: const Color(0xFFE0E0E0),
                    thickness: 1,
                    height: 1,
                  ),
                  SizedBox(height: isTablet ? 8.h : 16.h),

                  // Image and Type
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fixedImage(image, isTablet),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF303030),
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/organize_icon.png",
                                  width: isTablet ? 9.w : 12.w,
                                  height: isTablet ? 9.h : 12.h,
                                  color: const Color(0xFFE85829),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  type,
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isTablet ? 12.h : 24.h),

                  _sectionTitle("Email Address", pad, isTablet),
                  _infoText(email, pad, isTablet),
                  SizedBox(height: isTablet ? 8.h : 16.h),
                  _sectionTitle("Mobile Number", pad, isTablet),
                  _infoText(mobile, pad, isTablet),
                  SizedBox(height: isTablet ? 8.h : 16.h),


                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle(
                                "Start Date",
                                0,
                                isTablet,
                                noPadding: true,
                              ),
                              SizedBox(height: 6.h),
                              _dateChip(
                                startDate,
                                const Color(0xFFE0F7FA),
                                const Color(0xFF006064),
                                isTablet,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 20.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle(
                                "End date",
                                0,
                                isTablet,
                                noPadding: true,
                              ),
                              SizedBox(height: 6.h),
                              _dateChip(
                                endDate,
                                const Color(0xFFFFFDE7),
                                const Color(0xFFF57F17),
                                isTablet,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isTablet ? 10.h : 20.h),

                  _sectionTitle("Status", pad, isTablet),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: pad,
                      vertical: 6.h,
                    ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: _statusBg,
                        borderRadius: BorderRadius.circular(5.r),
                        border: Border.all(color: _statusBorder),
                      ),
                      child: Text(
                        status == true ? 'Active' : 'InActive',
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: _statusText,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: isTablet ? 10.h : 20.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: Row(
                      children: [
                        Expanded(
                          child: _footerInfo("Created On", createdOn, isTablet),
                        ),
                        SizedBox(width: 20.w),
                        Expanded(
                          child: _footerInfo(
                            "Last Updated On",
                            updatedOn,
                            isTablet,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(
    String title,
    double pad,
    bool isTablet, {
    bool noPadding = false,
  }) {
    return Padding(
      padding: noPadding
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: pad),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 13.sp,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _infoText(String text, double pad, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 14.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF121319),
        ),
      ),
    );
  }

  Widget _dateChip(String date, Color bg, Color text, bool isTablet) {
    DateTime dateTime = DateTime.parse(date);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Text(
        DateFormat('dd MMM yyyy').format(dateTime),
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _footerInfo(String label, String date, bool isTablet) {
    String formattedDate = 'N/A';
    try {
      if (date.isNotEmpty) {
        DateTime dateTime = DateTime.parse(date);
        formattedDate = DateFormat('dd MMM yyyy').format(dateTime);
      }
    } catch (e) {
      print("Error parsing date in _footerInfo: $e");
    }    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 13.sp,
            color: const Color(0xFF6B7280),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          formattedDate,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF121319),
          ),
        ),
      ],
    );
  }
}
