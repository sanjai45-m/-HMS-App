import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String description;
  final String cancelLabel;
  final VoidCallback onCancel;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final Color? primaryColor;
  final bool isDestructivePrimary;

  const ConfirmDialog({
    Key? key,
    required this.title,
    required this.description,
    required this.cancelLabel,
    required this.onCancel,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryColor,
    this.isDestructivePrimary = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final borderRadius = BorderRadius.circular(8.0.r);
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      elevation: 6,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 15.0.w : 20.0.w,
          vertical: isTablet ? 15.0.h : 20.0.h,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: isTablet ? 300.w : 400.w,
            maxWidth: isTablet ? 450.w : 600.w,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: isTablet ? 8.sp : 14.sp,
                  ),
                ),
              ),
              SizedBox(height: isTablet ? 3.h : 4.h),
              // Description
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  description,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    color: Colors.grey[800],
                  ),
                ),
              ),
              SizedBox(height: isTablet ? 6.h : 8.h),
              // Buttons
              Row(
                children: [
                  // Cancel / Left button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 7.h : 10.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        side: const BorderSide(color: Colors.transparent),
                        backgroundColor: const Color(0xFFE4E4E4),
                      ),
                      child: Text(
                        cancelLabel,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: isTablet ? 7.sp : 10.sp,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  // Primary / Right button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onPrimary,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 7.h : 10.h,
                        ),
                        backgroundColor:
                            primaryColor ??
                            (isDestructivePrimary ? Colors.red : Colors.green),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        primaryLabel,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 7.sp : 10.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
