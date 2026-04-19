import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/laundry_request/laundry_request_detail_screen.dart';
import 'package:hms_backoffice/views/laundry_request/laundry_request_model.dart';
import 'package:responsive_builder/responsive_builder.dart';

class LaundryRequestCard extends StatelessWidget {
  final LaundryRequestModel request;
  final EdgeInsetsGeometry? margin;
  final ValueChanged<LaundryRequestModel>? onUpdated;

  const LaundryRequestCard({
    super.key,
    required this.request,
    this.margin,
    this.onUpdated,
  });

  String get _effectiveStatus {
    // Use the API fields to determine status
    if (request.isDelivered) return 'Delivered';
    if (request.isCompleted) return 'Posted to Bill';
    return 'Pending';
  }

  Color get _statusTextColor {
    switch (_effectiveStatus) {
      case 'Delivered':
        return const Color(0xFF1FA155);
      case 'Posted to Bill':
        return const Color(0xFF004C99);
      default:
        return const Color(0xFFEA9E29);
    }
  }

  Color get _statusBorderColor {
    switch (_effectiveStatus) {
      case 'Delivered':
        return const Color(0xFFC0E8D1);
      case 'Posted to Bill':
        return const Color(0xFFBAD2FF);
      default:
        return const Color(0xFFFFE4B5);
    }
  }

  Widget _buildLabelValue(String label, String value, bool isTablet) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
          TextSpan(
            text: " $value",
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizing) {
        final bool isTablet =
            sizing.deviceScreenType == DeviceScreenType.tablet;

        return GestureDetector(
          onTap: () async {
            // 1. Wait for the detail screen to return data
            final updated = await Navigator.push<LaundryRequestModel>(
              context,
              MaterialPageRoute(
                builder: (_) => LaundryRequestDetailScreen(request: request),
              ),
            );

            // 2. If data came back, trigger the update callback
            if (updated != null) {
              onUpdated?.call(updated);
            }
          },
          child: Container(
            margin: margin ?? EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(isTablet ? 12.w : 14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isTablet ? 14.w : 20.w,
                  height: isTablet ? 14.h : 20.h,
                  margin: EdgeInsets.only(top: 4.h),
                  child: Image.asset(
                    'assets/images/laundry.png',
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Room ${request.roomNo} - ${request.guestName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 8.w : 12.w,
                              vertical: isTablet ? 2.h : 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: _statusBorderColor,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              _effectiveStatus,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: _statusTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      _buildLabelValue(
                        'Request No :',
                        request.requestNo,
                        isTablet,
                      ),
                      SizedBox(height: 2.h),
                      _buildLabelValue(
                        'Items :',
                        request.totalItems.toString().padLeft(2, '0'),
                        isTablet,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            '₹ ${request.total.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1FA155),
                            ),
                          ),
                        ),
                      ),
                    ],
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
