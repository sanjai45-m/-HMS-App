import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/providers/web_config/get_web_config_provider.dart';
import 'package:provider/provider.dart';
import 'package:super_tooltip/super_tooltip.dart';

import '../../core/utils/helpers.dart';
import '../../views/new_reservation/direct_walk_in_screen.dart';
import '../../views/payment_type/payment_type_list_screen.dart';
import '../../views/reports/day_cashbook_report.dart';
import '../../views/reports/ota_booking_and_revenue_report.dart';
import '../../views/reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../../views/reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../../views/reservation_management/latest_reservation/new_checkout_list_screen.dart';

class CustomBottomNavbar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const CustomBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  State<CustomBottomNavbar> createState() => _CustomBottomNavbarState();
}

class _CustomBottomNavbarState extends State<CustomBottomNavbar> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  Set<String> _accessibleMenus = {};

  final activeIcons = <String>[
    'assets/images/home_active.png',
    'assets/images/reservation_active.png',
    'assets/images/active_restaurent.png',
    'assets/images/active_housekeeping.png',
  ];

  final inactiveIcons = <String>[
    'assets/images/home_inactive.png',
    'assets/images/inactive_reservation.png',
    'assets/images/inactive_restaurent.png',
    'assets/images/inactive_housekeeping.png',
  ];

  late final SuperTooltipController _tooltipController;
  bool _isTooltipVisible = false;
  GetWebConfigProvider? _configProvider;

  @override
  void initState() {
    super.initState();
    _tooltipController = SuperTooltipController();
    _loadQuickActionAccess();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _configProvider = context.read<GetWebConfigProvider>();
      _configProvider?.fetchWebConfig();
    });
  }

  @override
  void dispose() {
    _tooltipController.dispose();
    super.dispose();
  }

  Future<void> _loadQuickActionAccess() async {
    final accessJson = await _secureStorage.read(key: 'access');
    if (accessJson == null) return;

    final List<dynamic> accessData = jsonDecode(accessJson);
    final Set<String> menuSet = {};

    for (var app in accessData) {
      final menuList = app['menuSubmenu'] ?? [];
      for (var menu in menuList) {
        if (menu['read'] == true) {
          final normalized = menu['menuName']
              .toString()
              .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
              .toLowerCase();
          menuSet.add(normalized);
        }
      }
    }

    if (mounted) {
      setState(() {
        _accessibleMenus = menuSet;
      });
    }
  }

  void _toggleTooltip() {
    if (_isTooltipVisible) {
      _tooltipController.hideTooltip();
    } else {
      _tooltipController.showTooltip();
    }
  }

  late final List<Map<String, dynamic>> _quickActionsConfig = [
    {
      "menu": "directwalkin",
      "icon": "assets/images/directwalkin.png",
      "label": "Direct\nWalk-In",
      "onTap": (BuildContext context) =>
          pushFast(context, DirectWalkInScreen(isReservation: false), ms: 100),
    },
    {
      "menu": "reservation",
      "icon": "assets/images/Reservationmenu.png",
      "label": "Reservation",
      "onTap": (BuildContext context) =>
          pushFast(context, LatestReservationListScreen(), ms: 100),
    },
    {
      "menu": "checkin",
      "icon": "assets/images/Check-In.png",
      "label": "Check-In",
      "onTap": (BuildContext context) =>
          pushFast(context, CheckedInReservationListScreen(), ms: 100),
    },
    {
      "menu": "checkout",
      "icon": "assets/images/Check-Out.png",
      "label": "Check-Out",
      "onTap": (BuildContext context) =>
          pushFast(context, NewCheckoutListScreen(), ms: 100),
    },
    {
      "menu": "otarevenuereport",
      "icon": "assets/images/Check-Out.png",
      "label": "OTA Report",
      "onTap": (BuildContext context) =>
          pushFast(context, OtaBookingAndRevenueReportView(), ms: 100),
    },

    // {
    //   "menu": "expenseandrevenuereport",
    //   "icon": "assets/images/Check-Out.png",
    //   "label": "Revenue\nand Expense",
    //   "onTap": (BuildContext context) =>
    //       pushFast(context, RevenueAndExpenseReport(), ms: 100),
    // },
    // {
    //   "menu": "vendor",
    //   "icon": "assets/images/Check-Out.png",
    //   "label": "Revenue",
    //   "onTap": (BuildContext context) =>
    //       pushFast(context, RevenueScreen(), ms: 100),
    // },
    // {
    //   "menu": "accountbook",
    //   "icon": "assets/images/Check-Out.png",
    //   "label": "Payment Type",
    //   "onTap": (BuildContext context) =>
    //       pushFast(context, PaymentTypeListScreen(), ms: 100),
    // },
    {
      "menu": "daybookreport",
      "icon": "assets/images/Check-Out.png",
      "label": "Day Book",
      "onTap": (BuildContext context) =>
          pushFast(context, DayCashBookReport(), ms: 100),
    },
  ];

  Widget _buildQuickActionsContent() {
    bool isTablet = ScreenUtil().screenWidth > 600;

    final allowedActions = _quickActionsConfig
        .where((a) => _accessibleMenus.contains(a["menu"]))
        .toList();

    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Quick Actions',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isTablet ? 8.sp : 13.sp,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 22.w,
            runSpacing: 16.h,
            alignment: WrapAlignment.spaceAround,
            children: allowedActions.map((action) {
              return _buildQuickActionItem(action["icon"], action["label"], () {
                action["onTap"](context);
                _tooltipController.hideTooltip();
              });
            }).toList(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final width = 1.sw;
    final height = 65.h;

    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: Size(width, height),
          painter: _NavBarPainter(isTablet: isTablet),
        ),
        Positioned(
          bottom: 0,
          child: SizedBox(
            width: width,
            height: height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(child: _buildNavItem("", "Home", 0)),
                Expanded(child: _buildNavItem("", "Reservations", 1)),
                SizedBox(width: 80.w),
                Expanded(child: _buildNavItem("", "Restaurant", 2)),
                Expanded(child: _buildNavItem("", "Housekeeping", 3)),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: isTablet ? height - 36.h : height - 40.h,
          child: SuperTooltip(
            controller: _tooltipController,
            popupDirection: TooltipDirection.up,
            backgroundColor: Colors.white,
            borderColor: Colors.transparent,
            borderWidth: 0,
            borderRadius: 16,
            arrowLength: 10,
            arrowBaseWidth: 20,
            arrowTipDistance: 40,
            shadowColor: Colors.transparent,
            showBarrier: true,
            barrierColor: Colors.black.withOpacity(0.3),
            content: _buildQuickActionsContent(),
            verticalOffset: -50.0,
            showCloseButton: false,

            onShow: () {
              if (mounted) {
                setState(() {
                  _isTooltipVisible = true;
                });
              }
            },
            onHide: () {
              if (mounted) {
                setState(() {
                  _isTooltipVisible = false;
                });
              }
            },

            child: SizedBox(
              width: isTablet ? 70 : 50,
              height: isTablet ? 70 : 50,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFFE05A00),
                elevation: 4,
                shape: const CircleBorder(),
                onPressed: _toggleTooltip,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: _isTooltipVisible
                      ? Icon(
                          Icons.close,
                          key: const ValueKey('close_icon'),
                          color: Colors.white,
                          size: isTablet ? 30 : 20,
                        )
                      : Icon(
                          Icons.keyboard_arrow_up,
                          key: const ValueKey('up_icon'),
                          color: Colors.white,
                          size: isTablet ? 35 : 20,
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionItem(String path, String label, VoidCallback onTap) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        onTap();
        _tooltipController.hideTooltip();
      },
      child: Column(
        children: [
          Container(
            width: isTablet ? 25.w : 35.w,
            height: isTablet ? 25.h : 35.h,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: Image.asset(path),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 6.sp : 8.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String iconPath, String label, int index) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final isSelected = index == widget.currentIndex;

    final iconToShow = isSelected ? activeIcons[index] : inactiveIcons[index];

    return InkWell(
      onTap: () => widget.onItemSelected(index),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            iconToShow,
            width: isTablet ? 15.sp : 22.sp,
            height: isTablet ? 15.sp : 22.sp,
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: isTablet ? 6.sp : 8.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBarPainter extends CustomPainter {
  final bool isTablet;
  const _NavBarPainter({required this.isTablet});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF75985E)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path();
    path.moveTo(0, 12.h);
    path.lineTo(size.width * 0.35, 0);
    path.quadraticBezierTo(
      isTablet ? size.width * 0.44 : size.width * 0.42,
      0,
      isTablet ? size.width * 0.44 : size.width * 0.42,
      isTablet ? 15.h : 20.h,
    );
    path.arcToPoint(
      Offset(
        isTablet ? size.width * 0.56 : size.width * 0.58,
        isTablet ? 15.h : 20.h,
      ),
      radius: Radius.circular(10.r),
      clockwise: false,
    );
    path.quadraticBezierTo(
      isTablet ? size.width * 0.56 : size.width * 0.58,
      0,
      size.width * 0.65,
      0,
    );
    path.lineTo(size.width, 10.h);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawShadow(path, Colors.black26, 6.0, true);
    canvas.drawPath(path, paint);
  }

  @override
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
