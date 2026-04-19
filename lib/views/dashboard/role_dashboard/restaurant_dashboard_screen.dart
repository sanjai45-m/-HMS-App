import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/dashboard/restaurant_dashboard_model.dart';
import '../../../providers/dashboard/restaurant_dashboard_provider.dart';
import '../../../providers/food/best_selling_food_provider.dart';
import '../../../providers/food_category/food_category_provider.dart';
import '../../../providers/item/item_list_provider.dart';
import '../../../providers/purchase/purchase_list_provider.dart';
import '../../../providers/restaurant/restaurant_details_provider.dart';
import '../../../widgets/custom/custom_appbar.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/foodorder_breakdown_card.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/live_order_queue.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/lowstock_alerts_card.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/restaurant_dashboard_card.dart';
import '../../../widgets/dashboard/role_dash/restaurant_dashboard/revenue_by_category.dart';
import '../../item/item_screen.dart';
import '../../purchase_management/purchase_list_view_page.dart';
import '../../restaurent/create_restaurent_order_screen.dart';

class RestaurantDashboardScreen extends StatefulWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  State<RestaurantDashboardScreen> createState() => _RestaurantDashboardScreenState();
}

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen> {
  DateTime? _lastBackPressed;
  int _selectedIndex = 0;
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final restProvider = Provider.of<RestaurantDashboardProvider>(context, listen: false);
      restProvider.fetchRestaurantDashboardDetails();
    });
  }

  Future<bool> _onWillPop() async {
    final currentNavigatorState = _navKeys[_selectedIndex].currentState;
    if (currentNavigatorState == null) return true;

    if (currentNavigatorState.canPop()) {
      currentNavigatorState.pop();
      return false;
    }

    return await _handleRootBack();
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
            backgroundColor: const Color(0xFFE2E9E2),
            appBar: _selectedIndex == 0
                ? CustomAppBar(
              isTablet: isTablet,
              title: 'Restaurant Dashboard',
              subtitle: 'Real-time hotel management insights',
            )
                : null,
            bottomNavigationBar: _buildBottomNavBar(isTablet),
            body: Stack(
              children: [
                _buildOffstageNavigator(0, _dashboardBodyWidget(isTablet), _navKeys[0]),
                _buildOffstageNavigator(1, const CreateRestaurantOrderScreen(fromRestaurantDashboard: true,), _navKeys[1]),
                _buildOffstageNavigator(2, const ItemsScreen(fromRestaurantDashboard: true,), _navKeys[2]),
                _buildOffstageNavigator(3, const PurchaseListViewPage(fromRestaurantDashboard: true,), _navKeys[3]),
              ],
            ),
          ),
        );
      },
    );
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
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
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
                          colors: [
                            const Color(0xFFC47E37),
                            Colors.white.withOpacity(0)
                          ],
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
                    padding:  EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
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
                          onViewAllTap: () { },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOffstageNavigator(
      int index,
      Widget child,
      GlobalKey<NavigatorState> navKey,
      ) {
    final bottomPadding = 60.h;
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

  Widget _buildBottomNavBar(bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isTablet ? 8.h : 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(8.r), topRight: Radius.circular(8.r)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, -2))],
      ),
      child: Row(
        children: [
          _navItem(index: 0, label: "Overview", activeImage: "assets/images/pnavh1.png", inactiveImage: "assets/images/pnavh0.png", isTablet: isTablet),
          _navItem(index: 1, label: "Restaurant", activeImage: "assets/images/pnavr1.png", inactiveImage: "assets/images/pnavr0.png", isTablet: isTablet),
          _navItem(index: 2, label: "Items", activeImage: "assets/images/pnavi1.png", inactiveImage: "assets/images/pnavi0.png", isTablet: isTablet),
          _navItem(index: 3, label: "Purchase", activeImage: "assets/images/pnavp1.png", inactiveImage: "assets/images/pnavp0.png", isTablet: isTablet),
        ],
      ),
    );
  }

  Widget _navItem({ required int index, required String label, required String activeImage, required String inactiveImage, required bool isTablet }) {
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
          if (index == 0) {
            try {
              context.read<RestaurantDashboardProvider>().fetchRestaurantDashboardDetails();
            } catch (_) {}
          } else if (index == 1) {
            final restaurantProvider = context.read<RestaurantDetailsProvider>();
            final foodCategoryProvider = context.read<FoodCategoryProvider>();
            final bestSellingProvider = context.read<BestSellingFoodProvider>();

            final success = await restaurantProvider.fetchAllRestaurantDetails();
            if (success) {
              await foodCategoryProvider.fetchAllFoodCategories();
              await bestSellingProvider.fetchBestSellingFoodItems();
              setState(() => _selectedIndex = index);
            } else {
              ToastService.showError( context, 'Failed to load restaurant data');
            }
          }
          else if (index == 2) {
            context.read<ItemListProvider>().fetchItems(context: context);
          } else if (index == 3) {
            final provider = context.read<PurchaseListProvider>();
            provider.fetchPurchaseList(paymentStatus: "Paid");
            provider.fetchPurchaseList(paymentStatus: "not paid");
            provider.fetchPurchaseList(paymentStatus: "Partially paid");
          }
        },
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 1.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(isActive ? activeImage : inactiveImage, height: isTablet ? 14.h : 20.h, width: isTablet ? 14.h : 20.h),
              SizedBox(height: isTablet ? 2.h : 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  fontWeight: FontWeight.w500,
                  color: isActive ? const Color(0xFF75985E) : const Color(0xff484C52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


}