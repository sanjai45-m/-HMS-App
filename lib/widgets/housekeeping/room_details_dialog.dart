import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../providers/housekeeping/mark_complete_provider.dart';

class RoomDetailsDialog extends StatelessWidget {
  final String cleaningStatus;
  final String roomNo;
  final String roomType;
  final String reportedBy;
  final String details;
  final String? scheduledTime;
  final String houseKeepingAndMaintanceId;

  const RoomDetailsDialog({
    super.key,
    required this.cleaningStatus,
    required this.roomNo,
    required this.roomType,
    required this.reportedBy,
    required this.details,
    this.scheduledTime,
    required this.houseKeepingAndMaintanceId,
  });

  String _normalizeStatus(String status) {
    return status.trim().toLowerCase();
  }

  Color get color {
    final normalizedStatus = _normalizeStatus(cleaningStatus);

    switch (normalizedStatus) {
      case 'dirty':
        return const Color(0xffFF725E);
      case 'clean':
        return const Color(0xff298DB4);
      case 'maintenance':
        return const Color(0xffEB9C25);
      default:
        return const Color(0xffEB9C25);
    }
  }

  String get statusText {
    final normalizedStatus = _normalizeStatus(cleaningStatus);

    switch (normalizedStatus) {
      case 'dirty':
        return "Dirty";
      case 'clean':
        return "Clean";
      case 'maintenance':
        return "Maintenance";
      default:
        return cleaningStatus;
    }
  }

  String get roomIcon {
    final normalizedStatus = _normalizeStatus(cleaningStatus);

    switch (normalizedStatus) {
      case 'dirty':
        return 'assets/images/room_red.png';
      case 'clean':
        return 'assets/images/room_green.png';
      case 'maintenance':
        return 'assets/images/room_blue.png';
      default:
        return 'assets/images/room_blue.png';
    }
  }

  String get complaintText {
    final normalizedStatus = _normalizeStatus(cleaningStatus);

    if (normalizedStatus == 'dirty' && details.isEmpty) {
      return "Urgent Room Needs to be Cleaned today";
    }
    return details.isNotEmpty ? details : "No special instructions";
  }

  bool get isCleanStatus => _normalizeStatus(cleaningStatus) == 'clean';

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme;

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        final dialogHeight = isCleanStatus
            ? (isTablet ? 350.h : 316.h)
            : (isTablet ? 335.h : 290.h);
        final dialogWidth = isTablet ? 500.w : 375.w;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          insetPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 80.w : 12.w,
            vertical: 0,
          ),
          child: Consumer<MarkCompleteProvider>(
            builder: (context, markCompleteProvider, child) {
              return Container(
                width: dialogWidth,
                height: dialogHeight,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 45.h,
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 9.h),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Transform.translate(
                                offset: Offset(-4.w, 0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: isTablet ? 20.w : 28.w,
                                      height:isTablet ? 20.h :  28.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F6FA),
                                        borderRadius: BorderRadius.circular(8.r),
                                      ),
                                      padding: EdgeInsets.all(6.w),
                                      child: Image.asset(
                                        'assets/images/bed.png',
                                        width: isTablet ? 12.sp : 16.w,
                                        height: isTablet ? 12.sp : 16.h,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      "View Details",
                                      style: base.titleMedium?.copyWith(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF101828),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // 🟥🟩🟦 Status Badge
                          Container(
                            height: isTablet ? 20.h : 27.h,
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: Center(
                              child: Text(
                                statusText,
                                style: base.titleSmall?.copyWith(
                                  fontSize: isTablet ? 8.sp : 10.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (markCompleteProvider.isLoading)
                      const LinearProgressIndicator(),

                    if (markCompleteProvider.errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 4.h),
                        color: Colors.red[50],
                        child: Text(
                          markCompleteProvider.errorMessage!,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    if (markCompleteProvider.successMessage != null)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                        color: Colors.green[50],
                        child: Text(
                          markCompleteProvider.successMessage!,
                          style: TextStyle(
                            fontSize:isTablet ? 8.sp :  12.sp,
                            color: Colors.green,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    // 🟨 ROOM INFO SECTION
                    Expanded(
                      child: Padding(
                        padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Labels Row
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "Room No.",
                                    style: base.bodyMedium?.copyWith(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: const Color(0xFF4B5563),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 8.w),
                                    child: Text(
                                      "Room Type",
                                      style: base.bodyMedium?.copyWith(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: const Color(0xFF4B5563),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Image.asset(roomIcon, width: 18.w, height: 18.h),
                                      SizedBox(width: 4.w),
                                      Text(
                                        roomNo,
                                        style: base.bodyMedium?.copyWith(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight: FontWeight.w500,
                                          color: color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 8.w),
                                    child: Text(
                                      roomType,
                                      style: base.bodyMedium?.copyWith(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 4.h),
                            Text(
                              "Reported By",
                              style: base.bodyMedium?.copyWith(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: const Color(0xFF4B5563),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              reportedBy,
                              style: base.bodyMedium?.copyWith(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            // 🕒 Scheduled Time (only for Clean status)
                            // if (isCleanStatus && scheduledTime != null) ...[
                            //   SizedBox(height: 8.h),
                            //   Text(
                            //     "Scheduled Time",
                            //     style: base.bodyMedium?.copyWith(
                            //       fontSize: isTablet ? 10.sp : 13.sp,
                            //       color: const Color(0xFF4B5563),
                            //     ),
                            //   ),
                            //   SizedBox(height: 4.h),
                            //   Text(
                            //     scheduledTime!,
                            //     style: base.bodyMedium?.copyWith(
                            //       fontSize: isTablet ? 10.sp : 13.sp,
                            //       fontWeight: FontWeight.w500,
                            //     ),
                            //   ),
                            // ],

                            SizedBox(height: 5.h),
                            Container(
                              width: double.infinity,
                              height: 35.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F6FA),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12.w, vertical: 10.h),
                              child: Text(
                                complaintText,
                                style: base.bodySmall?.copyWith(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF63687D),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 🟩 FOOTER BUTTONS
                    Padding(
                      padding:
                      EdgeInsets.only(right: 24.w, left: 24.w, bottom: 16.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildButton(
                            text: "Cancel",
                            background: const Color(0xFFE4E4E4),
                            textColor: Colors.black,
                            onTap: () => Navigator.pop(context),
                            isEnabled: !markCompleteProvider.isLoading,
                          ),
                          SizedBox(width: 8.w),
                          _buildButton(
                            text: markCompleteProvider.isLoading ? "Processing..." : "Mark Complete",
                            background: markCompleteProvider.isLoading
                                ? Colors.grey
                                : const Color(0xFF75985E),
                            textColor: Colors.white,
                            onTap: markCompleteProvider.isLoading
                                ? null
                                : () => _handleMarkComplete(
                                context,
                                markCompleteProvider,
                                houseKeepingAndMaintanceId
                            ),
                            width: 110.w,
                            isEnabled: !markCompleteProvider.isLoading,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _handleMarkComplete(
      BuildContext context,
      MarkCompleteProvider provider,
      String houseKeepingAndMaintanceId
      ) async {
    final success = await provider.markAsComplete(houseKeepingAndMaintanceId);

    if (success) {
      Navigator.pop(context, true);
    }

  }

  Widget _buildButton({
    required String text,
    required Color background,
    required Color textColor,
    required VoidCallback? onTap,
    double? width,
    required bool isEnabled,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width:isTablet ? 65.w :  width ?? 75.w,
      height: 29.h,
      decoration: BoxDecoration(
        color: isEnabled ? background : Colors.grey,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: isEnabled ? background : Colors.grey, width: 1),
        boxShadow: isEnabled
            ? const [BoxShadow(color: Color(0x1A101828), blurRadius: 2, offset: Offset(0, 1))]
            : [],
      ),
      child: TextButton(
        onPressed: isEnabled ? onTap : null,
        child: Text(
          text,
          style: TextStyle(
            fontSize:isTablet ? 7.sp :  11.sp,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}