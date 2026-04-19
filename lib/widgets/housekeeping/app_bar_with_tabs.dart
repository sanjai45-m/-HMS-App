import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/utils/helpers.dart';
import '../../views/dashboard/dashboard_screen.dart';
import '../../views/menu/menu_screen.dart';

class AppBarWithTabs extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;
  final bool showBackButton;
  final bool fromAdminDashboard;

  const AppBarWithTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
    this.showBackButton = true,
    this.fromAdminDashboard = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(140.h);

  Color _getTabColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFF2670DF); // Blue
      case 1:
        return const Color(0xFFE13535); // Red
      case 2:
        return const Color(0xFF1FA155); // Green
      default:
        return const Color(0xFF2670DF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> tabs = ["Maintenance", "Dirty", "Schedule Cleaning"];

    return ClipRRect(
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(24.r),
        bottomRight: Radius.circular(24.r),
      ),
      child: Container(
        width: 402.w,
        height: 140.h,
        color: const Color(0xFFFAECE3),
        child: Stack(
          fit: StackFit.expand,
          children: [
            /// 🖼 Background image
            Image.asset(
              'assets/images/housekeeping.png',
              fit: BoxFit.cover,
            ),

            /// 🏠 Center title
            Align(
              alignment: Alignment.center,
              child: Text(
                "House Keeping",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),

            if (showBackButton)
              fromAdminDashboard
                  ?   Positioned(
                top: (140.h / 2) - (33.h / 2) - 4.h,
                left: 20.w,
                child: Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      icon: Image.asset("assets/images/menu.png",
                        width: 34.w,
                        height: 34.w,
                        fit: BoxFit.contain,

                      ),
                      onPressed: () {
                        pushFast(context, MenuScreen(), ms: 100,useRootNavigator: true);},),

                  ],
                ),
              ) :
              Positioned(
                top: (140.h / 2) - (33.h / 2) - 4.h,
                left: 20.w,
                child: GestureDetector(
                  onTap: () => pushFast(context, const DashboardScreen(), ms: 100),
                  child: Container(
                    width: 33.w,
                    height: 33.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBDCE0),
                      borderRadius: BorderRadius.circular(5.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/arrow.png',
                        width: 16.w,
                        height: 16.h,
                        color: Colors.white,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),

            /// 🔹 Tabs with reduced padding
            Positioned(
              top: 110.h,
              left: 16.w,
              right: 16.w,
              child: SizedBox(
                height: 38.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: List.generate(tabs.length, (i) {
                    final bool active = selectedIndex == i;
                    final Color activeColor = _getTabColor(i);

                    return Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: GestureDetector(
                        onTap: () => onTabChanged(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: active ? activeColor : Colors.transparent,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(5.r),
                              topRight: Radius.circular(5.r),
                            ),
                          ),
                          child: Text(
                            tabs[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
