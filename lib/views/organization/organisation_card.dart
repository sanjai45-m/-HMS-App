import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'organisation_model.dart';
import 'organisation_detail_screen.dart';

class OrganisationCard extends StatelessWidget {
  final OrganizationModel data;
  const OrganisationCard({super.key, required this.data});

  Color get _statusBg => (data.status == true || data.status == "Active")
      ? const Color(0xFFE8FBEA)
      : const Color(0xFFFFEAEA);

  Color get _statusBorder => (data.status == true || data.status == "Active")
      ? const Color(0xFFB2E3B6)
      : const Color(0xFFFFC0C0);

  Color get _statusText => (data.status == true || data.status == "Active")
      ? const Color(0xFF1FA155)
      : const Color(0xFFD32F2F);

  String? _getValidImageUrl() {
    try {
      final img = data.hotelLogo ?? '';

      if (img.isEmpty) {
        return null;
      }

      final uri = Uri.tryParse(img);
      if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
        return img;
      }

      if (img.startsWith('/') ||
          img.contains(':\\') ||
          img.startsWith('file://')) {
        final cleanPath = img.replaceFirst('file://', '').replaceFirst('/', '');
        return '${BaseUrl.imageUrl}/$cleanPath';
      }

      return '${BaseUrl.imageUrl}/$img';
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizing) {
        final bool isTablet =
            sizing.deviceScreenType == DeviceScreenType.tablet;

        final double imageSize = isTablet ? 60.w : 65.w;
        final double titleSize = isTablet ? 18.sp : 16.sp;
        final double subtitleSize = isTablet ? 13.sp : 12.sp;
        final double statusFontSize = isTablet ? 13.sp : 12.sp;

        final imageUrl = _getValidImageUrl();

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrganisationDetailScreen(
                  name: data.organizationName,
                  type: data.organizationType,
                  image: data.hotelLogo ?? '',
                  email: data.email ?? '',

                  mobile: data.contactNo.toString(),
                  databaseName: "Tables",
                  startDate: data.startDate.toString(),
                  endDate: data.endDate.toString(),
                  status: data.status,
                  updatedOn: data.updatedDate.toString(),
                  createdOn: data.createdDate.toString(),
                  organizationId: data.organizationId,
                  roomCount: data.roomCount,
                  branchCount: data.branchCount,
                  userCount: data.userCount,
                  socialMediaLink: data.socialMediaLink ?? '',
                  website: data.websiteurl ?? '',
                ),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(11.w, 7.h, 11.w, 7.h),
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 7.h),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            width: imageSize,
                            height: imageSize,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: imageSize,
                                height: imageSize,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFFE85829),
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: imageSize,
                                height: imageSize,
                                color: Colors.grey[200],
                                child: Center(
                                  child: Image.asset(
                                    "assets/images/organize_sample_hotelcard.png",
                                    width: imageSize * 0.7,
                                    height: imageSize * 0.7,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              );
                            },
                          )
                        : Container(
                            width: imageSize,
                            height: imageSize,
                            color: Colors.grey[200],
                            child: Center(
                              child: Image.asset(
                                "assets/images/organize_sample_hotelcard.png",
                                width: imageSize * 0.7,
                                height: imageSize * 0.7,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                  ),
                ),

                SizedBox(width: 12.w),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.organizationName,
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: 4.h),

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              "assets/images/organize_icon.png",
                              width: isTablet ? 16.w : 14.w,
                              height: isTablet ? 16.h : 14.h,
                              color: const Color(0xFFE85829),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              data.organizationType,
                              style: TextStyle(
                                fontSize: subtitleSize,
                                color: const Color(0xFF6B7280),
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: _statusBorder),
                  ),
                  child: Text(
                    (data.status == true || data.status == "Active")
                        ? 'Active'
                        : 'InActive',
                    style: TextStyle(
                      fontSize: statusFontSize,
                      fontWeight: FontWeight.w600,
                      color: _statusText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
