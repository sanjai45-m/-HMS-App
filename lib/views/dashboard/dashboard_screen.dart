import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../models/dashboard/dashboard_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/branch/getall_branch_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/dashboard/account_dashboard_provider.dart';
import '../../providers/dashboard/billdue_provider.dart';
import '../../providers/dashboard/booking_overview_provider.dart';
import '../../providers/dashboard/cashbook_provider.dart';
import '../../providers/dashboard/dashboard_provider.dart';
import '../../providers/dashboard/owner_dashboard_reservation_consolidation_provider.dart';
import '../../providers/dashboard/revenue_expense_summary_provider.dart';
import '../../providers/dashboard/room_rate_provider.dart';
import '../../providers/dashboard/room_type_provider.dart';
import '../../providers/revenue/monthly_revenue_provider.dart';
import '../../providers/revenue/payment_type_provider.dart';
import '../../widgets/custom/custom_appbar.dart';
import '../../widgets/custom/custom_navbar.dart';
import '../../widgets/dashboard/dashboard_card.dart';
import '../../widgets/dashboard/payment_summary_card.dart';
import '../../widgets/dashboard/reservation_consolidation_card.dart';
import '../../widgets/dashboard/revenue/bill_dues_card.dart';
import '../../widgets/dashboard/stay_view_summary_card.dart';
import '../../widgets/dashboard/todays_rate_card.dart';
import '../housekeeping/new_housekeeping_screen.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../reservation_management/latest_reservation/todays_checkout_screen.dart';
import '../restaurent/restaurent_order_screen.dart';
import '../stay_view/stay_view_ui.dart';
import 'booking_performance_card.dart';
import 'harriet_revenue_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedFilter = 'Today';
  DateTime? _lastBackPressed;
  DateTime selectedDate = DateTime.now();
  String _role = '';
  DateTimeRange? _customDateRange;
  int _dashboardRefreshKey = 0;

  final List<String> _filterOptions = [
    'Today',
    'Last 7 days',
    'Last 30 days',
    'Month-to-Date(MTD)',
  ];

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
      await Future.wait([
        dashboardProvider.fetchDashboardDetails(context: context),
        ownerDashboardProvider.fetchOwnerDashboardConsolidation(DateTime.now()),
        accountsProvider.fetchAccounts(),
      ]);

      final activeAccounts = accountsProvider.accounts.where((a) => a.status == true).toList();
      if (activeAccounts.isNotEmpty) {
        final int firstActiveAccountId = activeAccounts.first.accountId;
        final DateTime today = DateTime.now();

        accountDashboardProvider.fetchAccountDashboardDetails(
          accountId: firstActiveAccountId,
          fromDate: today,
          toDate: today,
          context: context,
        );

        cashbookProvider.fetchCashBookTransactions(
          context: context,
          fromDate: today,
          toDate: today,
        );

      }
    });
  }

  Future<void> _refreshDashboard() async {
    await context.read<GetAllBranchProvider>().fetchAllBranches();

    setState(() {
      _dashboardRefreshKey++;
      final now = DateTime.now();
      selectedDate = DateTime(now.year, now.month, now.day);
    });

    final dashboardProvider = context.read<DashboardProvider>();
    final ownerDashboardProvider = context.read<OwnerDashboardReservationConsolidationProvider>();
    final roomRateProvider = context.read<RoomRateProvider>();
    final revenueProvider = context.read<MonthlyRevenueProvider>();
    final paymentProvider = context.read<PaymentTypeRevenueProvider>();
    final roomTypePerformanceProvider = context.read<RoomTypePerformanceProvider>();
    final billDueProvider = context.read<BillDueProvider>();
    final selectedBranchProvider = context.read<SelectedBranchProvider>();
    final bookingOverviewProvider = context.read<BookingOverviewProvider>();
    final branchIdStr = selectedBranchProvider.selectedBranchId;
    final revenueExpenseSummaryProvider = context.read<RevenueExpenseSummaryProvider>();

    final branchId = int.tryParse(branchIdStr ?? '');
    late DateTime startDate;
    late DateTime endDate;

    if (_customDateRange != null) {
      startDate = _customDateRange!.start;
      endDate = _customDateRange!.end;
    } else {
      final dateRange = _getDateRangeForFilter(_selectedFilter);
      startDate = dateRange['start']!;
      endDate = dateRange['end']!;
    }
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
      revenueExpenseSummaryProvider.getRevenueExpenseSummary(
        branchId: branchId ?? 1,
      ),
      revenueProvider.getMonthlyRevenue(
        branchId: branchId ?? 1,
        startDate: startDate.toIso8601String(),
        endDate: endDate.toIso8601String(),
      ),
      bookingOverviewProvider.getBookingOverview(
        branchId: branchId ?? 1,
        startDate: DateFormat('yyyy-MM-dd').format(startDate),
        endDate: DateFormat('yyyy-MM-dd').format(endDate),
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
    ]);
  }

  Future<void> _loadRole() async {
    final storage = FlutterSecureStorage();
    final savedRole = await storage.read(key: 'role') ?? '';
    setState(() {
      _role = savedRole.trim().toLowerCase().replaceAll(' ', '');
    });
  }

  void _setSelectedDate(DateTime newDate, {String source = 'unknown'}) {
    setState(() {
      selectedDate = DateTime(newDate.year, newDate.month, newDate.day);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final selectedBranchProvider = context.watch<SelectedBranchProvider>();
    final dashboardProvider = Provider.of<DashboardProvider>(
      context,
      listen: false,
    );
    context.read<RoomRateProvider>().fetchRoomRates(context: context);

    if (selectedBranchProvider.hasSelectedBranch) {
      dashboardProvider.fetchDashboardDetails(context: context);
    }
  }

  void _onFilterChanged(String? newValue) {
    if (newValue != null && newValue != _selectedFilter) {
      setState(() {
        _selectedFilter = newValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        final provider = context
            .watch<OwnerDashboardReservationConsolidationProvider>();

        final reservationConsolidation =
            provider.ownerDashboardData?.details.reservationConsolidation;
        final DateTime startDate = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
        );
        final selectedBranchIdStr = context
            .watch<SelectedBranchProvider>()
            .selectedBranchId;
        final int? selectedBranchId = selectedBranchIdStr != null
            ? int.tryParse(selectedBranchIdStr)
            : null;

        final List<DateTime> sevenDays = List<DateTime>.generate(
          6,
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
            bottomNavigationBar:
                (_role == 'superadmin' || _role == 'supervisor')
                ? CustomBottomNavbar(
                    currentIndex: 0,
                    onItemSelected: (int index) {
                      switch (index) {
                        case 0:
                          if (ModalRoute.of(context)?.settings.name != '/dashboard') {
                            pushAndRemoveUntilFast(context, DashboardScreen(), (route) => false, ms: 100,);
                          }
                          break;
                        case 1:
                          if (ModalRoute.of(context)?.settings.name != '/reservations') {
                            pushAndRemoveUntilFast(context, LatestReservationListScreen(isFromNavbar: true), (route) => false, ms: 100,);
                          }
                          break;
                        case 2:
                          if (ModalRoute.of(context)?.settings.name != '/restaurant') {
                            pushAndRemoveUntilFast(context, RestaurantOrdersScreen(isFromNavbar: true), (route) => false, ms: 100,);
                          }
                          break;
                        case 3:
                          if (ModalRoute.of(context)?.settings.name != '/housekeeping') {
                            pushAndRemoveUntilFast(context, NewHousekeepingScreen(showBackButton: false), (route) => false, ms: 100,);
                          }
                          break;
                      }
                    },
                  )
                : null,
            appBar: CustomAppBar(
              isTablet: isTablet,
              title: 'Dashboard Overview',
              subtitle: 'Real-time hotel management insights',
              // endWidget: Container(
              //   padding: EdgeInsets.all(5.sp),
              //   decoration: BoxDecoration(
              //     color: Colors.grey,
              //     borderRadius: BorderRadius.circular(5.r),
              //   ),
              //   child: Text(
              //     "Test", //"Demo",
              //     style: TextStyle(
              //       fontSize: isTablet ? 7.sp : 10.sp,
              //       fontWeight: FontWeight.w400,
              //       color: Colors.white,
              //     ),
              //   ),
              // ),
            ),
            body: Consumer<DashboardProvider>(
              builder: (context, dashboardProvider, child) {
                late DateTime startDate;
                late DateTime endDate;

                if (_customDateRange != null) {
                  startDate = _customDateRange!.start;
                  endDate = _customDateRange!.end;
                } else {
                  final dateRange = _getDateRangeForFilter(_selectedFilter);
                  startDate = dateRange['start']!;
                  endDate = dateRange['end']!;
                }
                final normalizedSelected = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                );
                final details = dashboardProvider.dashboardData?.details;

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
                          Padding(padding: EdgeInsets.only(top: 1.h, bottom: 8.h,),
                            child: _buildDashboardCards(
                              context,
                              dashboardProvider.dashboardData,
                              selectedDate: selectedDate,
                              nextSevenCounts: nextSevenCounts,
                              headerDateText: headerDateText,
                              isLoading: dashboardProvider.isLoading,
                              errorMessage: dashboardProvider.errorMessage,
                              retry: () => dashboardProvider.fetchDashboardDetails(context: context),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          HarrietRevenueCard(key: ValueKey("harriet_$_dashboardRefreshKey"),),
                          SizedBox(height: 2.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: selectedBranchId != null
                                ? BookingPerformanceCard(
                                    key: ValueKey("bookingperformance_$_dashboardRefreshKey"),
                                    branchId: selectedBranchId,
                                  )
                                : SizedBox(
                                    height: 20.h,
                                    child: Center(
                                      child: Text( 'Select a branch to view booking performance',),
                                    ),
                                  ),
                            // child: OccupancyRatesCard(
                            //   selectedFilter: _selectedFilter,
                            // ),
                          ),
                          SizedBox(height: 8.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: Container(
                              decoration: BoxDecoration(color:Colors.white,),
                              child: ReservationConsolidationCard(
                                key: ValueKey("reservation_${DateFormat('yyyy-MM-dd').format(normalizedSelected)}_$_dashboardRefreshKey",),
                                startDate: normalizedSelected,
                                counts: nextSevenCounts,
                                headerDateText: headerDateText,
                                totalrooms: details?.stayDetails?.total ?? 0,
                                onDateSelected: (index, date) async {
                                  final normalized = DateTime(date.year, date.month, date.day,);
                                  _setSelectedDate(normalized, source: 'reservation_card',);
                                  final fetchDate = normalized;
                                  final ok = await context.read<OwnerDashboardReservationConsolidationProvider>().fetchOwnerDashboardConsolidation(fetchDate,);
                                  context.read<CashBookProvider>().fetchCashBookTransactions(
                                    context: context,
                                        fromDate: fetchDate,
                                        toDate: fetchDate,
                                      );

                                  if (context.read<AccountsListProvider>().accounts.isNotEmpty) {
                                    final accId = context.read<AccountsListProvider>().accounts.first.accountId;
                                    context.read<AccountDashboardProvider>().fetchAccountDashboardDetails(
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
                          SizedBox(height: 2.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: selectedBranchId != null
                                ? BillDueWidget(
                                key: ValueKey("billdue_$_dashboardRefreshKey"),
                                branchId: selectedBranchId)
                                : SizedBox(
                                    height: 80.h,
                                    child: Center(
                                      child: Text( 'Select a branch to view Bill Due',),
                                    ),
                                  ),
                          ),
                          SizedBox(height: 10.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: PaymentSummaryCard(
                              key: ValueKey("payment_$_dashboardRefreshKey"),
                              isTablet: false,
                              branchId: selectedBranchIdStr ?? '0',
                            ),
                          ),
                          SizedBox(height: 10.h),
                          TodaysRateCard( key: ValueKey("todayrate_$_dashboardRefreshKey"),),
                          SizedBox(height: 92.h),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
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

  Widget _buildDashboardCards(
    BuildContext context,
    DashboardModel? dashboardData, {
    required DateTime selectedDate,
    required List<int> nextSevenCounts,
    required String headerDateText,
    bool isTablet = false,
    bool isLoading = false,
    String? errorMessage,
    VoidCallback? retry,
  }) {
    final double outerPadding = 8.w;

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
                    context, StayViewScreen(initialFilter: null, fromDashboard: true),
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
}
