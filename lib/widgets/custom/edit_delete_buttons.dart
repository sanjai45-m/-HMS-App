import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditDeleteButtons extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EditDeleteButtons({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        bool isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Row(
          children: [

            GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFECF0FF),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/edit_purple.png',
                      width: isTablet ? 12.w : 16.w,
                      height: isTablet ? 12.h : 16.h,
                    ),
                    SizedBox(width: isTablet ? 4.w : 6.w),
                    Text(
                      "Edit",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF475CB2),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(width: 8.w),


            Visibility(
              visible: false,
              child: GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3F4),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Image.asset(
                    'assets/images/delete_icon.png',
                    width: isTablet ? 12.w : 16.w,
                    height: isTablet ? 12.h : 16.h,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
