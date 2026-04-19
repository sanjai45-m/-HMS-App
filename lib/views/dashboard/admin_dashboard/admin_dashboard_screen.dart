import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/dashboard/admin_dashboard/restaurant_admin_dashboard_screen.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:super_tooltip/super_tooltip.dart';

import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../widgets/custom/custom_appbar.dart';
import '../../housekeeping/new_housekeeping_screen.dart';
import '../../new_reservation/direct_walk_in_screen.dart';
import '../../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../../reservation_management/latest_reservation/new_checkout_list_screen.dart';
import '../../restaurent/create_restaurent_order_screen.dart';
import '../../stay_view/stay_view_ui.dart';
import 'frontoffice_admin_dashboard_screen.dart';
import 'housekeeping_admin_dashboard_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DateTime? _lastBackPressed;
  String selectedSource = "Front Office";
  bool _showDashboardHeader = true;
  int _selectedIndex = 0;
  bool _isTooltipVisible = false;
  late final SuperTooltipController _tooltipController;
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(4, (_) => GlobalKey<NavigatorState>(),);
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  Set<String> _accessibleMenus = {};


  @override
  void initState() {
    super.initState();
    _tooltipController = SuperTooltipController();
    _loadQuickActionAccess();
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

  @override
  void dispose() {
    _tooltipController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _adminQuickActions = [
    {
      "menu": "checkin",
      "icon": "assets/images/fonavq1.png",
      "label": "Check-In",
      "onTap": (BuildContext context) =>
          pushFast(context, CheckedInReservationListScreen(), ms: 100),
    },
    {
      "menu": "checkout",
      "icon": "assets/images/fonavq2.png",
      "label": "Check-Out",
      "onTap": (BuildContext context) =>
          pushFast(context, NewCheckoutListScreen(), ms: 100),
    },
    {
      "menu": "reservation",
      "icon": "assets/images/fonavq3.png",
      "label": "Reservation",
      "onTap": (BuildContext context) =>
          pushFast(context, LatestReservationListScreen(), ms: 100),
    },
    {
      "menu": "reservation",
      "icon": "assets/images/fonavq4.png",
      "label": "Create\nReservation",
      "onTap": (BuildContext context) =>
          pushFast(context, DirectWalkInScreen(isReservation: false), ms: 100),
    },
    {
      "menu": "directwalkin",
      "icon": "assets/images/fonavq5.png",
      "label": "Create Direct\nCheck-In",
      "onTap": (BuildContext context) =>
          pushFast(context, DirectWalkInScreen(isReservation: true), ms: 100),
    },
  ];


  Future<bool> _handleRootBack() async {
    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      ToastService.show(
        context: context,
        message: "Press again to exit the app",
        imagePath: "assets/images/warning.png",
      );
      return false;
    }
    try {
      await SystemNavigator.pop();
    } catch (_) {}
    return true;
  }


  Widget _buildQuickActionsContent() {
    final isTablet = ScreenUtil().screenWidth > 600;

    final allowedActions = _adminQuickActions
        .where((a) => _accessibleMenus.contains(a["menu"]))
        .toList();

    if (allowedActions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: MediaQuery.of(context).size.width * 0.8,
      padding: EdgeInsets.all(10.w),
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
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(height: 8.h),

          Wrap(
            spacing: 22.w,
            runSpacing: 16.h,
            alignment: WrapAlignment.spaceAround,
            children: allowedActions.map((action) {
              return _buildQuickActionItem(
                action["icon"],
                action["label"],
                    () {
                  action["onTap"](context);
                  _tooltipController.hideTooltip();
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }


  Widget _buildQuickActionItem(String path, String label, VoidCallback onTap) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        onTap();
        _tooltipController.hideTooltip();
      },
      child: Column(
        children: [
          Container(
            width: 35.w,
            height: 35.h,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: Image.asset(path),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 8.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          topRight: Radius.circular(8.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              _navItem(
                index: 0,
                label: "Overview",
                activeImage: "assets/images/pnavh1.png",
                inactiveImage: "assets/images/pnavh0.png",
              ),
              _navItem(
                index: 1,
                label: "Stay View",
                activeImage: "assets/images/fonavs1.png",
                inactiveImage: "assets/images/fonavs0.png",
              ),
              SizedBox(width: isTablet ? 20.w : 20.w),
              _navItem(
                index: 2,
                label: "Restaurant",
                activeImage: "assets/images/pnavr1.png",
                inactiveImage: "assets/images/pnavr0.png",
              ),
              _navItem(
                index: 3,
                label: "Housekeeping",
                activeImage: "assets/images/anavh1.png",
                inactiveImage: "assets/images/anavh0.png",
              ),
            ],
          ),
          Positioned(
            top: -25.h,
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
                if (mounted) setState(() => _isTooltipVisible = true);
              },
              onHide: () {
                if (mounted) setState(() => _isTooltipVisible = false);
              },
              child: GestureDetector(
                onTap: () {
                  if (_isTooltipVisible) {
                    _tooltipController.hideTooltip();
                  } else {
                    _tooltipController.showTooltip();
                  }
                },
                child: Container(
                  width: isTablet ? 40.w : 55.w,
                  height: isTablet ? 40.w : 55.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Image.asset(
                      'assets/images/Container.png',
                      height: isTablet ? 25.h : 30.h,
                      width: isTablet ? 25.h : 30.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem({
    required int index,
    required String label,
    required String activeImage,
    required String inactiveImage,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final bool isActive = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () async {
          if (_selectedIndex == index) {
            final nav = _navKeys[index].currentState;
            if (nav != null && nav.canPop()) nav.popUntil((r) => r.isFirst);
            return;
          }
          setState(() => _selectedIndex = index);
          if (index == 1) {
          } else if (index == 2) {
          } else if (index == 3) {}
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 1.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                isActive ? activeImage : inactiveImage,
                height: isTablet ? 15.h : 20.h,
                width: isTablet ? 15.h : 20.h,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF75985E)
                      : const Color(0xff484C52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOffstageNavigator(
    int index,
    Widget child,
    GlobalKey<NavigatorState> navKey,
  ) {
    final bottomPadding = index == 1 ? 0.h : 60.h;

    if (index == 0) {
      return Offstage(
        offstage: _selectedIndex != index,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: child,
        ),
      );
    }

    return Offstage(
      offstage: _selectedIndex != index,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Navigator(
          key: navKey,
          onGenerateRoute: (settings) {
            return MaterialPageRoute(
              builder: (context) => child,
              settings: settings,
            );
          },
        ),
      ),
    );
  }

  Widget _adminDashboardWithTopTabs(bool isTablet) {
    return Container(
      color: const Color(0xffE2E9E2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (_showDashboardHeader) ...[
            SizedBox(height: 5.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(7.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final source in [
                          "Front Office",
                          "Restaurant Overview",
                          "House Keeping",
                        ])
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedSource = source;
                                if (source != "Front Office") {
                                  _showDashboardHeader = true;
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(
                                vertical: 6.h,
                                horizontal: 7.w,
                              ),
                              margin: EdgeInsets.symmetric(horizontal: 2.w),
                              decoration: BoxDecoration(
                                color: selectedSource == source
                                    ? const Color(0xFF75985E)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                source,
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 11.sp,
                                  fontWeight: FontWeight.w500,
                                  color: selectedSource == source
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          Expanded(
            child: IndexedStack(
              index: selectedSource == "Front Office"
                  ? 0
                  : selectedSource == "Restaurant Overview"
                  ? 1
                  : 2,
              children: [
                FrontOfficeAdminDashboardScreen(
                  showAppBar: false,
                  onNavigationChanged: (showHeader) {
                    setState(() {
                      _showDashboardHeader = showHeader;
                    });
                  },
                ),
                RestaurantAdminDashboardScreen(
                  showAppBar: false,
                  onNavigationChanged: (showHeader) {
                    setState(() {
                      _showDashboardHeader = showHeader;
                    });
                  },
                ),
                HousekeepingAdminDashboardScreen(showAppBar: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return PopScope(
          canPop: false,
          onPopInvoked: (didPop) async {
            if (!didPop) {
              await _handleRootBack();
            }
          },
          child: Scaffold(
            extendBody: true,
            resizeToAvoidBottomInset: false,
            backgroundColor: const Color(0xffE2E9E2),
            appBar: (_selectedIndex == 0 && _showDashboardHeader)
                ? CustomAppBar(isTablet: isTablet, title: 'Admin Dashboard')
                : null,
            bottomNavigationBar: _buildBottomNavBar(),
            body: Stack(
              children: [
                _buildOffstageNavigator(
                  0,
                  _adminDashboardWithTopTabs(isTablet),
                  _navKeys[0],
                ),
                _buildOffstageNavigator(
                  1,
                  const StayViewScreen(fromAdminDashboard: true),
                  _navKeys[1],
                ),
                _buildOffstageNavigator(
                  2,
                  const CreateRestaurantOrderScreen(fromAdminDashboard: true),
                  _navKeys[2],
                ),
                // _buildOffstageNavigator(3, const HouseKeepingScreen(fromAdminDashboard: true), _navKeys[3]),
                _buildOffstageNavigator(
                  3,
                  const NewHousekeepingScreen(fromAdminDashboard: true),
                  _navKeys[3],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
