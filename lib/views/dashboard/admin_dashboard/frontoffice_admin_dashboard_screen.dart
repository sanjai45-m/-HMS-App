import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:super_tooltip/super_tooltip.dart';

import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/dashboard/frontdesk_dashboard_provider.dart';
import '../../../widgets/custom/custom_appbar.dart';
import '../../../widgets/dashboard_cards/frontoffice_dashboard_cards.dart';
import '../../new_reservation/direct_walk_in_screen.dart';
import '../../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../../reservation_management/latest_reservation/new_checkout_list_screen.dart';

class FrontOfficeAdminDashboardScreen extends StatefulWidget {
  final bool showAppBar;
  final Function(bool)? onNavigationChanged;

  const FrontOfficeAdminDashboardScreen({
    super.key,
    this.showAppBar = true,
    this.onNavigationChanged,
  });

  @override
  State<FrontOfficeAdminDashboardScreen> createState() =>
      _FrontOfficeAdminDashboardScreenState();
}

class _FrontOfficeAdminDashboardScreenState
    extends State<FrontOfficeAdminDashboardScreen> {
  DateTime? _lastBackPressed;
  DateTime selectedDate = DateTime.now();
  late final SuperTooltipController _tooltipController;
  bool _isTooltipVisible = false;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  Set<String> _accessibleMenus = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<FrontDeskDashboardProvider?>();
      if (provider != null) {
        provider.fetchFrontDeskDashboardDetails(DateTime.now());
      }
    });

    _tooltipController = SuperTooltipController();
    _loadQuickActionAccess();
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

  String _formatTimeFromString(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('hh:mm a').format(dt);
    } catch (e) {
      return dateStr;
    }
  }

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

  final List<Map<String, dynamic>> _frontOfficeQuickActions = [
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
      "menu": "directwalkin",
      "icon": "assets/images/fonavq4.png",
      "label": "Create\nReservation",
      "onTap": (BuildContext context) =>
          pushFast(context, DirectWalkInScreen(isReservation: true), ms: 100),
    },
    {
      "menu": "directwalkin",
      "icon": "assets/images/fonavq5.png",
      "label": "Create Direct\nCheck-In",
      "onTap": (BuildContext context) =>
          pushFast(context, DirectWalkInScreen(), ms: 100),
    },
  ];

  Widget _frontOfficeDashboardBodyWidget(bool isTablet) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final provider = context.watch<FrontDeskDashboardProvider>();
    final frontData =
        provider.frontDeskDashboardData?.details.frontOfficeDashboard;
    final reservationConsolidation =
        provider.frontDeskDashboardData?.details.reservationConsolidation;
    final DateTime startDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

    final List<DateTime> sevenDays = List<DateTime>.generate(
      7,
      (i) => startDate.add(Duration(days: i)),
    );

    final Map<String, int> arrivalsMap = {};
    if (reservationConsolidation?.nextSixDaysArrivals != null) {
      for (final r in reservationConsolidation!.nextSixDaysArrivals) {
        try {
          final parsed = DateTime.parse(r.date).toLocal();
          final key = DateFormat('yyyy-MM-dd').format(parsed);
          arrivalsMap[key] = r.arrivalCount;
        } catch (e) {
          arrivalsMap[r.date] = r.arrivalCount;
        }
      }
    }

    final List<int> nextSevenCounts = sevenDays.map((d) {
      final key = DateFormat('yyyy-MM-dd').format(d);
      return arrivalsMap[key] ?? 0;
    }).toList();

    final headerDateText = DateFormat('MMM d yyyy').format(selectedDate);
    return Container(
      color: const Color(0xffE2E9E2),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (provider.isLoading)
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  children: [
                    const CircularProgressIndicator(strokeWidth: 2),
                    SizedBox(width: 10.w),
                    Text(
                      'Loading dashboard...',
                      style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                    ),
                  ],
                ),
              ),
            if (provider.errorMessage != null)
              ErrorCard(
                message: provider.errorMessage!,
                onRetry: () => context
                    .read<FrontDeskDashboardProvider>()
                    .fetchFrontDeskDashboardDetails(selectedDate),
              ),

            buildDashboardCardsStatic(
              context,
              frontOfficeDashboard: frontData,
              isTablet: isTablet,
            ),
            todayCollectionCard(frontOfficeDashboard: frontData),
            FoStayViewSummaryCard(stayDetails: frontData?.stayDetails),
            FoReservationConsolidationCard(
              startDate: selectedDate,
              counts: nextSevenCounts,

              headerDateText: headerDateText,
              onDateSelected: (index, date) async {
                setState(
                  () =>
                      selectedDate = DateTime(date.year, date.month, date.day),
                );
                await context
                    .read<FrontDeskDashboardProvider>()
                    .fetchFrontDeskDashboardDetails(selectedDate);
              },
            ),
            departuresCard(),
            arrivalsCard(),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsContent() {
    final isTablet = ScreenUtil().screenWidth > 600;

    final allowedActions = _frontOfficeQuickActions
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
          SizedBox(height: 12.h),

          Wrap(
            spacing: 22.w,
            runSpacing: 16.h,
            alignment: WrapAlignment.spaceAround,
            children: allowedActions.map((action) {
              return _buildQuickActionItem(action["icon"], action["label"], () {
                action["onTap"](context);
                _tooltipController.hideTooltip();
              }, isTablet);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(
    String path,
    String label,
    VoidCallback onTap,
    bool isTablet,
  ) {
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

  Widget departuresCard() {
    final provider = context.watch<FrontDeskDashboardProvider>();
    final rc =
        provider.frontDeskDashboardData?.details.reservationConsolidation;
    final departures = rc?.todaysDepartures ?? [];

    if (departures.isEmpty) {
      return emptyListCard(
        title: "Today's checkout",
        description: "All guests staying in-house. Check back later.",
        imagePath: 'assets/images/fodp.png',
        onViewAll: () {},
      );
    }

    final displayed = departures.take(5).toList();

    final items = displayed.map((d) {
      final name =
          (d.customerDetails.isNotEmpty &&
              d.customerDetails.first.customerName.isNotEmpty)
          ? d.customerDetails.first.customerName
          : (d.customerDetails.isNotEmpty
                ? d.customerDetails.first.name
                : "Guest");
      final roomNo = d.roomDetails.isNotEmpty
          ? d.roomDetails.first.roomNo
          : "N/A";
      final time = _formatTimeFromString(d.checkOutDate);
      return {"name": name, "room": roomNo, "time": time};
    }).toList();

    return commonListCard(
      title: "Today's Departures",
      onViewAll: () {},
      items: items,
      itemBuilder: (item) => commonTile(
        name: item['name'],
        roomNo: item['room'],
        time: item['time'],
        leadingIcon: "assets/images/fodo3.png",
        leadingBg: Color(0xFFDFEBF7),
        statusIcon: "assets/images/fodo2.png",
        endIcon: "assets/images/fotd1.png",
      ),
    );
  }

  Widget arrivalsCard() {
    final provider = context.watch<FrontDeskDashboardProvider>();
    final rc =
        provider.frontDeskDashboardData?.details.reservationConsolidation;
    final arrivals = rc?.todaysArrival ?? [];

    if (arrivals.isEmpty) {
      return emptyListCard(
        title: "Today's Check-In",
        description: "You're all caught up. New arrivals wil appear here.",
        imagePath: 'assets/images/foci.png',
        onViewAll: () {},
      );
    }

    final displayed = arrivals.take(5).toList();

    final items = displayed.map((a) {
      final name =
          (a.customerDetails.isNotEmpty &&
              a.customerDetails.first.customerName.isNotEmpty)
          ? a.customerDetails.first.customerName
          : (a.customerDetails.isNotEmpty
                ? a.customerDetails.first.name
                : "Guest");
      final roomNo = a.roomDetails.isNotEmpty
          ? a.roomDetails.first.roomNo
          : "N/A";
      final time = _formatTimeFromString(a.checkInDate);
      return {"name": name, "room": roomNo, "time": time};
    }).toList();

    return commonListCard(
      title: "Today's Check-In",
      onViewAll: () {},
      items: items,
      itemBuilder: (item) => commonTile(
        name: item['name'],
        roomNo: item['room'],
        time: item['time'],
        leadingIcon: "assets/images/fodo3.png",
        leadingBg: Color(0xFFEEF3E0),
        statusIcon: "assets/images/fodo2.png",
        statusIconColor: Color(0xFF92A06A),
        endIcon: "assets/images/fotd4.png",
      ),
    );
  }

  Widget emptyListCard({
    required String title,
    required String description,
    String imagePath = 'assets/images/foci.png',
    VoidCallback? onViewAll,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 0),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    "View All",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 180.h,
              child: Center(
                child: buildEmptyState(
                  title: title == "Today's Check-In"
                      ? 'No check-ins scheduled for today'
                      : 'No departures scheduled for today',
                  description: description,
                  imagePath: imagePath,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyState({
    required String title,
    required String description,
    String imagePath = 'assets/images/emp.png',
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            imagePath,
            width: isTablet ? 150.w : 150.w,
            height: isTablet ? 100.h : 100.h,
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            width: 250.w,
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 7.5.sp : 12.sp,
                color: const Color(0xff606A77),
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    if (!widget.showAppBar) {
      return Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFE2E9E2),
        body: _frontOfficeDashboardBodyWidget(isTablet),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await _handleRootBack();
        }
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: const Color(0xFFE2E9E2),
        appBar: CustomAppBar(
          isTablet: isTablet,
          title: 'Front Office Dashboard',
        ),
        body: _frontOfficeDashboardBodyWidget(isTablet),
      ),
    );
  }
}
