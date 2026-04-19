import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/room_rate/room_rate_hotel.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:super_tooltip/super_tooltip.dart';

import '../../core/utils/helpers.dart';
import '../../models/dashboard/dashboard_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/dashboard/account_dashboard_provider.dart';
import '../../providers/dashboard/billdue_provider.dart';
import '../../providers/dashboard/cashbook_provider.dart';
import '../../providers/dashboard/dashboard_provider.dart';
import '../../providers/dashboard/frontdesk_dashboard_provider.dart';
import '../../providers/dashboard/owner_dashboard_reservation_consolidation_provider.dart';
import '../../providers/dashboard/room_rate_provider.dart';
import '../../providers/dashboard/room_type_provider.dart';
import '../../providers/revenue/monthly_revenue_provider.dart';
import '../../providers/revenue/payment_type_provider.dart';
import '../../providers/room_availability/get_all_roomavailability_provider.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../providers/updaterate/update_rate_provider.dart';
import '../../widgets/custom/custom_appbar.dart';
import '../../widgets/dashboard/dashboard_card.dart';
import '../../widgets/dashboard/reservation_consolidation_card.dart';
import '../../widgets/dashboard/revenue/bill_dues_card.dart';
import '../../widgets/dashboard/stay_view_summary_card.dart';
import '../../widgets/dashboard/todays_rate_card.dart';
import '../new_reservation/direct_walk_in_screen.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkout_list_screen.dart';
import '../reservation_management/latest_reservation/todays_checkout_screen.dart';
import '../room_availability/room_availability_ui.dart';
import '../stay_view/stay_view_ui.dart';
import 'booking_performance_card.dart';

class FrontOfficeDashboardScreen extends StatefulWidget {
  const FrontOfficeDashboardScreen({super.key});

  @override
  State<FrontOfficeDashboardScreen> createState() =>
      _FrontOfficeDashboardScreenState();
}

class _FrontOfficeDashboardScreenState
    extends State<FrontOfficeDashboardScreen> {
  DateTime? _lastBackPressed;
  DateTime selectedDate = DateTime.now();
  int _selectedIndex = 0;
  String _role = '';

  late final SuperTooltipController _tooltipController;
  bool _isTooltipVisible = false;

  Map<String, DateTime> _getDateRangeForFilter(String filter) {
    final now = DateTime.now();
    switch (filter) {
      case 'Today':
        return {
          'start': DateTime(now.year, now.month, now.day),
          'end': DateTime(now.year, now.month, now.day, 23, 59, 59),
        };
      case 'Last 7 days':
        return {'start': now.subtract(const Duration(days: 7)), 'end': now};
      case 'Last 30 days':
        return {'start': now.subtract(const Duration(days: 30)), 'end': now};
      case 'Month-to-Date(MTD)':
        return {'start': DateTime(now.year, now.month, 1), 'end': now};
      default:
        return {'start': DateTime(now.year, now.month, now.day), 'end': now};
    }
  }

  @override
  void initState() {
    super.initState();
    _loadRole();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final roomRateProvider = Provider.of<RoomRateProvider>(
        context,
        listen: false,
      );
      final dashboardProvider = Provider.of<DashboardProvider>(
        context,
        listen: false,
      );

      final accountsProvider = Provider.of<AccountsListProvider>(
        context,
        listen: false,
      );

      final cashbookProvider = Provider.of<CashBookProvider>(
        context,
        listen: false,
      );

      final accountDashboardProvider = Provider.of<AccountDashboardProvider>(
        context,
        listen: false,
      );

      final ownerDashboardProvider =
          Provider.of<OwnerDashboardReservationConsolidationProvider>(
            context,
            listen: false,
          );

      await accountsProvider.fetchAccounts();

      if (accountsProvider.accounts.isNotEmpty) {
        final int firstAccountId = accountsProvider.accounts.first.accountId;
        final DateTime today = DateTime.now();

        accountDashboardProvider.fetchAccountDashboardDetails(
          accountId: firstAccountId,
          fromDate: today,
          toDate: today,
          context: context,
        );
        roomRateProvider.fetchRoomRates(context: context);

        cashbookProvider.fetchCashBookTransactions(
          context: context,
          fromDate: today,
          toDate: today,
        );

        dashboardProvider.fetchDashboardDetails(context: context);
        ownerDashboardProvider.fetchOwnerDashboardConsolidation(DateTime.now());
      }

      final frontDeskProvider = context.read<FrontDeskDashboardProvider>();
      if (frontDeskProvider != null) {
        frontDeskProvider.fetchFrontDeskDashboardDetails(DateTime.now());
      }

      context.read<UpdateRateProvider>().fetchAllUpdateRates();
      context.read<StayViewProvider>().fetchStayView();

      final roomAvailabilityProvider = context
          .read<GetAllRoomAvailabilityProvider>();
      final start = DateUtils.dateOnly(DateTime.now());
      final end = DateUtils.dateOnly(
        DateTime.now().add(const Duration(days: 6)),
      );
      roomAvailabilityProvider.getAllRoomAvailability(
        checkInDate: start,
        checkOutDate: end,
      );
    });

    _tooltipController = SuperTooltipController();
  }

  Future<void> _loadRole() async {
    final storage = FlutterSecureStorage();
    final savedRole = await storage.read(key: 'role') ?? '';
    setState(() {
      _role = savedRole.trim().toLowerCase().replaceAll(' ', '');
    });
  }

  Future<void> _refreshDashboard() async {
    final dashboardProvider = context.read<DashboardProvider>();
    final ownerDashboardProvider = context
        .read<OwnerDashboardReservationConsolidationProvider>();
    final roomRateProvider = context.read<RoomRateProvider>();
    final revenueProvider = context.read<MonthlyRevenueProvider>();
    final paymentProvider = context.read<PaymentTypeRevenueProvider>();
    final roomTypePerformanceProvider = context
        .read<RoomTypePerformanceProvider>();
    final billDueProvider = context.read<BillDueProvider>();
    final selectedBranchProvider = context.read<SelectedBranchProvider>();

    final branchIdStr = selectedBranchProvider.selectedBranchId;
    final branchId = int.tryParse(branchIdStr ?? '');

    late DateTime startDate;
    late DateTime endDate;

    final dateRange = _getDateRangeForFilter('Today');
    startDate = dateRange['start']!;
    endDate = dateRange['end']!;

    context.read<CashBookProvider>().fetchCashBookTransactions(
      context: context,
      fromDate: startDate,
      toDate: endDate,
    );

    if (context.read<AccountsListProvider>().accounts.isNotEmpty) {
      final accId = context
          .read<AccountsListProvider>()
          .accounts
          .first
          .accountId;

      context.read<AccountDashboardProvider>().fetchAccountDashboardDetails(
        accountId: accId,
        fromDate: startDate,
        toDate: endDate,
        context: context,
        forceRefresh: true,
      );
    }

    await Future.wait([
      dashboardProvider.fetchDashboardDetails(context: context),
      ownerDashboardProvider.fetchOwnerDashboardConsolidation(selectedDate),
      roomRateProvider.fetchRoomRates(context: context),
      revenueProvider.getMonthlyRevenue(
        branchId: branchId ?? 1,
        startDate: startDate.toIso8601String(),
        endDate: endDate.toIso8601String(),
      ),
      paymentProvider.getPaymentTypeRevenueWithDates(
        startDate: startDate,
        endDate: endDate,
        branchId: branchIdStr ?? '0',
        context: context,
      ),
      roomTypePerformanceProvider.fetchRoomTypePerformance(
        fromDate: startDate,
        toDate: endDate,
        context: context,
      ),
      if (branchId != null)
        billDueProvider.fetchBillDueProvider(
          DateTime.now(),
          DateTime.now().add(const Duration(days: 7)),
          branchId,
        ),
      context.read<FrontDeskDashboardProvider>().fetchFrontDeskDashboardDetails(
        selectedDate,
      ),
    ]);
  }

  @override
  void dispose() {
    _tooltipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedBranchIdStr = context
        .watch<SelectedBranchProvider>()
        .selectedBranchId;

    final int? selectedBranchId = selectedBranchIdStr != null
        ? int.tryParse(selectedBranchIdStr)
        : null;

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
            backgroundColor: Colors.white,
            appBar: _selectedIndex == 0
                ? CustomAppBar(
                    isTablet: isTablet,
                    title: 'Front Office Dashboard',
                  )
                : null,
            bottomNavigationBar: _buildBottomNavBar(),
            body: _buildBody(),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardBody();
      case 1:
        return const StayViewScreen(fromFrontDesk: true);
      case 2:
        return const HotelRoomRateScreen(fromFrontDesk: true);
      case 3:
        return const RoomAvailabilityUi(fromFrontDesk: true);
      default:
        return _buildDashboardBody();
    }
  }

  Widget _buildDashboardBody() {
    final dashboardProvider = context.watch<DashboardProvider>();
    final frontDeskProvider = context.watch<FrontDeskDashboardProvider>();

    final dashboardData = dashboardProvider.dashboardData;
    final frontData =
        frontDeskProvider.frontDeskDashboardData?.details.frontOfficeDashboard;
    final reservationConsolidation = frontDeskProvider
        .frontDeskDashboardData
        ?.details
        .reservationConsolidation;

    final DateTime startDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final normalizedSelected = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final details = dashboardProvider.dashboardData?.details;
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

    final selectedBranchIdStr = context
        .watch<SelectedBranchProvider>()
        .selectedBranchId;
    final int? selectedBranchId = selectedBranchIdStr != null
        ? int.tryParse(selectedBranchIdStr)
        : null;

    final List<int> nextSevenCounts = sevenDays.map((d) {
      final key = DateFormat('yyyy-MM-dd').format(d);
      return arrivalsMap[key] ?? 0;
    }).toList();

    final headerDateText = DateFormat('MMM d yyyy').format(selectedDate);

    return Container(
      color: Colors.white,
      child: RefreshIndicator(
        color: const Color(0xFF75985E),
        onRefresh: _refreshDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(
                  // left: 4.w,
                  // right: 4.w,
                  top: 1.h,
                  bottom: 8.h,
                ),
                child: _buildDashboardCards(
                  context,
                  dashboardData,
                  selectedDate: selectedDate,
                  nextSevenCounts: nextSevenCounts,
                  headerDateText: headerDateText,
                  isLoading: dashboardProvider.isLoading,
                  errorMessage: dashboardProvider.errorMessage,
                  retry: () =>
                      dashboardProvider.fetchDashboardDetails(context: context),
                ),
              ),

              if (selectedBranchId != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: BookingPerformanceCard(branchId: selectedBranchId),
                ),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Container(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: ReservationConsolidationCard(
                    key: ValueKey(
                      DateFormat('yyyy-MM-dd').format(normalizedSelected),
                    ),
                    startDate: normalizedSelected,
                    counts: nextSevenCounts,
                    headerDateText: headerDateText,
                    totalrooms: details?.stayDetails?.total ?? 0,
                    onDateSelected: (index, date) async {
                      final normalized = DateTime(
                        date.year,
                        date.month,
                        date.day,
                      );
                      setState(() => selectedDate = normalized);
                      final fetchDate = normalized;
                      await context
                          .read<
                            OwnerDashboardReservationConsolidationProvider
                          >()
                          .fetchOwnerDashboardConsolidation(fetchDate);
                      context
                          .read<CashBookProvider>()
                          .fetchCashBookTransactions(
                            context: context,
                            fromDate: fetchDate,
                            toDate: fetchDate,
                          );

                      if (context
                          .read<AccountsListProvider>()
                          .accounts
                          .isNotEmpty) {
                        final accId = context
                            .read<AccountsListProvider>()
                            .accounts
                            .first
                            .accountId;

                        context
                            .read<AccountDashboardProvider>()
                            .fetchAccountDashboardDetails(
                              accountId: accId,
                              fromDate: fetchDate,
                              toDate: fetchDate,
                              context: context,
                              forceRefresh: true,
                            );
                      }
                    },
                  ),
                ),
              ),
              if (selectedBranchId != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: BillDueWidget(branchId: selectedBranchId),
                ),
              SizedBox(height: 5.h),
              TodaysRateCard(),
              SizedBox(height: 62.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCards(
    BuildContext context,
    DashboardModel? dashboardData, {
    required DateTime selectedDate,
    required List<int> nextSevenCounts,
    required String headerDateText,
    bool isLoading = false,
    String? errorMessage,
    VoidCallback? retry,
  }) {
    final double outerPadding = 12.w;

    if (isLoading && dashboardData == null) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0FFF0),
              Color(0xFFDEF6FF),
              Color(0xFFF6FFE6),
              Color(0xFFE0FFF0),
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: outerPadding,
            vertical: 8.h,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x12000000),
                  offset: const Offset(0, 4),
                  blurRadius: 32,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: SizedBox(height: 80.h, child: _buildDashboardShimmer()),
          ),
        ),
      );
    }

    if (errorMessage != null && dashboardData == null) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE0FFF0),
              Color(0xFFDEF6FF),
              Color(0xFFF6FFE6),
              Color(0xFFE0FFF0),
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: outerPadding,
            vertical: 5.h,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 28.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x12000000),
                  offset: const Offset(0, 4),
                  blurRadius: 32,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Text(
                'Dashboard info is temporarily unavailable',
                style: TextStyle(fontSize: 12.sp, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final normalizedSelected = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final details = dashboardData?.details;

    return Column(
      children: [
        GestureDetector(
          onTap: () {},
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(0.00, -1.00),
                    end: Alignment(0, 1),
                    colors: [
                      Color(0xFFE0FFF0),
                      Color(0xFFDEF6FF),
                      Color(0xFFF6FFE6),
                      Color(0xFFE0FFF0),
                    ],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: outerPadding,
                    vertical: 4.h,
                  ),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x12000000),
                          offset: const Offset(0, 4),
                          blurRadius: 32,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  pushFast(
                                    context,
                                    CheckedInReservationListScreen(
                                      initialDate: DateTime.now(),
                                    ),
                                    ms: 100,
                                  );
                                },
                                child: DashboardCardSimple(
                                  checkcount: false,
                                  title: "Check-Ins",
                                  value: "${details?.yetToCheckinToday ?? 0}",
                                  imagePath: "assets/images/icon1.png",
                                  backgroundColor: const Color(0xFFFCF5E7),
                                  yetToCheckinToday:
                                      details?.todayBookings ?? 0,
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  pushFast(
                                    context,
                                    TodaysCheckoutScreen(
                                      initialDate: DateTime.now(),
                                    ),
                                    ms: 100,
                                  );
                                },
                                child: DashboardCardSimple(
                                  checkcount: true,
                                  completecheckouts:
                                      details?.completedCheckout ?? 0,
                                  title: "Check-Out",
                                  value: "${details?.todayCheckout ?? 0}",
                                  imagePath: "assets/images/dashcal.png",
                                  backgroundColor: const Color(0xFFDBF0F5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              StayViewSummaryCard(
                stayDetails: details?.stayDetails,
                totalRooms: details?.stayDetails?.total ?? 0,
                onViewAllTap: () {
                  pushFast(
                    context,
                    StayViewScreen(initialFilter: null, fromDashboard: true),
                    ms: 100,
                  );
                },
                onFilterTap: (filterType) {
                  if (filterType == 'Reserved') {
                    pushFast(
                      context,
                      const LatestReservationListScreen(),
                      ms: 100,
                    );
                  } else {
                    pushFast(
                      context,
                      StayViewScreen(
                        initialFilter: filterType,
                        fromDashboard: true,
                      ),
                      ms: 100,
                    );
                  }
                },
                isLoading: isLoading,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardShimmer() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFCF5E7),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: isTablet ? 10.h : 12.h,
                  width: 60.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 2.h),
                Container(
                  height: isTablet ? 15.h : 20.h,
                  width: 40.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 2.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    height: isTablet ? 12.h : 18.h,
                    width: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFDBF0F5),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: isTablet ? 10.h : 12.h,
                  width: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 2.h),
                Container(
                  height: isTablet ? 10.h : 20.h,
                  width: 40.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 2.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    height: isTablet ? 12.h : 18.h,
                    width: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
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

  Widget _buildBottomNavBar() {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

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
                label: "Room Rate",
                activeImage: "assets/images/fonavarr1.png",
                inactiveImage: "assets/images/fonavarr0.png",
              ),
              _navItem(
                index: 3,
                label: "Availability",
                activeImage: "assets/images/fonava1.png",
                inactiveImage: "assets/images/fonava0.png",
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
                if (mounted) {
                  setState(() => _isTooltipVisible = true);
                }
              },
              onHide: () {
                if (mounted) {
                  setState(() => _isTooltipVisible = false);
                }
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
                  width: isTablet ? 45.w : 55.w,
                  height: isTablet ? 45.h : 55.h,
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
    final bool isActive = _selectedIndex == index;
    final isTablet = ScreenUtil().screenWidth > 600;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedIndex = index);

          if (index == 1) {
            context.read<StayViewProvider>().fetchStayView();
          } else if (index == 2) {
            context.read<UpdateRateProvider>().fetchAllUpdateRates();
          } else if (index == 3) {
            final provider = context.read<GetAllRoomAvailabilityProvider>();
            final start = DateUtils.dateOnly(DateTime.now());
            final end = DateUtils.dateOnly(
              DateTime.now().add(const Duration(days: 6)),
            );
            provider.getAllRoomAvailability(
              checkInDate: start,
              checkOutDate: end,
            );
          }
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
                height: isTablet ? 16.h : 20.h,
                width: isTablet ? 16.h : 20.h,
              ),
              SizedBox(height: isTablet ? 3.h : 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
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

  Widget _buildQuickActionsContent() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: MediaQuery.of(context).size.width * 0.8,
      padding: EdgeInsets.all(isTablet ? 8.w : 10.w),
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
              textAlign: TextAlign.start,
            ),
          ),
          SizedBox(height: isTablet ? 6.h : 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickActionItem(
                'assets/images/fonavq1.png',
                'Check-In\n',
                () => pushFast(
                  context,
                  CheckedInReservationListScreen(),
                  ms: 100,
                ),
              ),
              _buildQuickActionItem(
                'assets/images/fonavq2.png',
                'Check-Out\n',
                () => pushFast(context, NewCheckoutListScreen(), ms: 100),
              ),
              _buildQuickActionItem(
                'assets/images/fonavq3.png',
                'Reservation\n',
                () => pushFast(context, LatestReservationListScreen(), ms: 100),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 6.h : 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickActionItem(
                'assets/images/fonavq4.png',
                'Create\n Reservation\n',
                () => pushFast(
                  context,
                  DirectWalkInScreen(isReservation: true),
                  ms: 100,
                ),
              ),
              _buildQuickActionItem(
                'assets/images/fonavq5.png',
                'Create Direct \n Check-In\n',
                () => pushFast(context, DirectWalkInScreen(), ms: 100),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 6.h : 8.h),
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
            width: isTablet ? 28.w : 35.w,
            height: isTablet ? 28.h : 35.h,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: Image.asset(path),
          ),
          SizedBox(height: isTablet ? 6.h : 8.h),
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
}
