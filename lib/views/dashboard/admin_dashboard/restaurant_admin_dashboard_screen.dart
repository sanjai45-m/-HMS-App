import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import '../../../core/services/toaster_message/toast_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/dashboard/restaurant_dashboard_model.dart';
import '../../../providers/branch/selected_branch_provider.dart';
import '../../../providers/dashboard/dashboard_provider.dart';
import '../../../providers/dashboard/restaurant_dashboard_provider.dart';
import '../../../providers/dashboard/room_rate_provider.dart';
import '../../../widgets/custom/custom_appbar.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/foodorder_breakdown_card.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/live_order_queue.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/lowstock_alerts_card.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/restaurant_dashboard_card.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/revenue_by_category.dart';

class RestaurantAdminDashboardScreen extends StatefulWidget {
  final bool showAppBar;
  final void Function(bool)? onNavigationChanged; // added

  const RestaurantAdminDashboardScreen({
    super.key,
    this.showAppBar = true,
    this.onNavigationChanged,
  });

  @override
  State<RestaurantAdminDashboardScreen> createState() => _RestaurantAdminDashboardScreenState();
}

class _RestaurantAdminDashboardScreenState extends State<RestaurantAdminDashboardScreen> {
  DateTime? _lastBackPressed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
      dashboardProvider.fetchDashboardDetails(context: context);
      try {
        final restProvider = Provider.of<RestaurantDashboardProvider>(context, listen: false);
        restProvider.fetchRestaurantDashboardDetails();
      } catch (_) {}
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final selectedBranchProvider = context.watch<SelectedBranchProvider>();
    final dashboardProvider = Provider.of<DashboardProvider>(context, listen: false);
    context.read<RoomRateProvider>().fetchRoomRates(context: context);
    if (selectedBranchProvider.hasSelectedBranch) {
      dashboardProvider.fetchDashboardDetails(context: context);
    }
  }

  Future<bool> _onWillPop() async {
    return await _handleRootBack();
  }

  Future<bool> _handleRootBack() async {
    final now = DateTime.now();
    if (_lastBackPressed == null || now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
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

  Widget _dashboardBodyWidget(bool isTablet) {
    return Consumer<RestaurantDashboardProvider>(
      builder: (context, restProvider, child) {
        final overview = restProvider.restaurantDashboardData?.details.restaurantOverview;
        final totalOrderToday = overview?.totalOrderToday ?? 0;
        final todaysTotalKitchen = overview?.todaysTotalKitchen ?? 0;
        final todaysTotalBilling = overview?.todaysTotalBilling ?? 0;

        final pendingGuestPayments = overview?.pendingGuestPayments ?? 0;
        final vendorPending = overview?.vendorPending ?? 0;
        final unPaidBills = overview?.unPaidBills ?? 0;
        final vendorBillsDue = overview?.vendorBillsDue ?? 0;

        final pendingOrders = overview?.pendingOrders ?? 0;
        final pendingOrdersKitchen = overview?.pendingOrdersKitchen ?? 0;
        final pendingOrdersBillings = overview?.pendingOrdersBillings ?? 0;

        final avgPrepTime = overview?.avgPrepTime ?? 0;
        final fastestItem = overview?.fastestItem;
        final fastestItemPrepTime = overview?.fastestItemPrepTime ?? 0;

        final lowStockAlerts = overview?.lowStockAlerts ?? <LowStockAlert>[];
        final avgPrepTimeDisplay = formatNumber(avgPrepTime, decimals: 1);

        final pendingGuestPaymentsDisplay = formatCurrency(pendingGuestPayments.toDouble());
        final orderBreakdown = overview?.orderBillingBreakdown;
        final cashPct = normalizePercent(orderBreakdown?.cashPercentage);
        final postPct = normalizePercent(orderBreakdown?.postToBillPercentage);

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      RestaurantDashboardCard(
                        title: "Total Orders Today",
                        value: "$totalOrderToday",
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFDE4CA), Color(0xFFFFFFFF)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderGradient: LinearGradient(
                          colors: [const Color(0xFFC47E37), Colors.white.withOpacity(0)],
                          stops: const [0.0, 1.0],
                        ),
                        subtitle: "Kitchen $todaysTotalKitchen • Billing $todaysTotalBilling",
                        image: Image.asset("assets/images/food_orders.png"),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RestaurantCenterCard(
                              title: "Pending Guest Payments",
                              value: pendingGuestPaymentsDisplay,
                              subtitle: "Unpaid Bills: $unPaidBills",
                              borderGradient: LinearGradient(
                                colors: [const Color(0xFFFFFFFF), const Color(0xFF66BAFF)],
                                stops: const [0.0, 1.0],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              containerGradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFFD1DEFF), Color(0xFFFFFFFF)],
                                stops: [0.0, 1.0],
                              ),
                            ),
                          ),
                          Expanded(
                            child: RestaurantCenterCard(
                              title: "Vendor Pending",
                              value: "₹ $vendorPending",
                              subtitle: "$vendorBillsDue Vendor Bills Due",
                              borderGradient: LinearGradient(
                                colors: [const Color(0xFFFFFFFF), const Color(0xFFFF6666)],
                                stops: const [0.0, 1.0],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              containerGradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFFFFD1D1), Color(0xFFFFFFFF)],
                                stops: [0.0, 1.0],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RestaurantSmallCard(
                              title: "Pending Orders",
                              value: "$pendingOrders",
                              subtitle: "Kitchen $pendingOrdersKitchen | Billing $pendingOrdersBillings",
                              image: Image.asset("assets/images/pending.png"),
                              borderColor: const Color(0xFFF2F2F2),
                            ),
                          ),
                          Expanded(
                            child: RestaurantSmallCard(
                              title: "Avg Prep Time",
                              value: avgPrepTimeDisplay,
                              subtitle: fastestItem != null ? "Fastest: $fastestItem – ${formatNumber(fastestItemPrepTime, decimals:1)} mins" : "Fastest: —",
                              image: Image.asset("assets/images/cooking.png"),
                              borderColor: const Color(0xFFF2F2F2),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  color: const Color(0xFFE2E9E2),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    child: Column(
                      children: [
                        RevenueByCategorySection(isTablet: isTablet),
                        SizedBox(height: 8.h),
                        FoodOrderBreakdownCard(
                          isTablet: isTablet,
                          breakdown: overview?.orderBillingBreakdown != null
                              ? OrderBillingBreakdown(
                            cashAmount: overview!.orderBillingBreakdown.cashAmount,
                            postToBillAmount: overview.orderBillingBreakdown.postToBillAmount,
                            total: overview.orderBillingBreakdown.total,
                            cashPercentage: normalizePercent(overview.orderBillingBreakdown.cashPercentage),
                            postToBillPercentage: normalizePercent(overview.orderBillingBreakdown.postToBillPercentage),
                          )
                              : null,
                        ),
                        SizedBox(height: 8.h),
                        LowStockAlertsCard(
                          isTablet: isTablet,
                          lowStockAlerts: lowStockAlerts,
                          onViewAllTap: () {},
                        ),
                        SizedBox(height: 8.h),
                        LiveOrderQueueCard(
                          isTablet: isTablet,
                          liveOrders: overview?.liveOrderQueue ?? [],
                          onViewAllTap: () {},
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                SizedBox(height: 80.h),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    final dashboardWidget = _dashboardBodyWidget(isTablet);

    // standalone screen (full scaffold) — no bottom nav
    if (widget.showAppBar) {
      return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop) await _onWillPop();
        },
        child: Scaffold(
          extendBody: true,
          backgroundColor: const Color(0xFFE2E9E2),
          appBar: CustomAppBar(isTablet: isTablet, title: 'Restaurant Dashboard', subtitle: 'Real-time hotel management insights'),
          body: dashboardWidget,
        ),
      );
    }

    // Embedded behavior inside AdminDashboard (no outer Scaffold, no bottom nav)
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) await _onWillPop();
      },
      child: Container(
        color: const Color(0xFFE2E9E2),
        child: dashboardWidget,
      ),
    );
  }
}

