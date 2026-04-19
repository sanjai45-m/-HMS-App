import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DailyIssueLogCard extends StatelessWidget {
  final String roomNo;
  final String issue;
  final String time;
  final String assignedTo;
  final String status;
  final Color statusColor;
  final bool isTablet;
  final VoidCallback? onTap;
  final String issueType;

  const DailyIssueLogCard({
    super.key,
    required this.roomNo,
    required this.issue,
    required this.time,
    required this.assignedTo,
    required this.status,
    required this.statusColor,
    required this.isTablet,
    this.onTap, required this.issueType,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: isTablet ? 8.h : 16.h),
        padding: EdgeInsets.all(isTablet ? 8.w : 16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isTablet ? 8.r : 12.r),
          border: Border(
            left: BorderSide(
              color: statusColor,
              width: isTablet ? 2.w : 4.w,
            ),
          ),
        ),
        child: isTablet
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        roomNo,
                        style: TextStyle(
                          fontSize: 7.sp,
                          color: const Color(0xFF4E5159),
                          fontWeight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(60.r),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 6.sp,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  // Issue text
                  Text(
                    issueType,
                    style: TextStyle(
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    issue,
                    style: TextStyle(
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  // Bottom row: Time/Assigned and Arrow
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/clock.png',
                            width: 10.w,
                            height: 10.h,
                            color: const Color(0xFF4E5159),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            time,
                            style: TextStyle(
                              fontSize: 7.sp,
                              color: const Color(0xFF4E5159),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Image.asset(
                            'assets/images/clock.png',
                            width: 10.w,
                            height: 10.h,
                            color: const Color(0xFF4E5159),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            assignedTo,
                            style: TextStyle(
                              fontSize: 7.sp,
                              color: const Color(0xFF4E5159),
                              fontWeight: FontWeight.w500,
                              overflow: TextOverflow.ellipsis
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.all(5.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                            width: 1,
                          ),
                        ),
                        child: Image.asset(
                          'assets/images/go_arrow.png',
                          width: 10.w,
                          height: 10.h,
                          color: const Color(0xFF4E5159),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          roomNo,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF4E5159),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4.h),

                        Text(
                          issueType,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          issue,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            overflow: TextOverflow.ellipsis
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/clock.png',
                              width: 14.w,
                              height: 14.h,
                              color: const Color(0xFF4E5159),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              time,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: const Color(0xFF4E5159),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Image.asset(
                              'assets/images/clock.png',
                              width: 14.w,
                              height: 14.h,
                              color: const Color(0xFF4E5159),
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                assignedTo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF4E5159),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        )

                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: const Color(0xFFE5E7EB),
                            width: 1,
                          ),
                        ),
                        child: Image.asset(
                          'assets/images/go_arrow.png',
                          width: 12.w,
                          height: 12.h,
                          color: const Color(0xFF4E5159),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
