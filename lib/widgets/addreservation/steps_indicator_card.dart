import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

class StepsIndicatorCard extends StatelessWidget {
  final int currentStep;

  const StepsIndicatorCard({Key? key, this.currentStep = 1}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Container(
          width: double.infinity,
          height: 90.h,
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          decoration: const BoxDecoration(color: Colors.white),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth;
              // Define a fixed width for each step to calculate the remaining space for dividers
              final stepWidth = 80.w;
              final totalStepsWidth = stepWidth * 3;
              final segmentWidth =
                  (availableWidth - totalStepsWidth) / 2; // 2 lines for 3 steps

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step 1
                    SizedBox(
                      width: stepWidth,
                      child: _buildStep(
                        stepIndex: 1,
                        iconOrData: Image.asset(
                          "assets/images/room.png",
                          width: 15.w,
                          height: 15.h,
                        ),
                        step: "STEP 01",
                        label: "Room Selection",
                      ),
                    ),

                    // Line 1
                    Container(
                      width: segmentWidth,
                      padding: EdgeInsets.only(top: isTablet ? 13.r : 16.r),
                      child: const Divider(color: Colors.black, thickness: 1.5),
                    ),

                    // Step 2
                    SizedBox(
                      width: stepWidth,
                      child: _buildStep(
                        stepIndex: 2,
                        iconOrData: Image.asset(
                          "assets/images/guest.png",
                          width: 15.w,
                          height: 15.h,
                        ),
                        step: "STEP 02",
                        label: "Guest Form",
                      ),
                    ),

                    // Line 2
                    Container(
                      width: segmentWidth,
                      padding: EdgeInsets.only(top: isTablet ? 13.r : 16.r),
                      child: const Divider(color: Colors.black, thickness: 1.5),
                    ),

                    // Step 3
                    SizedBox(
                      width: stepWidth,
                      child: _buildStep(
                        stepIndex: 3,
                        iconOrData: Image.asset("assets/images/payment.png"),
                        step: "STEP 03",
                        label: "Payment",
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

  // Keep the same _buildStep method as before
  Widget _buildStep({
    required int stepIndex,
    required dynamic iconOrData,
    required String step,
    required String label,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final bool isActive = stepIndex == currentStep;
    final bool isCompleted = stepIndex < currentStep;

    Color bgColor;
    if (isActive) {
      bgColor = const Color(0xFFF9841A);
    } else if (isCompleted) {
      bgColor = const Color(0xFF75985E);
    } else {
      bgColor = const Color(0xFFDEE7D6);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: isTablet ? 13.r : 16.r,
          backgroundColor: bgColor,
          child: iconOrData is IconData
              ? Icon(
                  iconOrData,
                  size: isTablet ? 10.w : 10.w,
                  color: Colors.white,
                )
              : (iconOrData is Image
                    ? Image.asset(
                        (iconOrData.image as AssetImage).assetName,
                        width: isTablet ? 10.w : 15.w,
                        height: isTablet ? 10.h : 15.h,
                        color: (isActive || isCompleted) ? Colors.white : null,
                      )
                    : iconOrData as Widget),
        ),
        SizedBox(height: isTablet ? 3.h : 6.h),
        Text(
          step,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 10.sp,
            color: const Color(0xFFA9A9A9),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 10.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
