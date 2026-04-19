import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onHelperPressed;
  final VoidCallback? oneditpressed;
  final bool showedit;

  final bool showHelper;

  const GradientAppBar({
    Key? key,
    required this.title,
    this.onBack,
    this.onHelperPressed,
    this.showHelper = false, this.oneditpressed,  this.showedit=false,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(120.h);

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF75985E), Color(0xFF75985E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.only(
        top: 45.h,
        left: 12.w,
        right: 12.w,
        bottom: 5.h,
      ),
      child: Transform.translate(
        offset: Offset(0, isTablet ? 0 : -6.h),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // CENTER TITLE (independent)
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            // LEFT + RIGHT CONTROLS (unchanged layout)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // BACK BUTTON (EXACT SAME AS VERSION 1)
                GestureDetector(
                  onTap: onBack ?? () => Navigator.pop(context),
                  child: SizedBox(
                    height: isTablet ? 20.h : 26.h,
                    width: isTablet ? 20.w : 26.w,
                    child: Image.asset(
                      'assets/images/white_back_button.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // RIGHT ACTIONS (EXACT SAME AS VERSION 1)
                Row(
                  children: [
                    GestureDetector(
                      onTap: onHelperPressed ?? () {},
                      child: SizedBox(
                        height: isTablet ? 20.h : 26.h,
                        width: isTablet ? 20.w : 26.w,
                        child: showHelper
                            ? Image.asset(
                          'assets/images/helper.png',
                          color: Colors.white,
                          fit: BoxFit.contain,
                        )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    GestureDetector(
                      onTap: oneditpressed ?? () {},
                      child: SizedBox(
                        height: isTablet ? 16.h : 22.h,
                        width: isTablet ? 16.w : 22.w,
                        child: showedit
                            ? Image.asset(
                          'assets/images/edit_green.png',
                          color: Colors.white,
                          fit: BoxFit.contain,
                        )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}