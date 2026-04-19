import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/dashboard/revenue_card.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../models/dashboard/dashboard_model.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/dashboard/billdue_provider.dart';
import '../../providers/dashboard/dashboard_provider.dart';
import '../../providers/dashboard/owner_dashboard_reservation_consolidation_provider.dart';
import '../../providers/dashboard/room_rate_provider.dart';
import '../../providers/dashboard/room_type_provider.dart';
import '../../providers/revenue/monthly_revenue_provider.dart';
import '../../providers/revenue/payment_type_provider.dart';
import '../../widgets/custom/custom_appbar.dart';
import '../../widgets/dashboard/dashboard_card.dart';
import '../../widgets/dashboard/filter.dart';
import '../../widgets/dashboard/payment_summary_card.dart';
import '../../widgets/dashboard/reservation_consolidation_card.dart';
import '../../widgets/dashboard/revenue/bill_dues_card.dart';
import '../../widgets/dashboard/stay_view_summary_card.dart';
import '../../widgets/dashboard/todays_rate_card.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../reservation_management/latest_reservation/todays_checkout_screen.dart';
import '../stay_view/stay_view_ui.dart';
import 'booking_performance_card.dart';

class FrontOfficeDashboardWidget extends StatefulWidget {
  final DateTime selectedDate;
  final String selectedFilter;
  final List<String> filterOptions;
  final DateTimeRange? customDateRange;
  final Function(String) onFilterChanged;
  final Function(DateTimeRange) onCustomDateSelected;
  final Future<void> Function() onRefresh;

  const FrontOfficeDashboardWidget({
    super.key,
    required this.selectedDate,
    required this.selectedFilter,
    required this.filterOptions,
    required this.customDateRange,
    required this.onFilterChanged,
    required this.onCustomDateSelected,
    required this.onRefresh,
  });

  @override
  State<FrontOfficeDashboardWidget> createState() =>
      _FrontOfficeDashboardWidgetState();
}

class _FrontOfficeDashboardWidgetState
    extends State<FrontOfficeDashboardWidget> {

  String _selectedFilter = 'Today';
  DateTime? _lastBackPressed;
  DateTime selectedDate = DateTime.now();
  String _role = '';
  DateTimeRange? _customDateRange;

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
          'end': DateTime(now.year, now.month, now.day),
        };
      case 'This Month':
        return {
          'start': DateTime(now.year, now.month, 1),
          'end': DateTime(now.year, now.month + 1, 0),
        };
      default:
        return {
          'start': DateTime(now.year, now.month, now.day),
          'end': DateTime(now.year, now.month, now.day),
        };
    }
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

    if (_customDateRange != null) {
      startDate = _customDateRange!.start;
      endDate = _customDateRange!.end;
    } else {
      final dateRange = _getDateRangeForFilter(_selectedFilter);
      startDate = dateRange['start']!;
      endDate = dateRange['end']!;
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
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final selectedBranchIdStr =
        context.watch<SelectedBranchProvider>().selectedBranchId;

    final int? selectedBranchId = selectedBranchIdStr != null
        ? int.tryParse(selectedBranchIdStr)
        : null;
    return Consumer<DashboardProvider>(
      builder: (context, dashboardProvider, child) {
        DateTime startDate;
        DateTime endDate;

        if (_customDateRange != null) {
          startDate = _customDateRange!.start;
          endDate = _customDateRange!.end;
        } else {
          final dateRange = _getDateRangeForFilter(_selectedFilter);
          startDate = dateRange['start']!;
          endDate = dateRange['end']!;
        }

        final provider = context.watch<OwnerDashboardReservationConsolidationProvider>();
        final reservationConsolidation = provider.ownerDashboardData?.details.reservationConsolidation;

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

        final List<DateTime> sevenDays = List<DateTime>.generate(
          7,
              (i) => startDate.add(Duration(days: i)),
        );

        final List<int> nextSevenCounts = sevenDays.map((d) {
          final key = DateFormat('yyyy-MM-dd').format(d);
          return arrivalsMap[key] ?? 0;
        }).toList();

        final headerDateText = DateFormat('MMM d yyyy').format(selectedDate);

        return Container(
          color: Colors.white,
          child: RefreshIndicator(
            color: const Color(0xFF75985E),
            onRefresh: widget.onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: 4.w,
                      right: 4.w,
                      top: 1.h,
                      bottom: 8.h,
                    ),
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

                  /// Filters
                  GlobalFiltersWidget(
                    selectedFilter: _selectedFilter,
                    filterOptions: _filterOptions,
                    selectedDateRange: _customDateRange,
                    onFilterChanged: (value) {
                      setState(() {
                        _selectedFilter = value;
                        _customDateRange = null;
                      });
                      _refreshDashboard();
                    },
                    onCustomDateSelected: (range) {
                      setState(() {
                        _customDateRange = range;
                        _selectedFilter = 'Custom Date';
                      });

                      _refreshDashboard();
                    },
                  ),

                  SizedBox(height: 8.h),

                  // Padding(
                  //   padding: EdgeInsets.symmetric(horizontal: 16.w),
                  //   child: PaymentSummaryCard(
                  //     isTablet: false,
                  //     selectedFilter: widget.selectedFilter,
                  //     startDate: startDate,
                  //     endDate: endDate,
                  //     branchId: selectedBranchIdStr ?? '0',
                  //   ),
                  // ),
                  SizedBox(height: 12.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: selectedBranchId != null
                        ? BookingPerformanceCard(branchId: selectedBranchId)
                        : const Center(child: Text('Loading branch...')),
                  ),

                  SizedBox(height: 16.h),

                  Container(
                    height: 13.h,
                    width: double.infinity,
                    color: const Color(0xffF4F4F4),
                  ),

                  SizedBox(height: 10.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: selectedBranchId != null
                        ? BillDueWidget(branchId: selectedBranchId)
                        : const Center(child: Text('Loading branch...')),
                  ),
                  SizedBox(height: 5.h),
                  TodaysRateCard(),

                  SizedBox(height: 90.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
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
          vertical: 5.h,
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
      Container(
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
            stops: [0.0, 0.3894, 0.7692, 1.0],
          ),
        ),
        child: ReservationConsolidationCard(
          key: ValueKey(DateFormat('yyyy-MM-dd').format(normalizedSelected)),
          startDate: normalizedSelected,
          counts: nextSevenCounts,
          headerDateText: headerDateText,
          totalrooms: details?.stayDetails?.total ?? 0,
          // onDateSelected: (index, date) async {
          //   final normalized = DateTime(date.year, date.month, date.day);
          //   _setSelectedDate(normalized, source: 'reservation_card');
          //   final fetchDate = normalized;
          //   final ok = await context
          //       .read<OwnerDashboardReservationConsolidationProvider>()
          //       .fetchOwnerDashboardConsolidation(fetchDate);
          // },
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